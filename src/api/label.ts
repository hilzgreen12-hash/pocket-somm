import * as ImageManipulator from 'expo-image-manipulator';
import { shareInFlight } from '../utils/inFlight';
import { File, Paths } from 'expo-file-system';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { Image as RNImage } from 'react-native';
import { invokeResilient, isNetworkError } from './invokeResilient';
import { streamPairings } from './pairingsStream';
import { streamEdgeFunction } from './streamEdge';
import { supabase } from './supabase';
import type { WineDetails, WineIntelligence, Pairing, WineDetailsComplete, DietaryFilters } from '../types/wine';
import { withBordeauxInfo } from '../constants/bordeauxClassification';
import { wineNameKey } from '../utils/wineIdentity';
import { numberedEditionResults } from '../utils/numberedEditions';

// All edge calls go through invokeResilient, which attaches the user's JWT (via
// the supabase client), applies a per-call timeout, and retries transport
// failures — the long AI calls here are exactly the ones that drop on cellular.
async function invokeFunction(name: string, body: unknown): Promise<unknown> {
  return invokeResilient(name, body);
}

// The longest side the label reader sees at full detail — anything larger is
// shrunk by the AI itself, losing small print.
const LABEL_MAX_SIDE = 1568;

// A label photo, sized for reading: the longest side brought down to
// LABEL_MAX_SIDE, never enlarged (enlarging a small image only blurs it). The
// old fixed 1200px width enlarged small images and left tall screenshots so tall
// that the reader shrank them again.
export async function prepareImageBase64(uri: string): Promise<string> {
  let width = 0;
  let height = 0;
  try {
    const probe = await ImageManipulator.manipulateAsync(uri, [], {});
    width = probe.width;
    height = probe.height;
  } catch { /* unknown size — resized to the limit below */ }
  const longSide = Math.max(width, height);
  const resize = !longSide
    ? [{ resize: { width: 1200 } }]
    : longSide > LABEL_MAX_SIDE
      ? [{ resize: width >= height ? { width: LABEL_MAX_SIDE } : { height: LABEL_MAX_SIDE } }]
      : [];
  const manipulated = await ImageManipulator.manipulateAsync(
    uri,
    resize,
    { compress: 0.85, format: ImageManipulator.SaveFormat.JPEG, base64: true }
  );
  if (!manipulated.base64) throw new Error('Failed to encode image');
  return manipulated.base64;
}

export async function scanLabel(base64Image: string): Promise<WineDetails> {
  const data = await invokeFunction('scan-label', { base64Image }) as WineDetails;
  return reconcileScannedIdentity(data);
}

// The vision model sometimes reads a famous fantasy-named cuvée (Palladius,
// Sassicaia, Columella…) as the PRODUCER, leaving the real estate off — so the
// intel title and "producer range" then read "Palladius" instead of "Sadie
// Family". When the scanned "producer" is actually a known CUVÉE in Vinster's
// catalogue, swap it back: adopt the catalogue's real producer and set the cuvée
// as the wine name. Best-effort — any lookup failure returns the scan untouched.
async function reconcileScannedIdentity(data: WineDetails): Promise<WineDetails> {
  let result = data;
  try {
    const scannedProducer = (data.producer ?? '').trim();
    const scannedName = (data.wineName ?? '').trim();
    const norm = (s: string) => s.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();
    const np = norm(scannedProducer);
    // Only when we DON'T already have a distinct producer + cuvée pair — i.e. the
    // wine name is missing or just repeats the "producer".
    if (scannedProducer.length >= 3 && (!scannedName || norm(scannedName) === np)) {
      const matches = await searchWines(scannedProducer);
      // A catalogue row whose CUVÉE equals the scanned "producer", under a genuinely
      // different producer — that's the misread we want to correct.
      const hit = matches.find((m) => m.wineName && norm(m.wineName) === np && norm(m.producer) !== np);
      if (hit) {
        result = {
          ...data,
          producer: hit.producer,
          wineName: hit.wineName,
          region: (data.region ?? '').trim() || hit.region || data.region,
          grape: (data.grape ?? '').trim() || hit.grape || data.grape,
          style: (data.style ?? '').trim() || hit.style || data.style,
        };
      }
    }
  } catch {
    /* leave result as the raw scan */
  }
  // Classified Bordeaux: fill the classification (wine name) + appellation
  // (region) when blank. Shared with the non-scan intel paths (see generateWineIntel).
  return withBordeauxInfo(result);
}

export interface WineSearchResult {
  producer: string;
  wineName: string | null;
  region: string | null;
  style: string | null;
  // Wine colour ('red' | 'white' | 'rosé') — its own catalog attribute, so a rosé
  // Champagne (style 'Sparkling') still reads as rosé. Drives the search-result dot.
  // Optional: only catalog results carry it; other constructors can omit it.
  colour?: string | null;
  grape: string | null;
  // True when this came from the sound-alike fallback (the typed words didn't
  // match exactly) — the dropdown labels these "Did you mean…".
  suggested?: boolean;
  // A 4-digit vintage typed into the search ("Forts de Latour 2009") — stripped
  // before matching the (vintage-less) catalog, then carried onto every result so
  // picking one fills the vintage too. Null when the query had no vintage.
  vintage: string | null;
}

// Predictive wine typeahead for manual entry — returns real wines matching the
// partial query, with clean/consistent formatting, to fill the identity fields.
// Second step of the typeahead, run only after the user pauses and the catalogue
// found no direct match: one Wine-Searcher check of the typed name (server-side,
// cached, budgeted). Returns the wine only when Wine-Searcher recognises it — a
// real wine, split into producer / name from the user's own words.
export async function searchWinesWeb(query: string): Promise<WineSearchResult[]> {
  const raw = query.trim();
  if (raw.length < 5) return [];
  const vintage = raw.match(/\b(?:19|20)\d{2}\b/)?.[0] ?? null;
  try {
    const { data, error } = await supabase.functions.invoke('wine-search', { body: { query: raw, web: true } });
    if (error || !Array.isArray(data?.results)) return [];
    return data.results.map((r: { producer: string; wineName: string | null; region: string | null; style: string | null; grape: string | null }) => ({
      producer: r.producer, wineName: r.wineName ?? null, region: r.region ?? null, style: r.style ?? null, colour: null, grape: r.grape ?? null, vintage,
    }));
  } catch {
    return [];
  }
}

// Speed (owner, 2026-12-17 — typeahead felt slow): finished searches are kept
// for the session, so retyping or backspacing is instant, and a typeahead
// search cancels the one before it so stale requests don't queue ahead of the
// one the user is waiting for.
const SEARCH_CACHE_MAX = 200;
const searchCache = new Map<string, WineSearchResult[]>();
let typeaheadAbort: AbortController | null = null;

export async function searchWines(query: string, opts?: { typeahead?: boolean }): Promise<WineSearchResult[]> {
  const raw = query.trim();
  if (raw.length < 3) return [];
  const cacheKey = raw.toLowerCase().replace(/\s+/g, ' ');
  const cached = searchCache.get(cacheKey);
  if (cached) return cached;
  let signal: AbortSignal | undefined;
  if (opts?.typeahead) {
    typeaheadAbort?.abort();
    typeaheadAbort = new AbortController();
    signal = typeaheadAbort.signal;
  }
  const failed = { v: false };
  const out = await searchWinesUncached(raw, signal, failed);
  // Only a search that actually answered is kept: an aborted one, or one that
  // failed (timeout, offline, server error), returns [] but must be retried
  // next time, not remembered as "no matches" (bug check, 2026-12-17).
  if (!signal?.aborted && !failed.v) {
    searchCache.set(cacheKey, out);
    if (searchCache.size > SEARCH_CACHE_MAX) searchCache.delete(searchCache.keys().next().value as string);
  }
  return out;
}

async function searchWinesUncached(raw: string, signal?: AbortSignal, failed: { v: boolean } = { v: false }): Promise<WineSearchResult[]> {
  // Numbered NV editions (Pierre Paillard Les Parcelles XIX…): list every
  // confirmed edition to pick from — the numeral isn't a vintage (owner, 2026-12-30).
  const editions = numberedEditionResults(raw);
  if (editions) return editions;
  // The catalog stores wines WITHOUT a vintage, so a query like "Forts de Latour
  // 2009" never matches. Pull a 4-digit vintage out of the query, match the
  // catalog on the name part only, then carry the vintage onto every result so
  // picking one fills the vintage too.
  const vintageMatch = raw.match(/\b(?:19|20)\d{2}\b/);
  const vintage = vintageMatch ? vintageMatch[0] : null;
  const q = vintage ? raw.replace(vintageMatch![0], ' ').replace(/\s{2,}/g, ' ').trim() : raw;
  if (q.length < 3) return [];
  // Catalog ONLY — the trigram-indexed wines_catalog (public-readable) is the
  // single source of truth for the typeahead. Deliberately NO generative
  // fallback: an LLM "correction" can hallucinate a plausible-but-fake wine from
  // garbled input (e.g. a dictation misread), so the typeahead can only ever
  // return REAL wines. An unmatched query returns []; the UI then offers
  // "Use '<typed text>' — enter it yourself".
  try {
    // Ask for more than we show so that collapsing duplicate rows (the same wine
    // filed twice with different winery-word / region splits — e.g. "Pontet-Canet"
    // and "Château Pontet-Canet") still leaves a full list of DISTINCT wines.
    const req = supabase.rpc('search_wines_catalog', { q, lim: 16 });
    const { data, error } = await (signal ? req.abortSignal(signal) : req);
    if (error || !Array.isArray(data)) { failed.v = true; return []; }
    const mapped = data.map((r: { producer: string; wine_name: string | null; region: string | null; style: string | null; colour?: string | null; grape: string | null }) => ({
      producer: r.producer,
      wineName: r.wine_name ?? null,
      region: r.region ?? null,
      style: r.style ?? null,
      colour: r.colour ?? null,
      grape: r.grape ?? null,
      vintage,
    }));
    // Collapse duplicate catalog rows for the SAME wine identity, keeping the
    // first (best-ranked) and capping at 8 shown. Uses the shared identity key,
    // so winery-type words and name-split differences no longer show twice.
    const seen = new Set<string>();
    const deduped: WineSearchResult[] = [];
    for (const r of mapped) {
      const key = wineNameKey(r.producer, r.wineName);
      if (key && seen.has(key)) continue;
      if (key) seen.add(key);
      deduped.push(r);
      if (deduped.length >= 8) break;
    }
    if (deduped.length >= 4) return deduped;
    // Few or no exact matches — likely a typo ("Even Sadie", "Palladous") or a
    // partial match that isn't what they meant ("Even" → Evening Land). Add the
    // catalogue's sound-alike + alias suggestions after the exact ones. Still
    // catalogue-only: every suggestion is a REAL wine, never a generated guess.
    const seenKeys = new Set(deduped.map((r) => wineNameKey(r.producer, r.wineName)).filter(Boolean) as string[]);
    if (signal?.aborted) return [];
    const extra = (await soundsLikeCatalog(q, vintage, signal, failed)).filter((r) => {
      const k = wineNameKey(r.producer, r.wineName);
      return !k || !seenKeys.has(k);
    });
    return [...deduped, ...extra].slice(0, 8);
  } catch {
    failed.v = true;
    return [];
  }
}

async function soundsLikeCatalog(q: string, vintage: string | null, signal?: AbortSignal, failed?: { v: boolean }): Promise<WineSearchResult[]> {
  const req = supabase.rpc('catalog_sounds_like', { q, lim: 12 });
  const { data, error } = await (signal ? req.abortSignal(signal) : req);
  if (error || !Array.isArray(data)) { if (failed) failed.v = true; return []; }
  if (data.length === 0) return [];
  // colour / grape / style arrive from migration 151 on; absent before it.
  const rows = data as { producer: string; wine_name: string | null; region: string | null; score: number; colour?: string | null; grape?: string | null; style?: string | null }[];
  // Keep only the clearly-better matches (within 70% of the best score).
  const top = rows[0].score ?? 0;
  const seen = new Set<string>();
  const out: WineSearchResult[] = [];
  for (const r of rows) {
    if ((r.score ?? 0) < top * 0.7) break;
    const key = wineNameKey(r.producer, r.wine_name ?? null);
    if (key && seen.has(key)) continue;
    if (key) seen.add(key);
    out.push({ producer: r.producer, wineName: r.wine_name ?? null, region: r.region ?? null, style: r.style ?? null, colour: r.colour ?? null, grape: r.grape ?? null, vintage, suggested: true });
    if (out.length >= 6) break;
  }
  return out;
}

export interface WineCandidate {
  wineName: string;
  region: string | null;
  style: string | null;
}

// Normalized key for de-duplicating candidates that are the SAME wine listed
// under slightly different names. Strips (a) the Bordeaux-style CLASSIFICATION
// phrases that get appended inconsistently (a classification, not a distinct
// cuvée), so "Château Batailley" and "Château Batailley Grand Cru Classé"
// collapse to one; and (b) the estate qualifier "Château"/"Domaine" that Claude
// sometimes includes on one variant and drops on another, so "Roc de Cambes" and
// "Château Roc de Cambes" collapse too. Deliberately leaves cuvée words (Réserve,
// Cuvée…), "Clos" (part of real appellation names like Clos de Vougeot) and
// Burgundy "Grand Cru" (an appellation tier) intact — those mark real, distinct
// wines that must stay separate.
export function candidateKey(name: string): string {
  return (name ?? '')
    .normalize('NFD').replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .replace(/\b(premier|deuxieme|troisieme|quatrieme|cinquieme|1er|2eme|3eme|4eme|5eme)?\s*grand\s+cru\s+classe\b/g, ' ')
    .replace(/\bcru\s+classe\b/g, ' ')
    .replace(/\bcru\s+bourgeois(\s+(exceptionnel|superieur))?\b/g, ' ')
    .replace(/\bclasse?\s+en\s+\d{4}\b/g, ' ')
    .replace(/\b1855\b/g, ' ')
    .replace(/\b(chateaux?|domaines?)\b/g, ' ')
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();
}

function dedupeCandidates(list: WineCandidate[]): WineCandidate[] {
  const byKey = new Map<string, WineCandidate>();
  for (const c of list) {
    const key = candidateKey(c.wineName) || `__${(c.wineName ?? '').toLowerCase()}`;
    const existing = byKey.get(key);
    if (!existing) { byKey.set(key, c); continue; }
    // Same wine — keep the cleaner (shorter) display name, fill any missing
    // region / style from the other so nothing useful is lost.
    const keepC = (c.wineName?.length ?? 0) < (existing.wineName?.length ?? 0);
    const base = keepC ? c : existing;
    const other = keepC ? existing : c;
    byKey.set(key, { wineName: base.wineName, region: base.region ?? other.region, style: base.style ?? other.style });
  }
  return Array.from(byKey.values());
}

// Ask Claude for the real, distinct wines a producer makes that could match a
// weakly-identified scan — used to let the user confirm the exact bottling.
export async function fetchWineCandidates(input: { producer?: string | null; region?: string | null; wineName?: string | null; vintage?: string | null }): Promise<WineCandidate[]> {
  const data = await invokeFunction('wine-candidates', {
    producer: input.producer ?? '',
    region: input.region ?? '',
    wineName: input.wineName ?? '',
    vintage: input.vintage ?? '',
  }) as { candidates?: WineCandidate[] };
  return dedupeCandidates(data.candidates ?? []);
}

// One wine in a producer's range, ordered by prestige. `band` is a RELATIVE
// price/prestige tier (1 = entry … 5 = flagship) within this producer's own
// lineup — not an absolute price. `isThis` marks the scanned wine.
export interface ProducerRangeWine {
  wineName: string;
  band: number;
  tier: string | null;
  isThis: boolean;
  // A single consolidated entry-level line (e.g. "6 Individual Varietal
  // Bottlings: …") rather than one wine — rendered non-tappable, wrapping fully.
  grouped?: boolean;
}
export interface ProducerRange {
  wines: ProducerRangeWine[];
  // One-line placement of the scanned wine within the range.
  summary: string | null;
}

// Ask Claude for the producer's core lineup (entry → flagship) so the intel
// card can show WHERE the scanned wine sits — the "range" context most wine
// apps don't offer. Best-effort: returns an empty range when the producer
// can't be confidently placed, so the caller simply omits the section.
export function fetchProducerRange(input: { producer?: string | null; region?: string | null; wineName?: string | null; vintage?: string | null }): Promise<ProducerRange> {
  // One request per wine at a time (see shareInFlight).
  const key = ['producer-range', input.producer, input.region, input.wineName, input.vintage].map((v) => (v ?? '').trim().toLowerCase()).join('|');
  return shareInFlight(key, () => fetchProducerRangeOnce(input));
}

async function fetchProducerRangeOnce(input: { producer?: string | null; region?: string | null; wineName?: string | null; vintage?: string | null }): Promise<ProducerRange> {
  const data = await invokeFunction('producer-range', {
    producer: input.producer ?? '',
    region: input.region ?? '',
    wineName: input.wineName ?? '',
    vintage: input.vintage ?? '',
  }) as { wines?: ProducerRangeWine[]; summary?: string | null };
  const wines = (Array.isArray(data.wines) ? data.wines : [])
    .map((w) => ({
      wineName: typeof w?.wineName === 'string' ? w.wineName : '',
      band: Math.max(1, Math.min(5, Math.round(Number(w?.band)) || 3)),
      tier: typeof w?.tier === 'string' && w.tier.trim() ? w.tier.trim() : null,
      isThis: w?.isThis === true,
      grouped: w?.grouped === true,
    }))
    .filter((w) => w.wineName);
  return { wines, summary: typeof data.summary === 'string' && data.summary.trim() ? data.summary.trim() : null };
}

export interface LabelImageCandidate {
  url: string;
  thumbnail: string;
  source: string;
  width: number | null;
  height: number | null;
}

// Find candidate bottle-label images on the open web for a wine with no photo.
// Producer + name only (vintage deliberately ignored — a close vintage is fine).
export async function searchLabelImages(input: { producer?: string | null; wineName?: string | null }): Promise<LabelImageCandidate[]> {
  const data = await invokeFunction('label-image-search', {
    producer: input.producer ?? '',
    wineName: input.wineName ?? '',
  }) as { images?: LabelImageCandidate[]; error?: string };
  // The function returns 200 with an `error` when the image service itself
  // fails — surface that as a failure, not as "no photos found".
  if (data.error) throw new Error(data.error);
  return data.images ?? [];
}

// Auto-fetch a web label for a wine that has no photo of its own — the best
// match, no picker — and download it to a local file, returning its uri (or
// null on any failure). Best-effort: used to give imageless wines a thumbnail on
// the Wine Intel card, mirroring the Confirm-Wine-Details auto-fetch.
//
// Each image search costs a paid Serper credit, so:
// - ONE search per wine (producer + name). No producer-only retry.
// - The image URL it finds is remembered on the device, per wine, so the same
//   wine never searches again: later calls reuse the saved file, or re-download
//   the remembered URL if the OS cleared the cache.
// - A search that finds nothing usable is remembered for 7 days.
// - A search that FAILS (no credits, offline) is not remembered, so it retries.
// Every candidate is tried in turn (full image, then its thumbnail) and must
// decode as an image, since one hot-link-blocked URL shouldn't mean no photo.
const AUTO_LABEL_PREFIX = 'autolabel:v1:';
const AUTO_LABEL_MISS_MS = 7 * 24 * 60 * 60 * 1000;
type AutoLabelMemo = { url: string } | { miss: number };
const autoLabelInFlight = new Map<string, Promise<string | null>>();

export function fetchAutoLabelUri(producer?: string | null, wineName?: string | null): Promise<string | null> {
  const p = (producer ?? '').trim();
  const w = (wineName ?? '').trim();
  if (!p && !w) return Promise.resolve(null);
  const key = `${p.toLowerCase()}|${w.toLowerCase()}`;
  // Two screens asking for the same wine at once share one search.
  const running = autoLabelInFlight.get(key);
  if (running) return running;
  const job = autoLabelLookup(key, p, w).finally(() => autoLabelInFlight.delete(key));
  autoLabelInFlight.set(key, job);
  return job;
}

async function autoLabelLookup(key: string, p: string, w: string): Promise<string | null> {
  const storeKey = AUTO_LABEL_PREFIX + key;
  // A short hash of the full key keeps names unique when two wines tidy down to
  // the same letters (non-Latin or very long names).
  let h = 5381;
  for (let i = 0; i < key.length; i++) h = ((h * 33) ^ key.charCodeAt(i)) >>> 0;
  const base = `autolabel-${p}-${w}`.replace(/[^a-z0-9]+/gi, '-').slice(0, 60);
  const savedName = `${base}-${h.toString(36)}-saved.img`;

  let memo: AutoLabelMemo | null = null;
  try {
    const raw = await AsyncStorage.getItem(storeKey);
    memo = raw ? JSON.parse(raw) as AutoLabelMemo : null;
  } catch { /* no memo */ }

  if (memo && 'url' in memo) {
    try {
      const saved = new File(Paths.cache, savedName);
      if (saved.exists && (saved.size ?? 0) >= 1500) return saved.uri;
    } catch { /* fall through to re-download */ }
    const uri = await downloadImage(memo.url, savedName);
    if (uri) return uri;
    // The remembered image has gone from the web: search once more below.
  } else if (memo && 'miss' in memo && Date.now() - memo.miss < AUTO_LABEL_MISS_MS) {
    return null;
  }

  // Producer + name. Never the name alone when there's a producer: "Brunello di
  // Montalcino" or "Riesling" by itself finds OTHER producers' labels.
  let cands: LabelImageCandidate[];
  try { cands = await searchLabelImages({ producer: p, wineName: w }); } catch { return null; }

  const tried = new Set<string>();
  for (const c of cands.slice(0, 4)) {
    for (const url of [c.url, c.thumbnail]) {
      if (!url || !url.startsWith('http') || tried.has(url)) continue;
      tried.add(url);
      const uri = await downloadImage(url, savedName);
      if (uri) {
        try { await AsyncStorage.setItem(storeKey, JSON.stringify({ url } satisfies AutoLabelMemo)); } catch { /* ignore */ }
        return uri;
      }
    }
  }
  try { await AsyncStorage.setItem(storeKey, JSON.stringify({ miss: Date.now() } satisfies AutoLabelMemo)); } catch { /* ignore */ }
  return null;
}

// Download one image to the cache; null unless it arrived and decodes. Each
// attempt downloads to its OWN temporary file and only a validated image is
// moved to `name` — a slow attempt that outlives its 6s timeout can then never
// overwrite the good image a later attempt saved.
async function downloadImage(url: string, name: string): Promise<string | null> {
  const temp = new File(Paths.cache, `${name}.${Date.now()}-${Math.random().toString(36).slice(2, 8)}.part`);
  try {
    const file = await Promise.race([
      File.downloadFileAsync(url, temp),
      new Promise<never>((_, rej) => setTimeout(() => rej(new Error('timeout')), 6_000)),
    ]);
    if ((file.size ?? 0) < 1500) { try { file.delete(); } catch { /* ignore */ } return null; } // an error page / pixel, not a label
    const ok = await new Promise<boolean>((resolve) => {
      RNImage.getSize(file.uri, (wd, ht) => resolve(wd >= 60 && ht >= 60), () => resolve(false));
    });
    if (!ok) { try { file.delete(); } catch { /* ignore */ } return null; }
    const dest = new File(Paths.cache, name);
    try { if (dest.exists) dest.delete(); } catch { /* ignore */ }
    file.move(dest);
    return dest.uri;
  } catch { return null; }
}

// Returned by the on-demand note fetchers when the server's recognition gate
// says the model doesn't genuinely know this wine — callers show an honest
// "doesn't know this wine" line and never persist it as content.
const WINE_UNKNOWN = { unknown: true } as const;

// On-demand "Vinster's Review" (the sommelier tasting note). The recommend call
// no longer generates this up front — the results card fetches it here when the
// diner expands the chevron, keeping the main 3-wine generation light and fast.
// Returns null on any failure so the caller can show a graceful retry.
export async function fetchVinsterReview(input: {
  producer?: string | null;
  wineName?: string | null;
  region?: string | null;
  appellation?: string | null;
  grape?: string | null;
  vintage?: number | string | null;
}): Promise<string | null | typeof WINE_UNKNOWN> {
  if (!input.producer?.trim() && !input.wineName?.trim()) return null;
  try {
    const data = await invokeResilient('vinster-review', {
      producer: input.producer ?? null,
      wineName: input.wineName ?? null,
      region: input.region ?? null,
      appellation: input.appellation ?? null,
      grape: input.grape ?? null,
      vintage: input.vintage ?? null,
    }, { timeoutMs: 30000, retries: 1 }) as { review?: string | null; identified?: boolean };
    if (data?.identified === false) return WINE_UNKNOWN;
    return data?.review?.trim() || null;
  } catch { return null; }
}

interface RangeWineNote {
  grape: string | null;
  region: string | null;
  style: string | null;
  note: string;
}

type RangeWineNoteResult = RangeWineNote | typeof WINE_UNKNOWN;

// On-demand "inside line" for one wine tapped in a producer's range — technical
// details (grape/region/style) plus a short in-the-know note. Returns
// WINE_UNKNOWN when the server says the wine isn't recognised (note:null),
// and null on any failure so the caller can show a graceful retry.
export async function fetchRangeWineNote(input: { producer?: string | null; wineName?: string | null; region?: string | null; tier?: string | null }): Promise<RangeWineNoteResult | null> {
  if (!input.producer?.trim() && !input.wineName?.trim()) return null;
  try {
    const data = await invokeResilient('range-wine-note', {
      producer: input.producer ?? null,
      wineName: input.wineName ?? null,
      region: input.region ?? null,
      tier: input.tier ?? null,
    }, { timeoutMs: 30000, retries: 1 }) as Partial<Omit<RangeWineNote, 'note'>> & { note?: string | null; error?: string };
    if (data?.error) return null;
    // Server's recognition gate: a successful response with note:null means the
    // model doesn't genuinely know this wine.
    if (data && 'note' in data && data.note === null) return WINE_UNKNOWN;
    if (!data?.note?.trim()) return null;
    return { grape: data.grape ?? null, region: data.region ?? null, style: data.style ?? null, note: data.note.trim() };
  } catch { return null; }
}

// Reuses the same Serper image-search edge function, but passes a full free-text
// `query` (which the function searches as-is — no "wine bottle" suffix) so we get
// photos of the restaurant itself rather than bottles.
export async function searchRestaurantImages(input: { restaurant?: string | null; city?: string | null }): Promise<LabelImageCandidate[]> {
  const q = [input.restaurant, input.city, 'restaurant'].map((s) => (s ?? '').trim()).filter(Boolean).join(' ');
  const data = await invokeFunction('label-image-search', { query: q }) as { images?: LabelImageCandidate[]; error?: string };
  if (data.error) throw new Error(data.error);
  return data.images ?? [];
}

// Photos for a cookbook folder ("Fish Recipes" → food photography), via the same
// image-search function with a free-text query.
export async function searchFolderImages(folderName: string): Promise<LabelImageCandidate[]> {
  const q = `${folderName.trim()} food dish photography`;
  const data = await invokeFunction('label-image-search', { query: q }) as { images?: LabelImageCandidate[]; error?: string };
  if (data.error) throw new Error(data.error);
  return data.images ?? [];
}

// Live web lookup for a name Vinster didn't recognise (misheard / misread):
// returns the real wine it most plausibly is, backed by a cited web page, or
// null. Server-side it also adds the wine to the catalogue for next time.
// The prices and critic scores the found pages show (each from a page the search
// returned) — what Wine Intel grounds a wine nobody else lists in.
export interface WebResearch {
  sourceUrl: string;
  prices: { amount: number; currency: string; vintage: string | null; url: string }[];
  scores: { critic: string; score: number; vintage: string | null; url: string }[];
}
export interface ResolvedWine { producer: string; wineName: string | null; region: string | null; grape: string | null; style: string | null; research: WebResearch }
export async function resolveWine(input: { producer?: string | null; wineName?: string | null; region?: string | null; vintage?: string | null }): Promise<ResolvedWine | null> {
  try {
    const data = await invokeFunction('resolve-wine', {
      producer: input.producer ?? '',
      wineName: input.wineName ?? '',
      region: input.region ?? '',
      vintage: input.vintage ?? '',
    }) as {
      found?: boolean; producer?: string; wineName?: string | null; region?: string | null; grape?: string | null; style?: string | null;
      sourceUrl?: string; prices?: WebResearch['prices']; scores?: WebResearch['scores'];
    };
    if (!data?.found || !data.producer || !data.sourceUrl) return null;
    return {
      producer: data.producer, wineName: data.wineName ?? null, region: data.region ?? null, grape: data.grape ?? null, style: data.style ?? null,
      research: { sourceUrl: data.sourceUrl, prices: data.prices ?? [], scores: data.scores ?? [] },
    };
  } catch {
    return null;
  }
}

export async function getWineIntelligence(
  wine: WineDetailsComplete,
  currency: string = 'GBP',
  // Optional Wine-Searcher aggregated score. When supplied it anchors the
  // Vinster criticScore (the "north star" model) instead of a from-scratch estimate.
  wsScore?: number | null,
  // 'all-vintage' when wsScore is the wine's average across vintages.
  wsScoreScope?: 'vintage' | 'all-vintage',
  // Vinster's web research for a wine nobody else lists (see resolveWine).
  webResearch?: WebResearch | null,
): Promise<WineIntelligence> {
  const data = await invokeFunction('wine-intelligence', {
    producer: wine.producer,
    region: wine.region,
    wineName: wine.wineName,
    vintage: wine.vintage,
    style: wine.style ?? null,
    grape: wine.grape ?? null,
    currency,
    wsScore: wsScore ?? null,
    wsScoreScope: wsScoreScope ?? null,
    webResearch: webResearch ?? null,
  }) as WineIntelligence;
  return data;
}

// Just the stats-bar figures (score, value, drinking window) for the same
// request — a short answer that lands before the full card, so the stats bar
// fills in early. Same identity gate: an unrecognised wine gets no figures.
export interface QuickStats {
  identified: boolean;
  isSpirit?: boolean;
  criticScore?: number | null;
  estimatedValue?: number | null;
  estimatedValueLow?: number | null;
  estimatedValueHigh?: number | null;
  valueConfidence?: 'high' | 'medium' | 'low' | null;
  drinkingWindowFrom?: number | null;
  drinkingWindowTo?: number | null;
  drinkingWindowStatus?: string | null;
}
export async function getQuickStats(
  wine: WineDetailsComplete,
  currency: string,
  wsScore?: number | null,
  wsScoreScope?: 'vintage' | 'all-vintage',
): Promise<QuickStats> {
  // One short attempt: the full card is already on its way, so a slow or failed
  // quick answer just means the stats wait for it as before.
  return await invokeResilient('wine-intelligence', {
    producer: wine.producer,
    region: wine.region,
    wineName: wine.wineName,
    vintage: wine.vintage,
    style: wine.style ?? null,
    grape: wine.grape ?? null,
    currency,
    wsScore: wsScore ?? null,
    wsScoreScope: wsScoreScope ?? null,
    webResearch: null,
    quick: true,
  }, { retries: 0 }) as QuickStats;
}

interface WineKnowledge {
  producerProfile: string;
  regionProfile: string;
  vintageProfile: string;
  grapeProfile: string;
  producerStats?: { founded: string | null; annualBottles: string | null; hectares: string | null } | null;
  regionStats?: { climate: string | null; soil: string | null; altitude: string | null } | null;
  vintageStats?: { comparableVintages: string | null; describedAs: string | null } | null;
  grapeStats?: { characteristics: string | null; grownIn: string | null } | null;
}

// "Dive Deeper" — four editorial profiles for a wine (producer, region,
// vintage, grape). Generated once and cached on the cellar row by the caller.
// Returns null when the server's recognition gate says the model doesn't
// genuinely know this wine (identified !== true / no profiles) — the caller
// shows an honest line and must NOT cache that as content.
export async function getWineKnowledge(input: {
  producer: string; region: string; wineName: string | null; vintage: string | null; grape: string | null;
}): Promise<WineKnowledge | null> {
  const data = await invokeFunction('wine-knowledge', {
    producer: input.producer,
    region: input.region,
    wineName: input.wineName,
    vintage: input.vintage,
    grape: input.grape,
  }) as WineKnowledge & { identified?: boolean };
  if (data?.identified === false || !data?.producerProfile) return null;
  const { identified: _identified, ...knowledge } = data;
  return knowledge;
}

export async function generatePairings(
  wine: WineDetailsComplete,
  filters: DietaryFilters,
  options?: { excludeChefs?: string[]; additionalRequest?: string | null },
): Promise<Pairing[]> {
  // Backwards-compatible: omitted keys are treated as defaults by the
  // edge function (no excludes, no steer).
  const body = {
    wine,
    filters,
    excludeChefs: options?.excludeChefs ?? [],
    additionalRequest: options?.additionalRequest ?? null,
  };

  // Prefer the streamed path: this ~65s generation is the one most likely to
  // drop on cellular, and a heartbeat-kept SSE connection survives where a
  // single idle request doesn't. If streaming drops (after its own retries) or
  // isn't supported on the device, fall back to the buffered invoke so pairings
  // still work — less cellular-robust, but better than a hard failure. A real
  // application error (not a transport drop) propagates without falling back.
  try {
    const data = await streamPairings(body) as { pairings: Pairing[] };
    return data.pairings;
  } catch (err) {
    if (!isNetworkError(err)) throw err;
    const data = await invokeResilient('generate-pairings', { ...body, stream: false }) as { pairings: Pairing[] };
    return data.pairings;
  }
}

export interface ImportedCellarWine {
  wine_name: string;
  producer: string;
  region: string;
  vintage: string | null;
  quantity: number;
  // Bottle format in millilitres (750 = standard). The edge function maps
  // magnum / half / Jeroboam etc. when the document indicates one.
  bottle_size_ml?: number | null;
  purchase_price?: number | null;
  currency?: string | null;
  // Receipts only: bottles per case when the line was sold by the case, and
  // whether that case is an OWC (true), a carton (false) or not said (null).
  case_size?: number | null;
  owc?: boolean | null;
}

// kind 'receipt': a merchant receipt or invoice (Add Wine → Scan a
// Receipt/Invoice) — also returns the purchase date and per-line case sizes.
export async function importCellarDocument(base64Image: string, kind?: 'receipt'): Promise<{ wines: ImportedCellarWine[]; purchase_date?: string | null }> {
  // Prefer the streamed path (heartbeat-kept SSE survives a cellular blip on
  // this long read); fall back to the buffered invoke on a transport drop. A
  // real application error (not a transport drop) propagates without falling back.
  const body = kind ? { base64Image, kind } : { base64Image };
  try {
    return await streamEdgeFunction('import-cellar', body) as { wines: ImportedCellarWine[]; purchase_date?: string | null };
  } catch (err) {
    if (!isNetworkError(err)) throw err;
    return invokeFunction('import-cellar', body) as Promise<{ wines: ImportedCellarWine[]; purchase_date?: string | null }>;
  }
}

// Intelligent spreadsheet import: one already-decoded list (clean TSV) → real
// wines with the case structure preserved. See parse-cellar-import edge fn.
export interface CellarImportWine {
  producer: string | null;
  wineName: string | null;
  vintage: string | null;
  region: string | null;
  country: string | null;
  colour: string | null;
  bottleSizeMl: number;
  totalBottles: number;
  packaging: 'owc' | 'non_owc' | 'mixed' | 'loose';
  bottlesPerCase: number | null;
  cases: number | null;
  looseBottles: number | null;
  drinkingWindowFrom: string | null;
  drinkingWindowTo: string | null;
  purchasePricePerBottle: number | null;
  // Current/market value per bottle from the import doc (a separate column) —
  // applied as the wine's estimated value on save.
  marketPricePerBottle: number | null;
  currency: string | null;
  notes: string | null;
}

// What one read of a list returned. `truncated`: part of it wasn't read (the
// text was over the server's cap, or the reply ran out of room part-way).
export interface CellarListRead {
  wines: CellarImportWine[];
  truncated: boolean;
}

// Read one list: spreadsheet rows as text, or a PDF invoice / statement (read
// directly by Claude as a document rather than decoded on the phone). Prefers
// the streamed path (heartbeat-kept SSE survives a cellular blip on a long
// read); falls back to the buffered invoke on a transport drop. A real
// application error propagates without falling back, and so does a read that
// stopped without a result: running it again would stop the same way, and the
// import screen already retries a failed part once.
async function readCellarList(body: { text: string } | { pdfBase64: string }, source?: string): Promise<CellarListRead> {
  const payload = { ...body, source: source ?? '' };
  let data: { wines?: CellarImportWine[]; truncated?: boolean };
  try {
    data = await streamEdgeFunction('parse-cellar-import', payload, { retryEndedStream: false }) as typeof data;
  } catch (err) {
    if (!isNetworkError(err)) throw err;
    data = await invokeFunction('parse-cellar-import', payload) as typeof data;
  }
  return { wines: data.wines ?? [], truncated: data.truncated === true };
}

export function parseCellarImport(text: string, source?: string): Promise<CellarListRead> {
  return readCellarList({ text }, source);
}

export function parseCellarPdf(pdfBase64: string, source?: string): Promise<CellarListRead> {
  return readCellarList({ pdfBase64 }, source);
}

// "Archive a Night" — identify each bottle in a lineup photo.
export interface DetectedBottle {
  producer: string;
  wineName: string;
  vintage: string | null;
  region?: string | null;
  // Primary grape (read or inferred from the appellation) — seeds the cellar
  // wine's grape_variety so a lineup-added wine isn't left blank.
  grape?: string | null;
  // Wine colour / style (Red, White, Rosé, Sparkling…), read from the label
  // when legible. Seeds the Style field when a scanned bottle is confirmed.
  style?: string | null;
  confident: boolean;
  // How many identical bottles this entry represents after the lineup is
  // batched (same producer + name + vintage collapse into one row). Absent or
  // 1 = a single bottle. Seeds the cellar quantity when the bottle is onboarded.
  quantity?: number;
  // Bounding box of the bottle in the lineup photo, as fractions of the image
  // (0–1). Used to crop a per-bottle thumbnail when placing a lineup into a rack.
  box?: { x: number; y: number; w: number; h: number } | null;
  // Bottle format in millilitres (default 750). Editable per row in the rack
  // lineup review; seeds the cellar wine's bottle_size_ml on placement.
  bottleSizeMl?: number;
  // Client-only: a re-scanned label photo (from the lineup edit sheet) that
  // overrides the crop taken from the lineup photo when the wine is placed.
  overrideImageUri?: string | null;
}
export async function detectLineup(base64Image: string): Promise<{ bottles: DetectedBottle[] }> {
  // Prefer the streamed path (heartbeat-kept SSE survives a cellular blip on
  // this long lineup read); fall back to the buffered invoke on a transport drop.
  // A real application error (not a transport drop) propagates without falling back.
  try {
    return await streamEdgeFunction('detect-lineup', { base64Image }) as { bottles: DetectedBottle[] };
  } catch (err) {
    if (!isNetworkError(err)) throw err;
    return invokeFunction('detect-lineup', { base64Image }) as Promise<{ bottles: DetectedBottle[] }>;
  }
}

export async function generatePersonality(category: 'wine' | 'recipe' | 'restaurant' | 'alter-ego', payload: {
  preferences?: Record<string, unknown> | null;
  wines?: Array<{ producer: string | null; wine_name: string; vintage: string | null; region: string | null }>;
  restaurants?: Array<{ name: string | null; city: string | null; food: number | null; service: number | null; wineList: number | null; overall: number | null; note: string | null }>;
  recipes?: Array<{ dishName: string; chefInspiration: string | null; pairingNotes: string | null; isFavourite: boolean }>;
}): Promise<{ text?: string; ready?: boolean }> {
  return invokeFunction('personality', { category, ...payload }) as Promise<{ text?: string; ready?: boolean }>;
}

export async function findFoodWinePairing(
  dish: string,
  mode: 'cellar' | 'general',
  cellarWines?: { id: string; wine_name: string; producer: string | null; region: string | null; vintage: string | null; grape_variety: string | null; drinking_window_status: string; purchase_price: number | null; purchase_price_currency: string | null }[],
  difficulty?: string,
  userPreferences?: Record<string, unknown> | null,
  stylePreference?: string | null,
  budget?: number | null,
  // Lowest price per bottle, when the person set one (null = none).
  minBudget?: number | null,
): Promise<unknown> {
  return invokeFunction('food-wine-pairing', { dish, mode, cellarWines, difficulty, userPreferences, stylePreference, budget, minBudget: minBudget ?? null });
}
