import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js';
import { fetchListKnowledge, knowledgeShortlist, withKnowledge, isKnown, type WineKnowledge } from '../_shared/listKnowledge.ts';
import { conversionRate } from '../_shared/fx.ts';
import { requireSignedIn } from '../_shared/auth.ts';

// scan-start — the wine-list scan, from photos (or a web link) to three picks.
//
// The app calls this once to START a scan and gets a jobId back in under a
// second; the work then runs in the background (EdgeRuntime.waitUntil) and is
// written step by step to a scan_jobs row, which the app reads with the
// user's session (RLS). A dropped connection or a backgrounded app never loses
// the work.
//
//   start   { images[] | sourceUrl | pdfBase64, params, clientRef } → { jobId }
//   report  { action: 'client_error', ref, stage, message }   (a failure on the phone)
//
// The job (runScanJob):
//   1. Read    — ocr per photo (in parallel) or find-wine-list for a web link;
//                rows cleaned (numeric prices/vintages), one currency for the
//                whole list, overlapping photos de-duplicated.
//   2. Filter  — the deterministic "no red wines on this list" check, then the
//                colour/budget/dislike filters and an even 80-wine sample.
//   3. Pick    — recommend; retried once if it fails, and once more without the
//                soft preferences if it returns nothing for wines that qualify.
//   4. Tidy    — picks put into the shape every app version accepts.
//
// A scan needs an account: each step calls ocr / recommend / find-wine-list
// with the user's own token, so their per-account usage limits apply.
// Every step logs one line with counts and timings, keyed by jobId; a failure
// keeps its real cause in params.failure, shown in the app beside the Ref code.

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
const ANON_KEY = Deno.env.get('SUPABASE_ANON_KEY')!;
const SERVICE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

// Photos per scan, and the size of each (base64 characters ≈ 0.75 bytes each).
// The app sends a page as up to 3 overlapping tiles, so 12 covers ~4 pages.
// 4 pages × up to 4 tiles each (src/services/ocr.ts MAX_TILES) — it was 12,
// so 4 long screenshots failed outright (2026-12-07 sweep).
const MAX_IMAGES = 16;
const MAX_IMAGE_CHARS = 4_000_000;
const MAX_PDF_CHARS = 14_000_000;   // ≈10 MB PDF

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), { status, headers: { 'Content-Type': 'application/json' } });
}

interface ExtractedWine {
  name: string; producer: string; region: string;
  appellation?: string | null; grape?: string | null; colour?: string | null;
  vintage: number | null; menuPrice: number | null; currency: string;
  format?: string | null; // the size menuPrice is for — see FORMATS
}

// Sizes the readers report a price for. Anything else they send is dropped
// (left unknown) rather than guessed.
const FORMATS = new Set(['glass', 'half', '500ml', 'bottle', 'litre', 'magnum', '3L', '4.5L', '6L', '9L', '12L', '15L']);

// ---- List filters: colour check, preferences, the 80-wine sample -------------

function foldAccents(s: string | null | undefined): string {
  return (s ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
}

const COLOUR_TOKENS: Record<string, string[]> = {
  red: ['red'], white: ['white'], rose: ['rose'], sparkling: ['sparkling'],
  // Dessert wines are read as "sweet" (Sauternes, Tokaji) and Port/Sherry as
  // "fortified"; both answer a "sweet or fortified" request.
  'sweet-fortified': ['fortified', 'sweet'],
};
// The wine types that are colours. "Natural / Low Intervention" is a way of
// making wine, not a colour: recommend weighs it, the colour filter ignores it.
function colourTypes(types: string[] | undefined): string[] {
  return (types ?? []).filter((t) => t in COLOUR_TOKENS);
}
function colourMatches(colour: string | null | undefined, wineTypes: string[]): boolean {
  if (!colour) return false;
  const c = foldAccents(colour);
  return wineTypes.some((t) => (COLOUR_TOKENS[t] ?? []).some((tok) => c.includes(tok)));
}
const COLOUR_LABEL: Record<string, string> = {
  red: 'red', white: 'white', rose: 'rosé', sparkling: 'sparkling', 'sweet-fortified': 'sweet or fortified',
};
function describeColours(types: string[]): string {
  const names = types.map((t) => COLOUR_LABEL[t.toLowerCase()] ?? t.toLowerCase());
  if (names.length <= 1) return names[0] ?? 'matching';
  if (names.length === 2) return `${names[0]} or ${names[1]}`;
  return `${names.slice(0, -1).join(', ')} or ${names[names.length - 1]}`;
}
function confidentNoColourMatch(wines: ExtractedWine[], types: string[]): boolean {
  if (!types.length || !wines.length) return false;
  const positive = wines.some((w) => w.colour && colourMatches(w.colour, types));
  if (positive) return false;
  const classified = wines.filter((w) => !!w.colour).length;
  return classified >= Math.ceil(wines.length * 0.6);
}

interface ProfileFilters {
  dislikedRegions?: string[]; dislikedGrapes?: string[]; defaultBudget?: number | null;
  favouriteRegions?: string[]; favouriteGrapes?: string[];
}
// The shortlist the picking step reads. Long lists used to be sampled evenly
// by position, which on a 230-red list dropped Gouges, Mugnier and Thévenet
// and left only small growers Vinster couldn't vouch for. Now wines Vinster
// knows (a stored critic score, then a catalogue producer) are kept first, the
// rest sampled evenly, and the shortlist keeps the list's own order.
const SHORTLIST_SIZE = 120;

function preFilterWines(wines: ExtractedWine[], prefs: ProfileFilters | null | undefined, knowledge: Map<ExtractedWine, WineKnowledge> = new Map(), wanted: { place?: string; grape?: string } = {}): ExtractedWine[] {
  let filtered = wines;
  if (prefs?.dislikedRegions?.length) {
    filtered = filtered.filter((w) => !prefs.dislikedRegions!.some((r) =>
      foldAccents(w.region).includes(foldAccents(r)) ||
      foldAccents(w.appellation).includes(foldAccents(r))));
  }
  if (prefs?.dislikedGrapes?.length) {
    filtered = filtered.filter((w) => !prefs.dislikedGrapes!.some((g) =>
      foldAccents(w.grape).includes(foldAccents(g))));
  }
  // NB: do NOT apply prefs.defaultBudget as a hard ceiling here. It's only the
  // DEFAULT for the per-scan budget slider; the authoritative ceiling is the
  // per-scan budget applied in applyScanFilters. Filtering here too made the
  // effective ceiling min(profileDefault, scanBudget), so raising the scan slider
  // above the saved default still silently excluded wines.
  // This scan's preferred country/region and grape count like favourites, so
  // a long list keeps those wines in the shortlist.
  const place = foldAccents(wanted.place ?? '').trim();
  const grape = foldAccents(wanted.grape ?? '').trim();
  const isFavourite = (w: ExtractedWine) =>
    !!prefs?.favouriteRegions?.some((r) => foldAccents(w.region).includes(foldAccents(r))) ||
    !!prefs?.favouriteGrapes?.some((g) => foldAccents(w.grape).includes(foldAccents(g))) ||
    (place.length >= 3 && (foldAccents(w.region).includes(place) || foldAccents(w.appellation).includes(place))) ||
    (grape.length >= 3 && (foldAccents(w.grape).includes(grape) || foldAccents(w.name).includes(grape)));
  return knowledgeShortlist(filtered, knowledge, SHORTLIST_SIZE, isFavourite);
}

interface ScanPrefs {
  wineTypes?: string[]; styleProfiles?: string[]; budget?: number | null; budgetMin?: number | null; foodPairing?: string;
  preferredCountry?: string;
  preferredGrape?: string;
  favouriteRegions?: string[]; favouriteGrapes?: string[]; dislikedRegions?: string[]; dislikedGrapes?: string[];
  profileWineTypes?: string[]; profileStyleProfiles?: string[];
  topScoringMode?: boolean;
}
// For each currency on the list, the multiplier into the user's currency
// (null when no rate is known).
async function ratesToUserCurrency(admin: SupabaseClient, wines: ExtractedWine[], userCurrency: string): Promise<Map<string, number | null>> {
  const currencies = [...new Set(wines.map((w) => (w.currency || userCurrency).toUpperCase()))];
  const rates = await Promise.all(currencies.map((c) => conversionRate(admin, c, userCurrency)));
  return new Map(currencies.map((c, i) => [c, rates[i]]));
}

function applyScanFilters(wines: ExtractedWine[], preferences: ScanPrefs | null | undefined, userCurrency: string, rates: Map<string, number | null>): ExtractedWine[] {
  if (!preferences) return wines;
  let out = wines;
  // The budget is in the user's currency, so a price on a foreign list is
  // converted before comparing (€150 is over a £120 budget). A price with no
  // known rate is left for recommend to judge rather than filtered on a guess.
  const inUserCurrency = (w: ExtractedWine): number | null => {
    if (w.menuPrice == null) return null;
    const rate = rates.get((w.currency || userCurrency).toUpperCase());
    return rate == null ? null : w.menuPrice * rate;
  };
  const budget = preferences.budget;
  if (budget) out = out.filter((w) => { const p = inUserCurrency(w); return p == null || p <= budget; });
  const budgetMin = preferences.budgetMin;
  if (budgetMin) out = out.filter((w) => { const p = inUserCurrency(w); return p == null || p >= budgetMin; });
  const types = colourTypes(preferences.wineTypes);
  if (types.length) {
    const byColour = out.filter((w) => !w.colour || colourMatches(w.colour, types));
    if (byColour.length) out = byColour;
  }
  return out;
}

// ---- Server-to-server call to another edge function (buffered) --------------

// A failed call to another function: which one, its HTTP status, and a short
// detail code (truncated / parse / overloaded / timeout / network / http_NNN).
class FnError extends Error {
  constructor(public fn: string, public status: number, message: string, public detail: string) { super(message); this.name = 'FnError'; }
}

async function callFn(name: string, body: unknown, authHeader: string, timeoutMs = 70_000): Promise<any> {
  let res: Response;
  try {
    res = await fetch(`${SUPABASE_URL}/functions/v1/${name}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: authHeader, apikey: ANON_KEY },
      body: JSON.stringify(body),
      // Never wait forever on one step — a stalled call used to leave the job
      // stuck at "reading" for good.
      signal: AbortSignal.timeout(timeoutMs),
    });
  } catch (e) {
    const timedOut = e instanceof Error && (e.name === 'TimeoutError' || e.name === 'AbortError');
    throw new FnError(name, 0, `${name} ${timedOut ? 'timed out' : 'unreachable'}`, timedOut ? 'timeout' : 'network');
  }
  const text = await res.text();
  let json: any = null;
  try { json = text ? JSON.parse(text) : null; } catch { /* non-JSON */ }
  if (!res.ok) throw new FnError(name, res.status, json?.message || `${name} ${res.status}: ${text.slice(0, 200)}`, String(json?.detail ?? json?.error ?? `http_${res.status}`));
  return json;
}

// ---- Cleaning what the photo reader returns -----------------------------------

// "£45", "45,00", "1.200,50", "1,200.50" → a number; anything else → null.
function toNum(v: unknown): number | null {
  if (typeof v === 'number') return Number.isFinite(v) ? v : null;
  if (typeof v !== 'string') return null;
  let t = v.replace(/[^\d.,]/g, '');
  if (!t) return null;
  if (/,\d{1,2}$/.test(t)) t = t.replace(/\./g, '').replace(',', '.');
  else t = t.replace(/,/g, '');
  const n = parseFloat(t);
  return Number.isFinite(n) ? n : null;
}

// A vintage as printed. Two years for one wine ("2023/24", "2023/2024",
// "2019/22", "2023-24") mean the restaurant may serve either — Vinster assesses
// the YOUNGER (later) one (owner, 2026-12-15). Stripping the slash used to turn
// "2023/24" into 202324 and drop the vintage altogether.
function parseVintage(v: unknown): number | null {
  if (typeof v === 'number') return Number.isFinite(v) && v >= 1900 && v <= 2100 ? Math.round(v) : null;
  if (typeof v !== 'string') return null;
  const t = v.trim();
  const pair = t.match(/\b((?:19|20)\d{2})\s*[\/–—-]\s*(\d{2}|(?:19|20)\d{2})\b/);
  if (pair) {
    const a = Number(pair[1]);
    let b = Number(pair[2]);
    if (pair[2].length === 2) b = Math.floor(a / 100) * 100 + b + (b < a % 100 ? 100 : 0);
    const later = Math.max(a, b);
    return later >= 1900 && later <= 2100 && later - a <= 10 ? later : a;
  }
  const one = t.match(/\b((?:19|20)\d{2})\b/);
  return one ? Number(one[1]) : null;
}

// One wine row, made safe for the filters: numeric price and vintage, a name.
function cleanWine(w: any): ExtractedWine | null {
  if (!w || typeof w !== 'object') return null;
  const name = typeof w.name === 'string' ? w.name.trim() : '';
  const producer = typeof w.producer === 'string' ? w.producer.trim() : '';
  if (!name && !producer) return null;
  const vintage = parseVintage(w.vintage);
  const cur = typeof w.currency === 'string' && /^[A-Za-z]{3}$/.test(w.currency.trim()) ? w.currency.trim().toUpperCase() : '';
  return {
    ...w,
    name: name || producer,
    producer,
    region: typeof w.region === 'string' ? w.region : '',
    vintage: vintage != null && vintage >= 1900 && vintage <= 2100 ? Math.round(vintage) : null,
    menuPrice: toNum(w.menuPrice),
    currency: cur,
    format: typeof w.format === 'string' && FORMATS.has(w.format.trim()) ? w.format.trim() : null,
  };
}

// The local currency where the diner is, from the phone's time zone. Used only
// as the fallback for a photographed list that prints no currency at all.
const ZONE_CURRENCY: Record<string, string> = {
  'Europe/London': 'GBP', 'Europe/Belfast': 'GBP', 'Europe/Jersey': 'GBP', 'Europe/Guernsey': 'GBP', 'Europe/Isle_of_Man': 'GBP',
  'Europe/Copenhagen': 'DKK', 'Europe/Stockholm': 'SEK', 'Europe/Oslo': 'NOK', 'Atlantic/Reykjavik': 'ISK',
  'Europe/Zurich': 'CHF', 'Europe/Prague': 'CZK', 'Europe/Budapest': 'HUF', 'Europe/Warsaw': 'PLN',
  'Europe/Bucharest': 'RON', 'Europe/Sofia': 'EUR', 'Europe/Istanbul': 'TRY',
  'Asia/Tokyo': 'JPY', 'Asia/Hong_Kong': 'HKD', 'Asia/Singapore': 'SGD', 'Asia/Seoul': 'KRW', 'Asia/Shanghai': 'CNY',
  'Asia/Bangkok': 'THB', 'Asia/Kuala_Lumpur': 'MYR', 'Asia/Jakarta': 'IDR', 'Asia/Manila': 'PHP', 'Asia/Kolkata': 'INR',
  'Asia/Jerusalem': 'ILS', 'Asia/Tel_Aviv': 'ILS', 'Africa/Johannesburg': 'ZAR',
  'Australia/Sydney': 'AUD', 'Australia/Melbourne': 'AUD', 'Australia/Brisbane': 'AUD', 'Australia/Perth': 'AUD', 'Australia/Adelaide': 'AUD', 'Australia/Hobart': 'AUD', 'Australia/Darwin': 'AUD',
  'Pacific/Auckland': 'NZD', 'America/Toronto': 'CAD', 'America/Vancouver': 'CAD', 'America/Montreal': 'CAD', 'America/Edmonton': 'CAD', 'America/Halifax': 'CAD', 'America/Winnipeg': 'CAD',
  'America/Mexico_City': 'MXN', 'America/Sao_Paulo': 'BRL',
};
// Eurozone capitals and other cities in the euro area.
const EURO_ZONES = new Set([
  'Europe/Paris', 'Europe/Berlin', 'Europe/Madrid', 'Europe/Rome', 'Europe/Amsterdam', 'Europe/Brussels', 'Europe/Vienna',
  'Europe/Lisbon', 'Europe/Dublin', 'Europe/Helsinki', 'Europe/Athens', 'Europe/Luxembourg', 'Europe/Monaco', 'Europe/Malta',
  'Europe/Ljubljana', 'Europe/Bratislava', 'Europe/Tallinn', 'Europe/Riga', 'Europe/Vilnius', 'Europe/Zagreb', 'Atlantic/Madeira',
  'Atlantic/Canary', 'Atlantic/Azores', 'Europe/Andorra', 'Europe/San_Marino', 'Europe/Vatican', 'Europe/Busingen',
]);
function localCurrencyFor(timeZone: unknown): string | null {
  if (typeof timeZone !== 'string' || !timeZone) return null;
  if (ZONE_CURRENCY[timeZone]) return ZONE_CURRENCY[timeZone];
  if (EURO_ZONES.has(timeZone)) return 'EUR';
  if (/^America\/(New_York|Chicago|Denver|Los_Angeles|Phoenix|Anchorage|Detroit|Boise|Indiana|Kentucky|North_Dakota)/.test(timeZone) || timeZone === 'Pacific/Honolulu') return 'USD';
  return null;
}

// The currency of the town a diner typed for Find Online ("London" → GBP), so
// a list priced in another country's money is caught as the wrong restaurant.
const CITY_CURRENCY: Record<string, string> = {
  london: 'GBP', edinburgh: 'GBP', glasgow: 'GBP', manchester: 'GBP', birmingham: 'GBP', bristol: 'GBP', liverpool: 'GBP', leeds: 'GBP',
  oxford: 'GBP', cambridge: 'GBP', brighton: 'GBP', bath: 'GBP', york: 'GBP', cardiff: 'GBP', belfast: 'GBP', newcastle: 'GBP', norwich: 'GBP',
  dublin: 'EUR', paris: 'EUR', lyon: 'EUR', bordeaux: 'EUR', marseille: 'EUR', nice: 'EUR', beaune: 'EUR', reims: 'EUR', berlin: 'EUR', munich: 'EUR',
  hamburg: 'EUR', vienna: 'EUR', amsterdam: 'EUR', brussels: 'EUR', madrid: 'EUR', barcelona: 'EUR', 'san sebastian': 'EUR', lisbon: 'EUR', porto: 'EUR',
  rome: 'EUR', milan: 'EUR', florence: 'EUR', venice: 'EUR', naples: 'EUR', turin: 'EUR', alba: 'EUR', athens: 'EUR', helsinki: 'EUR',
  copenhagen: 'DKK', stockholm: 'SEK', oslo: 'NOK', zurich: 'CHF', geneva: 'CHF', basel: 'CHF', prague: 'CZK', budapest: 'HUF', warsaw: 'PLN',
  'new york': 'USD', brooklyn: 'USD', chicago: 'USD', boston: 'USD', 'san francisco': 'USD', 'los angeles': 'USD', seattle: 'USD', napa: 'USD', miami: 'USD',
  toronto: 'CAD', vancouver: 'CAD', montreal: 'CAD', sydney: 'AUD', melbourne: 'AUD', adelaide: 'AUD', auckland: 'NZD', wellington: 'NZD',
  tokyo: 'JPY', 'hong kong': 'HKD', singapore: 'SGD', 'cape town': 'ZAR', dubai: 'AED',
};
function cityCurrencyFor(city: unknown): string | null {
  if (typeof city !== 'string') return null;
  const c = city.split(',')[0].normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();
  return CITY_CURRENCY[c] ?? null;
}

// The list's own currency: the one most of its wines are priced in.
function listCurrencyOf(wines: ExtractedWine[]): string | null {
  const counts: Record<string, number> = {};
  for (const w of wines) if (w.currency) counts[w.currency] = (counts[w.currency] ?? 0) + 1;
  return Object.entries(counts).sort((a, b) => b[1] - a[1])[0]?.[0] ?? null;
}

// One currency for the whole list. A page with no £/€ sign falls back to the
// user's own currency while the other pages show the real one (photo 2 of a
// French list read as pounds) — so those pages take the real one too.
function unifyCurrency(perPhoto: ExtractedWine[][], userCurrency: string): void {
  const own = userCurrency.toUpperCase();
  const dominant = (ws: ExtractedWine[]) => {
    const counts: Record<string, number> = {};
    for (const w of ws) if (w.currency) counts[w.currency] = (counts[w.currency] ?? 0) + 1;
    return Object.entries(counts).sort((a, b) => b[1] - a[1])[0]?.[0] ?? '';
  };
  const pageCurrencies = perPhoto.map(dominant).filter(Boolean);
  const foreign = pageCurrencies.find((c) => c !== own);
  if (foreign && pageCurrencies.includes(own)) {
    for (const ws of perPhoto) if (dominant(ws) === own) for (const w of ws) w.currency = foreign;
  }
  for (const ws of perPhoto) for (const w of ws) if (!w.currency) w.currency = foreign ?? own;
}

// Merge the pages into one list. A repeat (overlapping photos) is the same
// name, producer AND vintage; different vintages or sizes of one wine (a vertical
// of Musar, a bottle and a magnum) are kept apart.
function mergePages(perPhoto: ExtractedWine[][]): ExtractedWine[] {
  const fold = (t: string | null | undefined) => foldAccents(t).replace(/[^a-z0-9]+/g, ' ').trim();
  const seen = new Set<string>();
  const out: ExtractedWine[] = [];
  for (const w of perPhoto.flat()) {
    const key = `${fold(w.name)}|${fold(w.producer)}|${w.vintage ?? (w.menuPrice != null ? `nv${w.menuPrice}` : 'nv')}|${w.format ?? 'bottle'}`;
    if (seen.has(key)) continue;
    seen.add(key);
    out.push(w);
  }
  return out;
}

// ---- Phone-side failures ----------------------------------------------------------

// A failure on the phone (before or while sending): logged with its reference
// code so it can be found later even though no job ran.
function logClientError(req: Request, body: any): Response {
  console.error('[scan-client-error]', JSON.stringify({
    ref: String(body.ref ?? '').slice(0, 12), stage: String(body.stage ?? '').slice(0, 40),
    message: String(body.message ?? '').slice(0, 300), source: String(body.source ?? '').slice(0, 20),
    country: req.headers.get('cf-ipcountry') ?? null,
  }));
  return json({ ok: true });
}

// ---- The scan job ---------------------------------------------------------------

interface ScanJob {
  admin: SupabaseClient;
  jobId: string;
  params: Record<string, any>;
  images: string[];
  sourceUrl: string | null;
  pdfBase64: string | null;
  currency: string;
  scanPreferences: ScanPrefs;
  profile: ProfileFilters;
  authHeader: string;
}

async function runScanJob(job: ScanJob): Promise<void> {
  const { admin, jobId, params, images, sourceUrl, pdfBase64, currency, scanPreferences, profile, authHeader } = job;
  // Photos are taken where the diner is, so a list with no printed currency
  // falls back to the local one (a Copenhagen list → DKK, not the diner's GBP).
  // A printed symbol always wins; online lists and shared PDFs can come from
  // anywhere, so they keep the diner's own currency as the fallback.
  const localCurrency = localCurrencyFor(params.timeZone);
  const photoFallback = localCurrency ?? currency;
  const fromWeb = !!(sourceUrl || pdfBase64);   // read by find-wine-list, not ocr
  // Write to the job row, checking the result and trying once more on failure.
  const patch = async (fields: Record<string, unknown>): Promise<boolean> => {
    for (let i = 0; i < 2; i++) {
      try {
        const { error } = await admin.from('scan_jobs').update({ ...fields, updated_at: new Date().toISOString() }).eq('id', jobId);
        if (!error) return true;
        console.error('[scan-start] job write failed', jobId, error.message);
      } catch (e) {
        console.error('[scan-start] job write threw', jobId, e instanceof Error ? e.message : e);
      }
    }
    return false;
  };
  // The final done/error write: if it can't be saved, at least end the job
  // so the app doesn't sit waiting for the stall timeout.
  const finish = async (fields: Record<string, unknown>) => {
    if (!(await patch(fields))) await patch({ status: 'error', error: 'save failed' });
  };
  // Touch updated_at so the app (src/api/scanJob.ts, 150s stall window) sees
  // the job is still alive through long recommend calls and retries.
  const heartbeat = () => patch({});

  const t0 = Date.now();
  const elapsed = () => Date.now() - t0;
  // Which step we're on — decides the message if it fails.
  let stage: 'reading' | 'picking' = 'reading';
  // One line per step (counts + timings), findable by jobId in the logs.
  const log = (event: string, extra: Record<string, unknown> = {}) =>
    console.log('[scan-start]', JSON.stringify({ jobId, event, ms: elapsed(), ...extra }));
  try {
    await patch({ status: 'reading' });
    // Read every photo in parallel (one bad shot doesn't sink the batch), or
    // the online list (one call, chunked inside find-wine-list).
    const results = sourceUrl
      ? await Promise.allSettled([callFn('find-wine-list', { action: 'read', url: sourceUrl, currency }, authHeader, 120_000)])
      : pdfBase64
      ? await Promise.allSettled([callFn('find-wine-list', { action: 'readPdf', pdfBase64, currency }, authHeader, 120_000)])
      : await Promise.allSettled(images.map((b64) => callFn('ocr', { imageBase64: b64, currency: photoFallback }, authHeader, 75_000)));

    const perPhoto: ExtractedWine[][] = [];
    const failures: FnError[] = [];
    // An online list's pages (or text pieces) read and not read, as counted by
    // find-wine-list — reported to the app like photos (see 'done' below).
    let webParts = { read: 0, unread: 0 };
    for (const r of results) {
      if (r.status === 'fulfilled') {
        const ws = Array.isArray(r.value?.wines) ? r.value.wines : [];
        perPhoto.push(ws.map(cleanWine).filter((w: ExtractedWine | null): w is ExtractedWine => !!w));
        if (fromWeb) webParts = { read: Number(r.value?.partsRead) || 0, unread: Number(r.value?.partsUnread) || 0 };
      } else {
        failures.push(r.reason instanceof FnError ? r.reason : new FnError('ocr', 0, String(r.reason), 'other'));
      }
    }

    // Photos fell back to the local currency, so that is the one to fill gaps
    // with; online lists and PDFs fell back to the diner's own.
    unifyCurrency(perPhoto, fromWeb || pdfBase64 ? currency : photoFallback);
    const wines = mergePages(perPhoto);
    // Find Online: a list priced in another country's money isn't the
    // restaurant in the town the diner typed (a US list for a London search).
    // A list read in the diner's own currency only because nothing on it said
    // otherwise takes the town's currency instead.
    const cityCurrency = fromWeb ? cityCurrencyFor(params.listCity) : null;
    const readCurrency = listCurrencyOf(wines);
    if (cityCurrency && readCurrency && readCurrency !== cityCurrency) {
      if (readCurrency === currency.toUpperCase()) {
        for (const w of wines) if (w.currency === readCurrency) w.currency = cityCurrency;
      } else {
        await finish({ status: 'error', extracted_wines: wines, params: { ...params, failure: `read:wrong_place:${readCurrency}` },
          error: `This list is priced in ${readCurrency}, so it doesn't look like the right restaurant in ${String(params.listCity).split(',')[0].trim()}. Try another result, or use Scan a List or Upload a List instead.` });
        return;
      }
    }
    log('read', {
      photos: fromWeb ? 0 : images.length, photosRead: perPhoto.length, photosFailed: failures.length,
      failures: failures.map((f) => `${f.fn}:${f.detail}`), wines: wines.length,
      ...(fromWeb ? { partsRead: webParts.read, partsUnread: webParts.unread } : {}),
    });

    if (!wines.length) {
      const f = failures[0];
      // find-wine-list's own answers carry a message for the user (no list
      // found, site blocked, too many reads); a timeout or a crashed worker
      // only has callFn's technical fallback ("find-wine-list timed out"), so
      // it gets a plain "try again".
      const userFacing = !!f && !f.message.startsWith(f.fn);
      const msg = fromWeb
        ? (!f
          ? "Vinster couldn't find a wine list on that website. Try another result, or use Scan a List or Upload a List instead."
          : userFacing
            ? f.message
            : "Vinster couldn't read this list just now. Please try again in a moment.")
        : f?.detail === 'truncated'
          ? 'This list has too much on it to read in one photo. Take it in two or three photos, one section at a time, and upload them together.'
          : f && ['timeout', 'network', 'overloaded', 'parse', 'other'].includes(f.detail) && f.status !== 429
            ? "Vinster couldn't read the list just now — this usually isn't your photo. Please try again in a moment."
            : f?.status === 429
              ? f.message
              : "Vinster couldn't find any wines in this photo. Make sure the wine list fills the frame, the text is in focus, and there's no glare or shadow across it.";
      await finish({ status: 'error', error: msg, params: { ...params, failure: f ? `read:${f.fn}:${f.detail}` : 'read:no_wines' } });
      return;
    }

    await patch({ status: 'recommending', extracted_wines: wines });
    stage = 'picking';

    // "No {colour} wines on this list" — deterministic, before recommend.
    const requestedColours = colourTypes(scanPreferences.wineTypes);
    if (requestedColours.length && confidentNoColourMatch(wines, requestedColours)) {
      await finish({ status: 'error', extracted_wines: wines,
        params: { ...params, failure: 'pick:no_colour' },
        error: `There appear to be no ${describeColours(requestedColours)} wines on this list. Please double check the wine list or reset your request and try again. Cheers!` });
      return;
    }

    // Preference filters (colour, budget) BEFORE the 80-wine cap, so a long
    // list isn't cut to its first 80 (often all sparkling/white) first.
    const rates = await ratesToUserCurrency(admin, wines, currency);
    // The budget slider is in the diner's HOME currency; abroad with "use local
    // currency" the scan runs in the local one, so convert the budget into it
    // first — £100 used to be read as 100 DKK and filter out almost every wine.
    const budgetCurrency = typeof params.budgetCurrency === 'string' && /^[A-Za-z]{3}$/.test(params.budgetCurrency) ? params.budgetCurrency.toUpperCase() : null;
    if (budgetCurrency && budgetCurrency !== currency.toUpperCase() && (scanPreferences.budget || scanPreferences.budgetMin)) {
      const r = await conversionRate(admin, budgetCurrency, currency);
      const conv = (v: number | null | undefined) => (v && r ? Math.round(v * r) : null);
      // No known rate: drop the budget rather than filter on the wrong number.
      scanPreferences.budget = conv(scanPreferences.budget);
      scanPreferences.budgetMin = conv(scanPreferences.budgetMin);
      log('budget_converted', { from: budgetCurrency, to: currency, rate: r });
    }
    const candidates = applyScanFilters(wines, scanPreferences, currency, rates);
    const knowledge = await fetchListKnowledge(admin, candidates);
    const shortlist = preFilterWines(candidates, profile, knowledge, { place: scanPreferences.preferredCountry, grape: scanPreferences.preferredGrape });
    const winesForRecommend = withKnowledge(shortlist, knowledge);
    log('filtered', {
      candidates: candidates.length,
      forRecommend: winesForRecommend.length,
      known: shortlist.filter((w) => isKnown(knowledge.get(w))).length,
    });

    const recBody = {
      wines: winesForRecommend,
      wineTypes: scanPreferences.wineTypes,
      styleProfiles: scanPreferences.styleProfiles,
      budget: scanPreferences.budget,
      budgetMin: scanPreferences.budgetMin,
      foodPairing: scanPreferences.foodPairing,
      preferredCountry: scanPreferences.preferredCountry,
      preferredGrape: scanPreferences.preferredGrape,
      favouriteRegions: scanPreferences.favouriteRegions,
      favouriteGrapes: scanPreferences.favouriteGrapes,
      dislikedRegions: scanPreferences.dislikedRegions,
      dislikedGrapes: scanPreferences.dislikedGrapes,
      profileWineTypes: scanPreferences.profileWineTypes,
      profileStyleProfiles: scanPreferences.profileStyleProfiles,
      // No preferences set = top-scoring picks, as the results screen says
      // (and as Fresh alternatives already asked for).
      topScoringMode: scanPreferences.topScoringMode === true,
      currency,
      stream: false,
      // Already filtered and shortlisted here — recommend mustn't do it again.
      shortlisted: true,
    };

    // One bad answer from the picking step (an overload, a garbled reply)
    // used to end the scan. Try once more while there's time.
    let rec: any;
    try {
      await heartbeat();
      rec = await callFn('recommend', recBody, authHeader, 80_000);
    } catch (e) {
      const fe = e instanceof FnError ? e : new FnError('recommend', 0, String(e), 'other');
      log('recommend_failed', { detail: fe.detail, status: fe.status });
      if (fe.status === 429 || elapsed() > 100_000) throw fe;
      await heartbeat();
      rec = await callFn('recommend', recBody, authHeader, 80_000);
      log('recommend_retry_ok');
    }

    let recWines = Array.isArray(rec?.wines) ? rec.wines : [];
    // Safety net: wines passed the colour/budget filters but no picks came
    // back — ask once more without the soft preferences (style, food,
    // country, Vinster's Observations), so a list that HAS suitable wines
    // never ends in an error.
    if (!recWines.length && winesForRecommend.length && elapsed() < 120_000) {
      log('empty_picks_retry', { qualifying: winesForRecommend.length });
      try {
        await heartbeat();
        const retry = await callFn('recommend', {
          ...recBody, styleProfiles: [], foodPairing: '', preferredCountry: '', preferredGrape: '', profileWineTypes: [], profileStyleProfiles: [], useTasteProfile: false,
        }, authHeader, 80_000);
        const again = Array.isArray(retry?.wines) ? retry.wines : [];
        if (again.length) { rec = retry; recWines = again; }
      } catch (e) {
        log('empty_picks_retry_failed', { detail: e instanceof FnError ? e.detail : 'other' });
      }
    }
    if (!recWines.length) {
      await finish({ status: 'error', extracted_wines: wines, params: { ...params, failure: 'pick:none_matched' },
        error: 'No wines on this list matched your preferences. Try widening your budget or clearing a filter, then scan again.' });
      return;
    }

    // Tidy the picks into the shape every app version accepts (see tidyPick).
    rec = { ...rec, summary: typeof rec?.summary === 'string' ? rec.summary : '', wines: recWines.slice(0, 3).map(tidyPick) };

    // How many photos (or online-list parts) couldn't be read, so the app can
    // say the picks come from part of the list.
    const photos = fromWeb
      ? { photosSent: webParts.read + webParts.unread, photosFailed: webParts.unread }
      : { photosSent: images.length, photosFailed: failures.length, photosBusy: failures.filter((f) => f.status === 429).length };
    // Say when the list was priced in another currency and converted for the
    // budget (the app shows a line on the results).
    const listCurrency = listCurrencyOf(wines);
    if (listCurrency && listCurrency !== currency.toUpperCase() && rates.get(listCurrency) != null) {
      rec = { ...rec, listCurrency, convertedTo: currency.toUpperCase() };
    }
    await finish({ status: 'done', extracted_wines: wines, result: rec, params: { ...params, ...photos } });
    log('done', { picks: rec.wines.length });
  } catch (err) {
    const fe = err instanceof FnError ? err : null;
    const message = err instanceof Error ? err.message : String(err);
    log('failed', { stage, fn: fe?.fn, detail: fe?.detail, status: fe?.status, message: message.slice(0, 200) });
    // Say which step failed and whose problem it is — never blame the photo
    // for a server hiccup (and never mention a photo for a list read online).
    const userMsg = fe?.status === 429
      ? message
      : stage === 'reading'
        ? (fromWeb
          ? "Vinster couldn't read this list just now. Please try again in a moment."
          : "Vinster couldn't read the list just now — this usually isn't your photo. Please try again in a moment.")
        : (fromWeb
          ? "Vinster read this list but couldn't finish choosing your wines just now. Please try again in a moment."
          : 'Vinster read your list but couldn\'t finish choosing your wines just now — it isn\'t your photo. Please try again in a moment.');
    await finish({
      // The real reason (step, function, code), kept with the job so the app
      // shows it beside the reference code and it can be looked up later.
      params: { ...params, failure: `${stage}:${fe ? `${fe.fn}:${fe.detail}` : 'error'}:${message.slice(0, 160)}` },
      status: 'error',
      error: userMsg,
    });
  }
}

// ---- Tidying picks ----------------------------------------------------------------

// Put one pick into the shape every app version accepts. A wine Vinster has no
// critic data for comes back with criticScore null (never invented); older apps
// rejected null and threw the whole result away, so it's sent as 0, which the
// results screen shows as "no score". Optional text the app takes as
// "text or absent" is dropped when empty; labels outside the app's lists get a
// neutral value. (src/services/recommender.ts applies the same rules in the app.)
const VINTAGE_LABELS = ['Exceptional', 'Excellent', 'Good', 'Average', 'Challenging', 'Poor'];
const WINDOW_STATUSES = ['Too Young', 'Approaching', 'Peak', 'Fading', 'Past Peak'];
const RARITY_LABELS = ['Very Rare', 'Rare', 'Uncommon', 'Widely Available'];

function tidyPick(w: any): Record<string, unknown> {
  const num = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? v : null);
  const text = (v: unknown) => (typeof v === 'string' ? v : '');
  const textOrNull = (v: unknown) => (typeof v === 'string' ? v : null);
  const va = w?.vintageAssessment ?? {};
  const dw = w?.drinkingWindow ?? {};
  const ra = w?.rarityAssessment ?? {};
  const score = num(w?.criticScore);
  const { appellation, grape, ...rest } = w ?? {};
  return {
    ...rest,
    ...(typeof appellation === 'string' ? { appellation } : {}),
    ...(typeof grape === 'string' ? { grape } : {}),
    name: text(w?.name), producer: text(w?.producer), region: text(w?.region),
    vintage: num(w?.vintage),
    criticScore: score != null && score >= 0 && score <= 100 ? score : 0,
    criticScoreNote: textOrNull(w?.criticScoreNote),
    valueNote: textOrNull(w?.valueNote),
    standoutNote: textOrNull(w?.standoutNote),
    outsidePreferences: textOrNull(w?.outsidePreferences),
    repeatNote: textOrNull(w?.repeatNote),
    rationale: textOrNull(w?.rationale),
    topPickReasons: Array.isArray(w?.topPickReasons) ? w.topPickReasons.filter((t: unknown) => typeof t === 'string') : null,
    vintageAssessment: { label: VINTAGE_LABELS.includes(va.label) ? va.label : 'Good', notes: text(va.notes) },
    drinkingWindow: { from: num(dw.from), to: num(dw.to), status: WINDOW_STATUSES.includes(dw.status) ? dw.status : 'Peak', notes: text(dw.notes) },
    rarityAssessment: { label: RARITY_LABELS.includes(ra.label) ? ra.label : 'Widely Available', notes: text(ra.notes) },
  };
}

// ---- Entry point -------------------------------------------------------------------

Deno.serve(async (req) => {
  const admin = createClient(SUPABASE_URL, SERVICE_KEY);

  try {
    const body = await req.json().catch(() => ({}));

    // Only a log line — taken without a sign-in check, as the failure being
    // reported can be the sign-in itself.
    if (body.action === 'client_error') return logClientError(req, body);

    const auth = await requireSignedIn(req);
    if (auth instanceof Response) return auth;
    const authHeader = req.headers.get('Authorization')!;

    // Accept `images` (array, multi-screenshot) or a single `imageBase64`.
    const images: string[] = Array.isArray(body.images) ? body.images
      : body.imageBase64 ? [body.imageBase64] : [];
    // Find Online: a web link to the restaurant's list instead of photos. The
    // find-wine-list function locates and reads it; everything after is shared.
    const sourceUrl: string | null = typeof body.sourceUrl === 'string' && /^https?:\/\//i.test(body.sourceUrl) ? body.sourceUrl : null;
    // A PDF wine list shared straight into Vinster (read by find-wine-list).
    const pdfBase64: string | null = typeof body.pdfBase64 === 'string' && body.pdfBase64.length <= MAX_PDF_CHARS ? body.pdfBase64 : null;
    const params = { ...(body.params ?? {}) } as Record<string, any>;
    const scanPreferences: ScanPrefs = params.scanPreferences ?? {};
    const profile: ProfileFilters = params.profile ?? null;
    const currency: string = (params.currency ?? 'GBP').toString();

    if (!images.length && !sourceUrl && !pdfBase64) {
      return json({ error: 'images required' }, 400);
    }
    if (images.length > MAX_IMAGES || images.some((b) => typeof b !== 'string' || b.length > MAX_IMAGE_CHARS)) {
      return json({ error: 'too_many_images', message: 'That is more of the list than Vinster can read at once — send up to 4 pages, one photo each.' }, 400);
    }

    // A retried upload (the phone timed out but the first request got through)
    // must not start a second, paid scan: the same clientRef returns the same job.
    const clientRef = typeof body.clientRef === 'string' ? body.clientRef.slice(0, 64) : '';
    if (clientRef) {
      const { data: existing } = await admin.from('scan_jobs').select('id').eq('params->>clientRef', clientRef)
        .eq('user_id', auth.userId).gte('created_at', new Date(Date.now() - 15 * 60_000).toISOString()).limit(1);
      if (existing?.length) return json({ jobId: existing[0].id });
      params.clientRef = clientRef;
    }

    const { data: job, error: insertError } = await admin
      .from('scan_jobs')
      .insert({ user_id: auth.userId, status: 'pending', params })
      .select('id')
      .single();
    if (insertError || !job?.id) throw new Error(`could not create scan job: ${insertError?.message ?? 'no id'}`);
    const jobId = job.id as string;

    const work = runScanJob({ admin, jobId, params, images, sourceUrl, pdfBase64, currency, scanPreferences, profile, authHeader });

    try { (globalThis as any).EdgeRuntime?.waitUntil?.(work); }
    catch { /* if unavailable, the promise still runs while the worker lives */ }

    return json({ jobId });
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    console.error('scan-start error:', message);
    return new Response(
      JSON.stringify({ error: 'scan_start_failed', message: 'Could not start the scan. Please try again.' }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});
