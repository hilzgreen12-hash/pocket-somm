// Wine Intel may return a "canonical" wine name. That's meant for fixing a
// garbled read ("Ebensady Palladiums" → "Palladius"), not for making a label
// MORE specific than what's printed. On 2026-11-25 a correctly read Pierre
// Paillard "Ambonnay Grand Cru Blanc de Noirs Vieilles Vignes" came back as
// "Les Mottelettes Ambonnay Grand Cru Blanc de Noirs" — the house's Bouzy Blanc
// de Blancs' name pinned onto a different bottle; a "Vietti Barolo" became
// "Barolo Rocche di Castiglione". (Owner-approved fix, 2026-12-11.)
//
// Rule: keep the label's own name when the canonical name ADDS a distinctive
// word that isn't on the label, or DROPS one that is — unless every such word
// is the wine's appellation / region / grape, a close spelling correction of a
// label word, or the canonical name is a VERIFIED catalogue wine of this
// producer. Pure string work; no lookups.

const GENERIC = new Set([
  'grand', 'premier', 'brut', 'blanc', 'blancs', 'noir', 'noirs', 'rouge', 'rosso', 'bianco', 'rose', 'rosado',
  'extra', 'cuvee', 'reserve', 'reserva', 'riserva', 'vieilles', 'vignes', 'chateau', 'domaine', 'champagne',
  'millesime', 'vintage', 'estate', 'classico', 'superiore', 'vineyard', 'vineyards', 'wine', 'wines',
  'selection', 'nature', 'dosage', 'magnum', 'village', 'villages', 'grande', 'gran', 'vigna', 'vino', 'tinto',
  'blanco', 'weingut', 'tenuta', 'bodega', 'bodegas', 'maison', 'cellars', 'winery', 'sparkling', 'still',
  'classe', 'classee', 'cuvee',
]);
// Classification ordinals ("2ème Cru Classé", "1er", "5th") aren't a wine's name.
const ORDINAL = /^\d+(er|re|eme|e|nd|rd|th|st)$/;
// A well-formed Roman numeral of 2–7 letters (XIV, XVIII) — an edition marker.
const ROMAN = /^(?=[ivxlc]{2,7}$)c{0,3}(xc|xl|l?x{0,3})(ix|iv|v?i{0,3})$/;

function words(s: string | null | undefined): string[] {
  return (s ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase()
    .split(/[^a-z0-9]+/).filter((w) => w.length >= 4 && !GENERIC.has(w) && !/^\d+$/.test(w) && !ORDINAL.test(w)
      // edition markers ("No22", "MV18", "XVIII") are compared by editionTokens() instead
      && !/^[a-z]{1,3}\d{1,3}$/.test(w) && !ROMAN.test(w));
}

// Same word allowing a couple of slips in a long one ("Palladiums" / "Palladius").
function close(a: string, b: string): boolean {
  if (a === b) return true;
  if (Math.min(a.length, b.length) < 5) return false;
  const m = a.length, n = b.length;
  if (Math.abs(m - n) > 2) return false;
  let prev = Array.from({ length: n + 1 }, (_, j) => j);
  for (let i = 1; i <= m; i++) {
    const cur = [i];
    for (let j = 1; j <= n; j++) cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
    prev = cur;
  }
  return prev[n] <= 2;
}

const has = (list: string[], w: string) => list.some((x) => close(x, w));

// Words that say what KIND of producer it is, not which one ("Vigneti", "Cantina").
const PRODUCER_GENERIC = new Set([
  'vigneti', 'vigne', 'cantina', 'cantine', 'azienda', 'agricola', 'agraria', 'fattoria', 'podere', 'poderi',
  'cascina', 'castello', 'tenute', 'famiglia', 'famille', 'freres', 'fratelli', 'hermanos', 'pere', 'fils',
  'clos', 'casa', 'quinta', 'herdade', 'heritiers', 'successeurs', 'vignerons', 'cave', 'caves', 'family',
  'brothers', 'sons', 'house',
]);
const producerWords = (s: string | null | undefined) => words(s).filter((w) => !PRODUCER_GENERIC.has(w));

// The model swapped the label's producer for a different one: the label names a
// producer clearly (distinctive words) and the "correct" producer shares none of
// them. A correctly read "Vigneti Giacomo Boveri Lacrime del Bricco" came back as
// "Vigneti Massa" — a neighbour that makes no such wine (owner, 2026-12-16).
export function producerSwapped(labelProducer: string | null | undefined, canonicalProducer: string | null | undefined): boolean {
  const cp = (canonicalProducer ?? '').trim();
  if (!cp || cp.toLowerCase() === (labelProducer ?? '').trim().toLowerCase()) return false;
  const lw = producerWords(labelProducer);
  const cw = producerWords(cp);
  if (lw.length === 0 || cw.length === 0) return false;
  return !lw.some((w) => has(cw, w));
}

// Edition markers — "XIV", "746", "171ème", "R20", "P2", "MV18", "No.22",
// "Base 2019". words() can't see them (too short / numeric / ordinal), so
// "Les Parcelles XIV" → "Les Parcelles" or "171ème" → "170ème" slipped
// through (owner bug sweep 2026-12-11). Compared by value, so "No.22" meets
// "No22" and "R.018" meets "R018". Short classification ordinals (1er, 2ème)
// stay generic.
function editionTokens(s: string | null | undefined): string[] {
  const t = (s ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().split(/[^a-z0-9]+/).filter(Boolean);
  const out: string[] = [];
  t.forEach((w, i) => {
    let m: RegExpMatchArray | null;
    if (ROMAN.test(w)) out.push(`r:${w}`);
    else if (/^\d{2,3}$/.test(w)) out.push(`n:${Number(w)}`);
    else if (/^\d{4}$/.test(w) && t[i - 1] === 'base') out.push(`n:${Number(w) % 100}`);
    else if ((m = w.match(/^(\d{3,})(er|re|eme|e|nd|rd|th|st)$/))) out.push(`n:${Number(m[1])}`);
    else if ((m = w.match(/^[a-z]{1,3}(\d{1,3})$/))) out.push(`n:${Number(m[1])}`);
  });
  return out.sort();
}

export interface RenameCheck {
  ok: boolean;
  // Rejected only for want of a verified catalogue match: the caller may fetch
  // the producer's verified wines and check again (kept lazy so a cached card
  // doesn't pay a DB round trip every time).
  needsVerified: boolean;
}

export function trustedRename(o: {
  labelWine: string | null | undefined;       // the wine name as read / typed
  canonicalWine: string | null | undefined;   // the model's "correct" name
  producer: string | null | undefined;        // label + canonical producer words are never "added"
  canonicalProducer?: string | null;
  context: (string | null | undefined)[];     // the LABEL's region / grape / style (not the model's): additions allowed
  verifiedWines: string[];                    // this producer's verified catalogue wine names
}): RenameCheck {
  const canon = (o.canonicalWine ?? '').trim();
  const label = (o.labelWine ?? '').trim();
  const OK = { ok: true, needsVerified: false }, NO = { ok: false, needsVerified: false };
  // An empty label name (producer-only label, "Vietti") is still checked:
  // every canonical word must then be producer / region / grape / style.
  if (!canon) return OK;
  if (editionTokens(label).join() !== editionTokens(canon).join()) return NO;
  // A different producer altogether: trust it only when that producer's
  // VERIFIED catalogue holds this wine (a garbled read, "Ebensady" → "Sadie").
  // Its words must not count as allowed additions either.
  if (producerSwapped(o.producer, o.canonicalProducer)) {
    const cwSet = new Set(words(canon));
    const verified = o.verifiedWines.some((v) => {
      const vw = words(v);
      return vw.length === cwSet.size && vw.every((w) => cwSet.has(w));
    });
    return { ok: verified, needsVerified: !verified };
  }
  const producerW = [...words(o.producer), ...words(o.canonicalProducer)];
  const labelW = words(label);
  const canonW = words(canon);
  const contextW = o.context.flatMap((c) => words(c));
  const added = canonW.filter((w) => !has(labelW, w) && !has(producerW, w) && !has(contextW, w));
  const dropped = labelW.filter((w) => w.length >= 5 && !has(canonW, w) && !has(producerW, w) && !has(contextW, w));
  if (added.length === 0 && dropped.length === 0) return OK;
  // Every label word kept, new ones added: that's making the label MORE
  // specific than what's printed ("Barolo" → "Barolo Rocche di Castiglione") —
  // never, even when the result is a real wine of this producer.
  if (dropped.length === 0) return NO;
  // Words changed (a garbled read corrected — "Palladiums" → "Palladius"):
  // trust it only when the result is a VERIFIED catalogue wine of this producer.
  const cw = new Set(canonW);
  const verified = o.verifiedWines.some((v) => {
    const vw = words(v);
    return vw.length === cw.size && vw.every((w) => cw.has(w));
  });
  return { ok: verified, needsVerified: !verified };
}
