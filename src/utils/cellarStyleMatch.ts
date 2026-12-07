import { STYLE_GENERIC } from './styleWords';
import type { CellarWine } from '../types/wine';

// Pair → Suggest a Style → "Find in My Cellar" (owner, 2026-12-07): the user's
// home wines that fit a suggested style, e.g. "Oregon Pinot Noir" or "Barolo".
// Matched on the phone — no lookup — against each wine's name, producer,
// region and grape: a wine needs at least one of the style's own words
// ("barolo", "nebbiolo") and two hits in all, counting the region's words
// ("piedmont") — so a Barolo whose grape was never recorded still counts.
const LINKING = new Set(['della', 'delle', 'del', 'di', 'de', 'du', 'des', 'da', 'la', 'le', 'les', 'il', 'and', 'et', 'the', 'of', 'blend']);
// Plain words, accents folded. (docWineMatch's wineTokens drops region names on
// purpose — here they're exactly what's wanted.)
const tokens = (text: string | null | undefined): string[] =>
  String(text ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase()
    .split(/[^a-z0-9]+/).filter((t) => t.length > 1);

export function cellarWinesForStyle(wines: CellarWine[], style: string, region?: string | null): CellarWine[] {
  const specific = (text: string | null | undefined) =>
    tokens(text).filter((t) => !STYLE_GENERIC.has(t) && !LINKING.has(t) && !/^\d+$/.test(t));
  let styleWords = specific(style);
  const regionWords = specific(region).filter((t) => !styleWords.includes(t));
  if (!styleWords.length) styleWords = regionWords.splice(0);
  if (!styleWords.length) return [];
  const need = Math.min(2, styleWords.length + regionWords.length);
  const scored: { wine: CellarWine; score: number }[] = [];
  for (const w of wines) {
    if (w.archived_at || (w.quantity ?? 0) <= 0) continue;
    const words = new Set(tokens([w.producer, w.wine_name, w.region, w.grape_variety].filter(Boolean).join(' ')));
    const styleHits = styleWords.filter((t) => words.has(t)).length;
    const regionHits = regionWords.filter((t) => words.has(t)).length;
    if (styleHits === 0 || styleHits + regionHits < need) continue;
    scored.push({ wine: w, score: styleHits * 10 + regionHits });
  }
  return scored.sort((a, b) => b.score - a.score).map((s) => s.wine);
}
