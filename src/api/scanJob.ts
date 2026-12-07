import { supabase } from './supabase';
import { invokeResilient } from './invokeResilient';
import type { ExtractedWine } from '../types/wine';

// Client for the async wine-list scan. Instead of holding one ~90s connection
// open (OCR → recommend) — fragile on mobile, the old ~50% success rate — we:
//   1. startScanJob(): fire scan-start, get a jobId back in <1s.
//   2. pollScanJob(): read the scan_jobs row every few seconds until done/error.
// The server finishes the work in the background, so a dropped connection or a
// backgrounded app never loses it — the next poll just collects the result.

interface ScanJobParams {
  scanPreferences: unknown; // ScanPreferences (wineTypes, budget, foodPairing, …)
  profile: unknown;         // profile filter fields (disliked/favourite, defaultBudget)
  currency: string;
  // Find Online: the town the diner typed, so the server can tell a list from
  // the wrong place (priced in another country's currency).
  listCity?: string;
  // The currency the budget slider is in (the home currency), so the server
  // can convert it when the scan runs in a local one.
  budgetCurrency?: string;
}

interface ScanJobResult {
  status: 'done' | 'error';
  wines: ExtractedWine[] | null;      // OCR-read list (for history/caching)
  // RAW recommend response — the caller runs finalizeRecommendation() on it to
  // inject menu prices etc. (same mapping as the inline path).
  recommendation: unknown;
  error: string | null;
  // The real reason behind an error (small print on the error screen).
  failure?: string | null;
  // Photos sent / photos that couldn't be read (a done scan can still have some).
  photosSent?: number | null;
  photosFailed?: number | null;
  // Of those, how many were turned away by the hourly reading limit.
  photosBusy?: number | null;
}

// A started job, read back from the scan_jobs table with the user's session.
export interface StartedScanJob { jobId: string }

const POLL_INTERVAL_MS = 3000;
// 4 min hard ceiling: the server's slowest path (OCR 75s + recommend + one
// retry) runs to ~200s, and the app used to give up at 180s (2026-12-07 sweep).
const POLL_TIMEOUT_MS = 240000;
// A running job whose row hasn't moved for this long has lost its worker.
// Kept under the photo ceiling above so it can fire before the timeout does.
const STALLED_AFTER_MS = 150000;
const STALLED_MESSAGE = 'This scan took too long to finish — it usually works on a second try.';

// The largest shared PDF scan-start accepts (it takes up to ~14 MB of base64).
export const MAX_SHARED_PDF_BYTES = 10 * 1024 * 1024;

// Kick off the background job. Returns the jobId immediately (sub-second).
// Pass `sourceUrl` (Find Online) instead of images to read a list from the web.
// clientRef: one id per scan attempt — if a slow upload times out on the phone
// after the server already started, the retry gets the SAME job back rather
// than starting a second, paid one.
// The list comes as photos (images), a web link (sourceUrl) or a shared PDF (pdfBase64).
type ScanInput = { images: string[] } | { sourceUrl: string } | { pdfBase64: string };

export async function startScanJob(input: ScanInput, params: ScanJobParams, clientRef: string): Promise<StartedScanJob> {
  // Give big uploads time: 30s plus ~10s per 300 KB, up to 90s.
  const bytes = 'images' in input ? input.images.reduce((n, b) => n + b.length, 0) : 'pdfBase64' in input ? input.pdfBase64.length : 0;
  const timeoutMs = Math.min(90_000, 30_000 + Math.round(bytes / 300_000) * 10_000);
  // The phone's time zone tells the server which country the diner is in, so a
  // photographed list with bare numbers is read in the local currency.
  let timeZone: string | undefined;
  try { timeZone = Intl.DateTimeFormat().resolvedOptions().timeZone; } catch { timeZone = undefined; }
  const data = await invokeResilient('scan-start', { ...input, params: { ...params, ...(timeZone ? { timeZone } : {}) }, clientRef }, { timeoutMs, retries: 2 }) as { jobId?: string };
  if (!data?.jobId) throw new Error('Could not start the scan. Please try again.');
  return { jobId: data.jobId };
}

// Read one job's state from the table.
type JobState = {
  status: string; extracted_wines: any; result: any; error: string | null;
  failure?: string | null; photosSent?: number | null; photosFailed?: number | null; photosBusy?: number | null;
  updated_at?: string | null;
};

async function readJob(job: StartedScanJob): Promise<JobState | null> {
  const { data, error } = await supabase
    .from('scan_jobs')
    .select('status, extracted_wines, result, error, params, updated_at')
    .eq('id', job.jobId)
    .maybeSingle();
  if (error || !data) return null;
  const params = (data as any).params ?? {};
  return { ...data, failure: params.failure ?? null, photosSent: params.photosSent ?? null, photosFailed: params.photosFailed ?? null, photosBusy: params.photosBusy ?? null };
}

// Report a failure that happened on the phone (before or while sending), with
// its reference code, so it shows in the server logs. Best-effort.
export function logScanClientError(input: { ref: string; stage: string; message: string; source: string }): void {
  void invokeResilient('scan-start', { action: 'client_error', ...input }, { timeoutMs: 8000, retries: 0 }).catch(() => {});
}

// Poll the job row until it finishes. `onStatus` surfaces reading/recommending
// so the UI can update its progress copy. Resolves with the final result; the
// caller decides how to present a 'done' vs 'error'.
export async function pollScanJob(
  job: StartedScanJob,
  // timeoutMs: Find Online reads a whole web list, so it gets longer than a photo.
  opts?: { onStatus?: (status: string) => void; isCancelled?: () => boolean; timeoutMs?: number },
): Promise<ScanJobResult> {
  const started = Date.now();
  let lastStatus = '';
  // Reads that keep coming back empty (the job can't be seen — e.g. a lost
  // login mid-scan) end the wait early instead of running the full ceiling.
  let misses = 0;
  // When the row last changed, timed by the phone's own clock (comparing the
  // server's updated_at with the phone's time would trip on a phone whose
  // clock is a few minutes out).
  let lastChange = { stamp: '', at: Date.now() };
  while (true) {
    if (opts?.isCancelled?.()) throw new Error('cancelled');
    const data = await readJob(job);
    if (!data) {
      misses += 1;
      if (misses >= 8) { const e = new Error('Vinster lost track of this scan.'); e.name = 'ScanLost'; throw e; }
    } else misses = 0;

    // A transient read error (blip) isn't fatal — keep polling until the ceiling.
    if (data) {
      if (data.status !== lastStatus) { lastStatus = data.status; opts?.onStatus?.(data.status); }
      const stamp = `${data.status}|${data.updated_at ?? ''}`;
      if (stamp !== lastChange.stamp) lastChange = { stamp, at: Date.now() };
      if (data.status !== 'done' && data.status !== 'error' && Date.now() - lastChange.at > STALLED_AFTER_MS) {
        return { status: 'error', wines: null, recommendation: null, error: STALLED_MESSAGE, failure: 'stalled' };
      }
      if (data.status === 'done') {
        return { status: 'done', wines: data.extracted_wines ?? null, recommendation: data.result ?? null, error: null, photosSent: data.photosSent ?? null, photosFailed: data.photosFailed ?? null, photosBusy: data.photosBusy ?? null };
      }
      if (data.status === 'error') {
        return { status: 'error', wines: data.extracted_wines ?? null, recommendation: null, error: data.error ?? null, failure: data.failure ?? null };
      }
    }

    if (Date.now() - started > (opts?.timeoutMs ?? POLL_TIMEOUT_MS)) {
      const e = new Error('This scan is taking longer than expected.');
      e.name = 'ScanTimeout';
      throw e;
    }
    await new Promise((r) => setTimeout(r, POLL_INTERVAL_MS));
  }
}
