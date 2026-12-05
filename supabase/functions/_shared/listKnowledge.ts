import type { SupabaseClient } from 'npm:@supabase/supabase-js';

// What Vinster's own tables know about each wine on a scanned list (migration
// 164): its producer is in the catalogue, and/or a stored critic score for that
// vintage. Used to keep known wines in the picking step's shortlist and to tell
// the picking step which wines Vinster can vouch for. Never calls Wine-Searcher.

export interface WineKnowledge { knownProducer: boolean; criticScore: number | null }

type ListWine = { producer?: string | null; name?: string | null; vintage?: number | string | null };

export async function fetchListKnowledge<T extends ListWine>(admin: SupabaseClient, wines: T[]): Promise<Map<T, WineKnowledge>> {
  const out = new Map<T, WineKnowledge>();
  if (!wines.length) return out;
  try {
    const call = admin.rpc('list_wine_knowledge', {
      p_wines: wines.map((w) => ({ producer: w.producer ?? null, name: w.name ?? null, vintage: w.vintage ?? null })),
    });
    const timeout = new Promise<{ data: null; error: Error }>((resolve) => setTimeout(() => resolve({ data: null, error: new Error('timeout') }), 6000));
    const { data, error } = await Promise.race([call, timeout]) as { data: { idx: number; known_producer: boolean; critic_score: number | null }[] | null; error: unknown };
    if (error || !data) return out;
    for (const r of data) {
      const w = wines[r.idx];
      if (w) out.set(w, { knownProducer: !!r.known_producer, criticScore: r.critic_score ?? null });
    }
  } catch { /* no knowledge: callers fall back to an even sample */ }
  return out;
}

export const isKnown = (k: WineKnowledge | undefined) => !!k && (k.knownProducer || k.criticScore != null);

// Up to n wines taken evenly across the list (keeping list order).
export function spread<T>(list: T[], n: number): T[] {
  if (list.length <= n) return list;
  if (n <= 0) return [];
  const out: T[] = [];
  for (let i = 0; i < n; i++) out.push(list[Math.floor((i * list.length) / n)]);
  return out;
}

// A shortlist of `size`: the diner's favourites (this search's country/region
// and grape, and profile favourites) first — known ones, then unknown ones up
// to 40% of the places, so a preferred grape from small growers survives —
// then wines with a stored critic score, known producers, and the rest. Each
// tier is sampled evenly if it overflows; the result keeps the list's order.
export function knowledgeShortlist<T>(wines: T[], knowledge: Map<T, WineKnowledge>, size: number, favourite: (w: T) => boolean = () => false): T[] {
  if (wines.length <= size) return wines;
  const order = new Map(wines.map((w, i) => [w, i]));
  const k = (w: T) => knowledge.get(w);
  const favUnknown = wines.filter((w) => favourite(w) && !isKnown(k(w)));
  const favCap = Math.ceil(size * 0.4);
  const favFirst = spread(favUnknown, favCap);
  const tiers = [
    wines.filter((w) => favourite(w) && isKnown(k(w))),
    favFirst,
    wines.filter((w) => !favourite(w) && k(w)?.criticScore != null),
    wines.filter((w) => !favourite(w) && k(w)?.criticScore == null && !!k(w)?.knownProducer),
    favUnknown.filter((w) => !favFirst.includes(w)),
    wines.filter((w) => !favourite(w) && !isKnown(k(w))),
  ];
  const picked: T[] = [];
  for (const tier of tiers) picked.push(...spread(tier, size - picked.length));
  return picked.sort((a, b) => order.get(a)! - order.get(b)!);
}

// The shortlist as the picking step sees it: each wine Vinster knows carries it.
export function withKnowledge<T extends object>(wines: T[], knowledge: Map<T, WineKnowledge>): (T | (T & { vinsterKnows: Record<string, unknown> }))[] {
  return wines.map((w) => {
    const k = knowledge.get(w);
    if (!isKnown(k)) return w;
    return { ...w, vinsterKnows: { producerInCatalogue: k!.knownProducer, ...(k!.criticScore != null ? { storedCriticScore: k!.criticScore } : {}) } };
  });
}
