// Vinster's own wine database, filled in by Wine Intel lookups.
//
// - wines_catalog: a wine Vinster identified that isn't in the catalogue yet is
//   added (source 'scan'). Marked 'verified' when Wine-Searcher also has this
//   vintage, otherwise 'plausible' — the same scale the catalogue clean-up uses.
// - wine_vintage_facts: that vintage's critic score and drinking window.
//
// Only ever called for wines that passed the identity gate. Every write is
// best-effort: a database problem must never break the card the user is waiting for.
import { createClient } from 'npm:@supabase/supabase-js';

const admin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);

// Same normalisation as the catalogue's own key (public._catalog_merge_key,
// mig 102, which a trigger applies to every row): accents and punctuation
// dropped, lowercase, single spaces.
function norm(s: string): string {
  return (s ?? '')
    .normalize('NFD').replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9\s]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

// The catalogue's search_key for a wine: "producer wine name", normalised.
export function catalogKey(producer: string, wineName: string | null): string {
  return norm(`${producer} ${wineName ?? ''}`);
}

// Common abbreviations, expanded so "GG" meets "Grosses Gewächs".
const EXPAND: Record<string, string[]> = {
  gg: ['grosses', 'gewachs'], '1er': ['premier'], ler: ['premier'], st: ['saint'], ste: ['sainte'],
};
// Words that make a DIFFERENT bottling — never ignored when matching names.
const DISTINGUISHING = new Set([
  'kabinett', 'spatlese', 'auslese', 'beerenauslese', 'trockenbeerenauslese', 'eiswein', 'trocken',
  'feinherb', 'halbtrocken', 'reserve', 'reserva', 'riserva', 'gran', 'grand', 'grande', 'cru',
  'premier', 'blanc', 'rouge', 'rosso', 'bianco', 'rose', 'brut', 'demi', 'sec', 'doux', 'extra',
  'vieilles', 'vignes', 'old', 'vines', 'grosses', 'gewachs', 'late', 'harvest', 'selection',
  'superiore', 'classico', 'single', 'vineyard', 'estate', 'second', 'deuxieme',
]);

function tokens(s: string | null): Set<string> {
  const out = new Set<string>();
  for (const t of norm((s ?? '').replace(/ß/g, 'ss')).split(' ')) {
    if (!t) continue;
    for (const x of EXPAND[t] ?? [t]) out.add(x);
  }
  return out;
}

// The same wine under a slightly different name: one name's words all appear
// in the other, and the only extra word is a place name rather than one that
// marks a different bottling (so "Hermannshöhle Riesling GG" matches
// "Niederhäuser Hermannshöhle Riesling Großes Gewächs", but never "… Spätlese").
function sameWineName(a: string | null, b: string | null): boolean {
  const A = tokens(a);
  const B = tokens(b);
  if (!A.size || !B.size) return A.size === B.size;
  const [small, big] = A.size <= B.size ? [A, B] : [B, A];
  for (const t of small) if (!big.has(t)) return false;
  const extra = [...big].filter((t) => !small.has(t));
  return extra.length <= 1 && extra.every((t) => !DISTINGUISHING.has(t));
}

// The catalogue's own key for this wine: an exact match, else the same wine
// listed under a slightly different name by the same producer, else this
// wine's new key. Keeps one catalogue row (and one vintage record) per wine.
export async function resolveCatalogKey(producer: string, wineName: string | null): Promise<{ key: string; exists: boolean }> {
  const key = catalogKey(producer, wineName);
  const producerKey = norm(producer);
  if (!producerKey) return { key, exists: false };
  try {
    // Every catalogue key for this producer starts with the producer's name.
    const { data } = await admin
      .from('wines_catalog')
      .select('search_key, producer, wine_name')
      .like('search_key', `${producerKey}%`)
      .neq('verification_status', 'implausible')
      .limit(500);
    const rows = ((data ?? []) as { search_key: string; producer: string; wine_name: string | null }[])
      .filter((r) => norm(r.producer) === producerKey);
    if (rows.some((r) => r.search_key === key)) return { key, exists: true };
    if (!wineName) return { key, exists: false };
    const match = rows
      .filter((r) => r.wine_name && sameWineName(wineName, r.wine_name))
      .sort((x, y) => x.search_key.length - y.search_key.length)[0];
    return match ? { key: match.search_key, exists: true } : { key, exists: false };
  } catch {
    return { key, exists: false };
  }
}

// This producer's wines that Vinster's catalogue has VERIFIED (Wine-Searcher or
// a manual check — never an AI-added "plausible" row), for the identity check:
// a wine on this list is known to exist, so a label-worded variant of its name
// ("La Cabaña Single Vineyard") can be recognised as it.
export async function verifiedProducerWines(producer: string): Promise<string[]> {
  const producerKey = norm(producer);
  if (!producerKey) return [];
  try {
    const { data } = await admin
      .from('wines_catalog')
      .select('producer, wine_name')
      .like('search_key', `${producerKey}%`)
      .eq('verification_status', 'verified')
      .limit(60);
    const names = ((data ?? []) as { producer: string; wine_name: string | null }[])
      .filter((r) => norm(r.producer) === producerKey && r.wine_name?.trim())
      .map((r) => r.wine_name!.trim());
    return Array.from(new Set(names)).slice(0, 40);
  } catch {
    return [];
  }
}

// Verified catalogue wines SOLD UNDER this name by another producer: a label
// that shows only a brand ("La Grange St. Martin") when the catalogue files the
// wine under the house behind it ("Famille Perrin" — "La Grange St Martin La
// Pointe du Vent"). Without these, the identity check never saw the wine and
// every scan of it went the slow way (web lookup, then a second Wine Intel).
// Returned as "producer — wine name"; empty for short or generic names.
export async function verifiedBrandWines(brand: string): Promise<string[]> {
  const brandKey = norm(brand);
  // Short or one-word names ("Domaine", "Reserve") would match far too much.
  if (brandKey.length < 8 || !brandKey.includes(' ')) return [];
  try {
    const { data } = await admin
      .from('wines_catalog')
      .select('producer, wine_name')
      .like('search_key', `%${brandKey}%`)
      .eq('verification_status', 'verified')
      .limit(40);
    const out = ((data ?? []) as { producer: string; wine_name: string | null }[])
      // Another producer's wine whose name (or producer label) carries the brand
      // as whole words — not this producer's own rows, which are listed already.
      .filter((r) => norm(r.producer) !== brandKey
        && (` ${norm(r.wine_name ?? '')} `.includes(` ${brandKey} `) || ` ${norm(r.producer)} `.includes(` ${brandKey} `)))
      .map((r) => `${r.producer.trim()} — ${(r.wine_name ?? '').trim()}`.replace(/ — $/, ''));
    return Array.from(new Set(out)).slice(0, 20);
  } catch {
    return [];
  }
}

// True when the wine exists in Vinster's catalogue (resolve-wine's web lookup
// adds it there; a seed / liquor-board row also counts). This confirms IDENTITY
// only — a forged request can't add a catalogue row. It says nothing about the
// prices/scores in a client-sent webResearch: resolve-wine keeps no server copy
// of them, so they go through webResearchGuidance below, which sanitises them
// (owner bug sweep 2026-12-11).
export async function webLookupConfirmed(producer: string, wineName: string | null): Promise<boolean> {
  const producerKey = norm(producer);
  if (!producerKey) return false;
  const key = catalogKey(producer, wineName);
  try {
    const { data } = await admin
      .from('wines_catalog')
      .select('producer, wine_name')
      .like('search_key', `${producerKey}%`)
      // Any real catalogue wine counts (a web lookup's own row, or one already
      // there from a seed / liquor-board list) — a forged request can't add one.
      .not('verification_status', 'in', '(implausible,needs_review)')
      .limit(200);
    return ((data ?? []) as { producer: string; wine_name: string | null }[])
      .some((r) => catalogKey(r.producer, r.wine_name) === key);
  } catch {
    return false;
  }
}

// Rough USD value of one unit of each currency, ONLY to bound client-sent
// prices (not for display). A currency not listed is dropped.
const PRICE_BOUND_USD: Record<string, number> = {
  USD: 1, EUR: 1.1, GBP: 1.27, CHF: 1.1, CAD: 0.73, AUD: 0.65, NZD: 0.6, ZAR: 0.055,
  SEK: 0.095, NOK: 0.093, DKK: 0.15, HKD: 0.13, SGD: 0.74, JPY: 0.0067,
};
const MIN_PRICE_USD = 3;
const MAX_PRICE_USD = 1000;

// The webResearch that resolve-wine returned reaches Wine Intel via the CLIENT,
// and resolve-wine stores no server copy, so its figures can't be checked: a
// crafted request could plant a price or score that Wine Intel then caches for
// every user (wine_vintage_facts / wine_intel_cache). So: identity (sourceUrl)
// is kept — webLookupConfirmed has checked the catalogue — prices are kept only
// within a plausible per-bottle range (a wine with no Wine-Searcher listing is
// rarely over ~$1,000), and critic scores are dropped entirely, since a score
// is exactly what a forger would inflate and it's presented as a critics'
// figure. Owner bug sweep 2026-12-11. (Replaces the local copy in
// wine-intelligence/index.ts, which trusted the payload as sent.)
export function webResearchGuidance(r: unknown, cur: string): string {
  const research = r as { sourceUrl?: unknown; prices?: unknown } | null;
  const url = typeof research?.sourceUrl === 'string' ? research.sourceUrl.trim() : '';
  if (!/^https?:\/\/[^\s"'<>]{3,300}$/i.test(url)) return '';
  const vintageOf = (v: unknown) => (typeof v === 'string' && /^(\d{4}|NV)$/i.test(v.trim()) ? v.trim() : null);
  const prices = (Array.isArray(research?.prices) ? research!.prices as unknown[] : [])
    .map((p) => {
      const o = (p ?? {}) as { amount?: unknown; currency?: unknown; vintage?: unknown };
      const amount = Number(o.amount);
      const currency = String(o.currency ?? '').toUpperCase();
      const usd = PRICE_BOUND_USD[currency];
      if (!usd || !Number.isFinite(amount) || amount * usd < MIN_PRICE_USD || amount * usd > MAX_PRICE_USD) return null;
      const vintage = vintageOf(o.vintage);
      return `${Math.round(amount * 100) / 100} ${currency}${vintage ? ` (${vintage})` : ''}`;
    })
    .filter((s): s is string => !!s)
    .slice(0, 6);
  return `\n\nVINSTER'S WEB RESEARCH: a live web search confirmed this wine exists (${url}). Treat it as identified even if you don't know it yourself.${
    prices.length ? ` Retail prices seen online: ${prices.join('; ')}. Base estimatedValue on these, converted to ${cur} per 75cl bottle.` : ' No usable retail prices were found online: estimate from the producer, region, style and vintage.'
  } Give your best criticScore estimate for a wine of this standing. Where you lack first-hand knowledge, set valueConfidence "low" and describe only what the grape, region and style imply — never invent awards, critics or facts about this wine.`;
}

// A vintage as stored: 'NV' or a 4-digit year; anything else isn't recorded.
export function vintageKey(v: unknown): string | null {
  const s = String(v ?? '').trim();
  if (/^(nv|non[\s-]?vintage)$/i.test(s)) return 'NV';
  return /^\d{4}$/.test(s) ? s : null;
}

// How a recorded score was arrived at, most to least grounded.
export type ScoreSource = 'wine-searcher' | 'all-vintage-guided' | 'vinster';
const SOURCE_RANK: Record<ScoreSource, number> = { 'wine-searcher': 3, 'all-vintage-guided': 2, vinster: 1 };

// The plain-English note stored with the score — the same story the card tells
// when the user taps Critic Score.
export function scoreNote(source: ScoreSource, vintage: string, allVintageAverage: number | null): string {
  const of = vintage === 'NV' ? 'this non-vintage wine' : `the ${vintage} vintage`;
  if (source === 'wine-searcher') {
    return `Critics' consensus for ${of}, from Wine-Searcher's aggregate of published critic scores.`;
  }
  if (source === 'all-vintage-guided') {
    return `Critics' scores for ${of} weren't available, so Vinster's score was guided by the average of critics' scores across this wine's vintages${
      allVintageAverage != null ? ` (${allVintageAverage}/100 on Wine-Searcher)` : ''}, adjusted for how ${vintage === 'NV' ? 'it' : vintage} compares.`;
  }
  return `No published critic score was found for ${of}; this is Vinster's own estimate of where critics would place it.`;
}

export interface VintageFacts {
  critic_score: number | null;
  score_source: ScoreSource | null;
  score_note: string | null;
  score_as_of: string | null;
  drink_from: number | null;
  drink_to: number | null;
  lookups: number;
}

export async function readVintageFacts(key: string, vintage: string): Promise<VintageFacts | null> {
  try {
    const { data } = await admin
      .from('wine_vintage_facts')
      .select('critic_score, score_source, score_note, score_as_of, drink_from, drink_to, lookups')
      .eq('search_key', key).eq('vintage', vintage)
      .maybeSingle();
    return (data as VintageFacts | null) ?? null;
  } catch {
    return null;
  }
}

const int = (n: unknown) => (typeof n === 'number' && Number.isFinite(n) ? Math.round(n) : null);

export async function recordIdentifiedWine(w: {
  producer: string;
  wineName: string | null;
  region: string | null;
  grape: string | null;
  style: string | null;
  vintage: string | null;
  criticScore: number | null;
  scoreSource: ScoreSource;
  allVintageAverage: number | null;  // the Wine-Searcher average, when it guided the score
  drinkFrom: number | null;
  drinkTo: number | null;
}): Promise<void> {
  if (!catalogKey(w.producer, w.wineName)) return;
  const { key, exists } = await resolveCatalogKey(w.producer, w.wineName);
  const previous = w.vintage ? await readVintageFacts(key, w.vintage) : null;
  const now = new Date().toISOString();
  const fromWs = w.scoreSource === 'wine-searcher';

  // 1. The wine itself — added only if the catalogue doesn't already have it
  //    (under this name or a near-identical one); existing rows are left alone.
  if (!exists) try {
    await admin.from('wines_catalog').upsert({
      producer: w.producer,
      wine_name: w.wineName,
      region: w.region,
      grape: w.grape,
      style: w.style,
      search_key: key,
      display: [w.producer, w.wineName].filter(Boolean).join(' '),
      source: 'scan',
      verification_status: fromWs ? 'verified' : 'plausible',
      verified_source: fromWs ? 'wine-searcher' : 'llm-plausible',
      verified_at: now,
      verification_notes: 'added from a Wine Intel lookup',
    }, { onConflict: 'search_key', ignoreDuplicates: true });
  } catch (e) {
    console.error('vintageFacts: catalogue insert failed', e instanceof Error ? e.message : e);
  }

  // 2. This vintage's score and window, and how the score was arrived at.
  //    - A score from a better-grounded source is never replaced by a weaker one
  //      (critics' vintage score > guided by the all-vintage average > estimate).
  //    - When a lookup comes back with the score already on record (often
  //      because the record guided it), the original source, note and date
  //      stand — the lookup count shows how often it's been confirmed.
  if (!w.vintage) return;
  const fresh = int(w.criticScore);
  const freshValid = fresh != null && fresh >= 50 && fresh <= 100;
  const prevScore = previous?.critic_score ?? null;
  const prevSource = previous?.score_source ?? null;
  const keepPrevious = prevScore != null && prevSource != null && (
    !freshValid || fresh === prevScore || SOURCE_RANK[prevSource] > SOURCE_RANK[w.scoreSource]
  );
  const scoreFields = keepPrevious
    ? { critic_score: prevScore, score_source: prevSource, score_note: previous!.score_note, score_as_of: previous!.score_as_of }
    : freshValid
      ? { critic_score: fresh, score_source: w.scoreSource, score_note: scoreNote(w.scoreSource, w.vintage, int(w.allVintageAverage)), score_as_of: now.slice(0, 10) }
      : { critic_score: null, score_source: null, score_note: null, score_as_of: null };
  const from = int(w.drinkFrom);
  const to = int(w.drinkTo);
  try {
    const { error } = await admin.from('wine_vintage_facts').upsert({
      search_key: key,
      vintage: w.vintage,
      producer: w.producer,
      wine_name: w.wineName,
      ...scoreFields,
      drink_from: from != null && from >= 1800 ? from : null,
      drink_to: to != null && to >= 1800 ? to : null,
      lookups: (previous?.lookups ?? 0) + 1,
      updated_at: now,
    }, { onConflict: 'search_key,vintage' });
    if (error) console.error('vintageFacts: vintage upsert failed', error.message);
  } catch (e) {
    console.error('vintageFacts: vintage upsert failed', e instanceof Error ? e.message : e);
  }
}

// Vinster's OWN evidence that a wine is real (owner, 2026-12-17: when
// Wine-Searcher is down, Wine Intel must fall back on Vinster's database rather
// than give up). Only trustworthy evidence counts — never an AI-added
// "plausible" catalogue row on its own, so an earlier mistaken identification
// can't confirm itself:
//   • a catalogue entry that is verified, hand-curated (seed) or confirmed by a
//     web page Vinster's research cited;
//   • a vintage record whose score came from Wine-Searcher;
//   • an earlier Wine Intel card that Wine-Searcher had verified.
// Returns grounding text for the prompt, or null when there's no such evidence.
export async function databaseEvidence(key: string, vintage: string | null): Promise<string | null> {
  if (!key) return null;
  const lines: string[] = [];
  try {
    const { data: row } = await admin.from('wines_catalog')
      .select('producer, wine_name, region, grape, style, verification_status, verified_source, source')
      .eq('search_key', key).neq('verification_status', 'implausible').maybeSingle();
    const r = row as { producer: string; wine_name: string | null; region: string | null; grape: string | null; style: string | null; verification_status: string; verified_source: string | null; source: string | null } | null;
    if (r && (r.verification_status === 'verified' || r.source === 'seed' || ['web-search', 'web-page'].includes(r.verified_source ?? ''))) {
      lines.push(`Vinster's catalogue lists it as a real wine: ${[r.producer, r.wine_name].filter(Boolean).join(' ')}${r.region ? `, ${r.region}` : ''}${r.grape ? ` (${r.grape})` : ''}${r.style ? `, ${r.style}` : ''}.`);
    }
    if (vintage) {
      const { data: f } = await admin.from('wine_vintage_facts')
        .select('critic_score, score_source, drink_from, drink_to').eq('search_key', key).eq('vintage', vintage).maybeSingle();
      const facts = f as { critic_score: number | null; score_source: string | null; drink_from: number | null; drink_to: number | null } | null;
      if (facts?.score_source === 'wine-searcher') {
        lines.push(`Wine-Searcher previously recorded this vintage${facts.critic_score != null ? ` at ${facts.critic_score}/100` : ''}${facts.drink_from != null ? `, drinking window ${facts.drink_from}–${facts.drink_to ?? '?'}` : ''}.`);
      }
    }
    const { data: cards } = await admin.from('wine_intel_cache')
      .select('cache_key').like('cache_key', `${key}|%`).eq('result->>verified', 'true').limit(1);
    if ((cards ?? []).length) lines.push('Wine-Searcher has listed this wine before (an earlier Vinster card was verified against it).');
  } catch { /* no evidence */ }
  return lines.length ? lines.join(' ') : null;
}
