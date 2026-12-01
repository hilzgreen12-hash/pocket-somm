import { supabase } from './supabase';

// The region Vinster's VERIFIED catalogue gives a wine — used to fill a blank
// region on a cellar wine once Wine Intel has identified it (e.g. an imported
// "Bordeaux Palmer" → Château Palmer → "Margaux, Bordeaux"). Returns null unless
// the catalogue is clear: the exact wine's row, or every row for the producer
// agreeing on one region. Never a guess.
export async function catalogueRegionFor(producer: string, wineName: string | null): Promise<string | null> {
  const p = producer.trim();
  if (!p) return null;
  try {
    const { data } = await supabase
      .from('wines_catalog')
      .select('wine_name, region')
      .ilike('producer', p.replace(/[%_\\]/g, (c) => `\\${c}`))
      .eq('verification_status', 'verified')
      .not('region', 'is', null)
      .limit(40);
    const rows = ((data ?? []) as { wine_name: string | null; region: string | null }[]).filter((r) => r.region?.trim());
    if (!rows.length) return null;
    const norm = (s: string | null | undefined) => (s ?? '').trim().toLowerCase();
    const want = norm(wineName);
    // The estate's own wine is stored with no wine name (or its own name).
    const exact = rows.find((r) => (want && want !== norm(p) ? norm(r.wine_name) === want : !r.wine_name || norm(r.wine_name) === norm(p)));
    if (exact?.region) return exact.region.trim();
    const regions = new Set(rows.map((r) => r.region!.trim()));
    return regions.size === 1 ? [...regions][0] : null;
  } catch {
    return null;
  }
}

const fold = (s: string | null | undefined) =>
  (s ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim();
// "Château Palmer" → "palmer": the part of a producer name a merchant keeps.
const PRODUCER_PREFIX = /^(chateau|ch|domaine|dom|clos|bodegas?|cantina|tenuta|weingut|maison|champagne|quinta|castello|fattoria|azienda agricola|vignobles?)\s+/;
const producerCore = (p: string) => fold(p).replace(PRODUCER_PREFIX, '');

// An imported wine saved as one merchant line with no producer ("Bordeaux
// Palmer"): read it as region + producer against Vinster's VERIFIED catalogue.
// Returns the producer, wine name and region only when exactly one verified
// producer in that region matches the rest of the line — otherwise null, and
// nothing changes. Never a guess.
export async function catalogueIdentityFor(line: string): Promise<{ producer: string; wine_name: string; region: string } | null> {
  const words = fold(line).split(' ').filter(Boolean);
  if (words.length < 2) return null;
  try {
    // Try each split: the first 1–2 words as the region, the rest as the wine.
    for (let cut = 1; cut <= Math.min(2, words.length - 1); cut++) {
      const regionPart = words.slice(0, cut).join(' ');
      const rest = words.slice(cut).join(' ');
      const lastWord = words[words.length - 1];
      const { data } = await supabase
        .from('wines_catalog')
        .select('producer, wine_name, region')
        .eq('verification_status', 'verified')
        .ilike('region', `%${regionPart}%`)
        .ilike('producer', `%${lastWord.length >= 4 ? lastWord : rest.split(' ')[0]}%`)
        .limit(60);
      const rows = ((data ?? []) as { producer: string; wine_name: string | null; region: string | null }[])
        .filter((r) => r.region?.trim() && fold(r.region).includes(regionPart));
      // The estate's own wine: the rest of the line is just the producer's name.
      const estate = rows.filter((r) => producerCore(r.producer) === rest || fold(r.producer) === rest);
      const producers = new Set(estate.map((r) => fold(r.producer)));
      if (producers.size !== 1) continue;
      const own = estate.find((r) => !r.wine_name || fold(r.wine_name) === fold(r.producer)) ?? estate[0];
      return { producer: own.producer.trim(), wine_name: own.producer.trim(), region: own.region!.trim() };
    }
    return null;
  } catch {
    return null;
  }
}
