import { STYLE_GENERIC } from './styleWords';
import { GRAPE_VARIETIES } from '../constants/grapeVarieties';
import type { CellarWine } from '../types/wine';

// Pair → Suggest a Style → "Find in My Cellar" (owner, 2026-12-07): the user's
// home wines that fit a suggested style, e.g. "Oregon Pinot Noir" or "Chablis".
// Matched on the phone — no lookup — against each wine's name, producer,
// region and grape.
//
// The style splits into PLACE words ("oregon", "chablis", "barolo") and GRAPE
// words ("pinot", "noir"). A wine must carry every place word and every grape
// word of the style, so "Oregon Pinot Noir" never lists a Burgundy or a
// Champagne, and "Chablis" finds a Chablis whose region was never filled in
// (bulk imports often leave it blank). The suggestion's region ("Burgundy,
// France") only ranks the matches — except for a grape-only style ("Pinot
// Noir"), where wines from that region are preferred when there are any.
// Local spellings count as the same place (Piemonte = Piedmont).
const LINKING = new Set(['della', 'delle', 'del', 'di', 'de', 'du', 'des', 'da', 'la', 'le', 'les', 'il', 'and', 'et', 'the', 'of', 'blend', 'y', 'e']);

// Local or alternative spellings → one form.
const ALIASES: Record<string, string> = {
  piemonte: 'piedmont', toscana: 'tuscany', bourgogne: 'burgundy', borgogna: 'burgundy',
  rhone: 'rhone', sicilia: 'sicily', sardegna: 'sardinia', veneto: 'veneto', champagne: 'champagne',
  shiraz: 'syrah', grenache: 'grenache', garnacha: 'grenache', cannonau: 'grenache',
  monastrell: 'mourvedre', mataro: 'mourvedre', primitivo: 'zinfandel',
  moselle: 'mosel',
};

const fold = (s: string) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
const tokens = (text: string | null | undefined): string[] =>
  fold(String(text ?? '')).split(/[^a-z0-9]+/).filter((t) => t.length > 1).map((t) => ALIASES[t] ?? t);

// Words that name grapes (from the app's grape list plus common extras).
const GRAPE_WORDS = new Set([
  ...GRAPE_VARIETIES.flatMap((g) => tokens(g)),
  'syrah', 'pinot', 'noir', 'blanc', 'gris', 'grigio', 'meunier', 'cabernet', 'sauvignon', 'franc', 'merlot',
  'chardonnay', 'riesling', 'chenin', 'semillon', 'viognier', 'marsanne', 'roussanne', 'gewurztraminer',
  'gruner', 'veltliner', 'albarino', 'verdejo', 'godello', 'vermentino', 'fiano', 'greco', 'garganega',
  'nebbiolo', 'sangiovese', 'tempranillo', 'malbec', 'zinfandel', 'barbera', 'dolcetto', 'gamay', 'grenache',
  'mourvedre', 'carmenere', 'aglianico', 'nerello', 'mascalese', 'touriga', 'nacional', 'blaufrankisch',
  'zweigelt', 'pinotage', 'muscat', 'moscato', 'torrontes', 'assyrtiko', 'xinomavro', 'furmint', 'petit',
  'verdot', 'carignan', 'cinsault', 'mencia', 'trousseau', 'poulsard', 'savagnin', 'aligote', 'melon',
]);

export function cellarWinesForStyle(wines: CellarWine[], style: string, region?: string | null): CellarWine[] {
  const specific = (text: string | null | undefined) =>
    tokens(text).filter((t) => !STYLE_GENERIC.has(t) && !LINKING.has(t) && !/^\d+$/.test(t));
  const styleWords = [...new Set(specific(style))];
  const grapeWords = styleWords.filter((t) => GRAPE_WORDS.has(t));
  const placeWords = styleWords.filter((t) => !GRAPE_WORDS.has(t));
  const regionWords = [...new Set(specific(region))].filter((t) => !styleWords.includes(t));
  if (!styleWords.length && !regionWords.length) return [];

  // "White Burgundy" / "Red Bordeaux": a wine whose colour is recorded must
  // be that colour (one with no colour recorded still counts).
  const styleFold = fold(style);
  const colour = /\bros[eé]\b|\brosato\b|\brosado\b/.test(styleFold) ? 'ros' : /\bsparkling\b/.test(styleFold) ? 'spark'
    : /\bwhite\b|\bblanc\b|\bbianco\b/.test(styleFold) ? 'white' : /\bred\b|\brouge\b|\brosso\b/.test(styleFold) ? 'red' : null;
  const scored: { wine: CellarWine; score: number; inRegion: boolean }[] = [];
  for (const w of wines) {
    if (w.archived_at || (w.quantity ?? 0) <= 0) continue;
    if (colour && w.style && !fold(w.style).includes(colour)) continue;
    const words = new Set(tokens([w.producer, w.wine_name, w.region, w.grape_variety].filter(Boolean).join(' ')));
    if (styleWords.length) {
      // Every place word and every grape word of the style.
      if (!placeWords.every((t) => words.has(t)) || !grapeWords.every((t) => words.has(t))) continue;
    } else if (!regionWords.every((t) => words.has(t))) {
      // A style made only of generic words: the region decides.
      continue;
    }
    const regionHits = regionWords.filter((t) => words.has(t)).length;
    scored.push({ wine: w, score: styleWords.length * 10 + regionHits, inRegion: regionHits > 0 });
  }
  // A grape-only style with a region ("Pinot Noir", Burgundy): that region's
  // wines when there are any, otherwise any wine of the grape.
  const narrowed = !placeWords.length && regionWords.length && scored.some((s) => s.inRegion)
    ? scored.filter((s) => s.inRegion)
    : scored;
  return narrowed.sort((a, b) => b.score - a.score).map((s) => s.wine);
}
