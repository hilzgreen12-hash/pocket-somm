import { invokeResilient } from './invokeResilient';
import { fetchPricingWithAlt } from '../services/pricing';
import { wineNameKey, wineQueryName, wineQueryAltName } from '../utils/wineIdentity';

// Compare Wines or Vintages (Home → Search & Discover). Fetches each wine's
// Wine-Searcher score and price, then asks the compare-wines edge function for
// Vinster's side-by-side comparison.

export interface CompareWineInput {
  producer: string;
  wineName: string | null;
  region: string | null;
  grape: string | null;
  vintage: string; // 4-digit year or 'NV' ('' when comparing producers)
}

interface CompareWineResult {
  identified: boolean;
  criticScore: number | null;
  drinkingWindowFrom: number | null;
  drinkingWindowTo: number | null;
  drinkingWindowStatus: 'too_young' | 'approaching' | 'peak' | 'declining' | null;
  estimatedValue: number | null;
  reviews: string | null;
  vintageReport: string | null;
  // Producers mode (no vintage): the house's standing, production and rarity.
  producerNote?: string | null;
  productionNote?: string | null;
  rarityNote?: string | null;
  // Producers mode (2026-12-17): no market figures — style and terroir instead.
  reputation?: string | null;
  houseStyle?: string | null;
  quality?: string | null;
  terroirNote?: string | null;
  styleImpact: string | null;
  regionNote?: string | null;
  grapeNote?: string | null;
}

interface ComparePick { wine: number; reason: string }

export interface Comparison {
  mode: 'vintages' | 'wines' | 'producers';
  currency: string;
  // Wine-Searcher market data, one per input wine (null when not found).
  // min/max: Wine-Searcher's lowest and highest listed price (exact vintage).
  // grape: Wine-Searcher's grape for the wine (fills in when the pick had none).
  market: { score: number | null; price: number | null; min: number | null; max: number | null; grape: string | null }[];
  wines: CompareWineResult[];
  drinkNow: ComparePick | null;
  layDown: ComparePick | null;
  bestValue: ComparePick | null;
  marketComparison: string | null;
  regionGrapeComparison: string | null;
  producerComparison?: string | null;
  appellationComparison?: string | null;
  insideLine: string | null;
  verdict: string | null;
}

// Same wine (producer + name) in every row → a vintage comparison.
export function compareMode(wines: CompareWineInput[]): 'vintages' | 'wines' {
  const keys = new Set(wines.map((w) => wineNameKey(w.producer, w.wineName)));
  return keys.size === 1 ? 'vintages' : 'wines';
}

export async function runComparison(wines: CompareWineInput[], currency: string, producers = false): Promise<Comparison> {
  const mode = producers ? 'producers' : compareMode(wines);
  const market = await Promise.all(wines.map(async (w) => {
    // Producers mode: no vintage, so no market comparison — no price lookups.
    if (producers) return { score: null, price: null, min: null, max: null, grape: null };
    const vintage = !producers && /^\d{4}$/.test(w.vintage) ? Number(w.vintage) : null;
    try {
      const { pricing } = await fetchPricingWithAlt(
        wineQueryName(w.producer, w.wineName),
        wineQueryAltName(w.producer, w.wineName, w.region),
        vintage,
        currency,
      );
      const ok = pricing.source === 'wine-searcher' && pricing.matched !== false;
      // Only an exact-vintage price belongs in a vintage-by-vintage table; a
      // producers comparison uses the all-vintage average.
      const exact = ok && (producers || pricing.priceScope !== 'all-vintage');
      return {
        score: ok ? pricing.criticScore ?? null : null,
        price: exact ? pricing.averageMarketPrice ?? null : null,
        min: exact ? pricing.minPrice ?? null : null,
        max: exact ? pricing.maxPrice ?? null : null,
        grape: ok ? pricing.grape ?? null : null,
      };
    } catch {
      return { score: null, price: null, min: null, max: null, grape: null };
    }
  }));
  const data = await invokeResilient('compare-wines', {
    mode,
    currency,
    wines: wines.map((w, i) => ({ ...w, wsScore: market[i].score, wsPrice: market[i].price })),
  }, { timeoutMs: 150000, retries: 0 }) as Omit<Comparison, 'currency' | 'market'> & { error?: string; message?: string };
  if (!data || !Array.isArray(data.wines)) throw new Error(data?.message ?? "Vinster couldn't compare these wines just now. Please try again.");
  return { ...data, currency, market };
}

// ---- Lineup comparison (owner, 2026-12-16) ----------------------------------
// A saved lineup's bottles (up to 8 different wines), compared briefly: a table
// of score / value / drinking window, then drink now / lay down / best value
// and a short verdict. Figures Vinster already holds for a lineup bottle's
// cellar wine are reused; only bottles it doesn't know get a Wine-Searcher look.

export interface LineupCompareInput {
  producer: string | null;
  wineName: string;
  vintage: string | null;
  region?: string | null;
  grape?: string | null;
  // What the bottle's cellar wine already holds (null when not linked / unknown).
  known?: { score: number | null; value: number | null; valueCurrency: string | null; from: number | null; to: number | null } | null;
}

export interface LineupComparison {
  currency: string;
  wines: {
    input: LineupCompareInput;
    identified: boolean;
    criticScore: number | null;
    estimatedValue: number | null;
    drinkingWindowFrom: number | null;
    drinkingWindowTo: number | null;
    note: string | null;
  }[];
  drinkNow: ComparePick | null;
  layDown: ComparePick | null;
  bestValue: ComparePick | null;
  verdict: string | null;
}

export const LINEUP_COMPARE_MAX = 8;

export async function runLineupComparison(inputs: LineupCompareInput[], currency: string): Promise<LineupComparison> {
  const wines = inputs.slice(0, LINEUP_COMPARE_MAX);
  const prepared = await Promise.all(wines.map(async (w) => {
    const k = w.known ?? null;
    const sameCurrency = !k?.valueCurrency || k.valueCurrency.toUpperCase() === currency;
    let score = k?.score ?? null;
    let value = k && sameCurrency ? k.value ?? null : null;
    // Only a bottle Vinster knows nothing about costs a Wine-Searcher look.
    if (score == null && value == null) {
      const vintage = /^\d{4}$/.test(String(w.vintage ?? '')) ? Number(w.vintage) : null;
      try {
        const { pricing } = await fetchPricingWithAlt(
          wineQueryName(w.producer ?? '', w.wineName),
          wineQueryAltName(w.producer ?? '', w.wineName, w.region ?? null),
          vintage,
          currency,
        );
        const ok = pricing.source === 'wine-searcher' && pricing.matched !== false;
        score = ok ? pricing.criticScore ?? null : null;
        value = ok && pricing.priceScope !== 'all-vintage' ? pricing.averageMarketPrice ?? null : null;
      } catch { /* the model fills what it confidently can */ }
    }
    return {
      producer: w.producer ?? '', wineName: w.wineName, vintage: w.vintage ?? 'NV', region: w.region ?? null, grape: w.grape ?? null,
      wsScore: score, wsPrice: value, windowFrom: k?.from ?? null, windowTo: k?.to ?? null,
    };
  }));
  const data = await invokeResilient('compare-wines', { mode: 'lineup', currency, wines: prepared }, { timeoutMs: 90000, retries: 0 }) as
    { wines?: any[]; drinkNow?: ComparePick | null; layDown?: ComparePick | null; bestValue?: ComparePick | null; verdict?: string | null; message?: string };
  if (!data || !Array.isArray(data.wines)) throw new Error(data?.message ?? "Vinster couldn't compare these wines just now. Please try again.");
  return {
    currency,
    wines: wines.map((input, i) => ({ input, ...(data.wines![i] ?? { identified: false, criticScore: null, estimatedValue: null, drinkingWindowFrom: null, drinkingWindowTo: null, note: null }) })),
    drinkNow: data.drinkNow ?? null,
    layDown: data.layDown ?? null,
    bestValue: data.bestValue ?? null,
    verdict: data.verdict ?? null,
  };
}
