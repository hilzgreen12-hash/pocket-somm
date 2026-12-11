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

function words(s: string | null | undefined): string[] {
  return (s ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase()
    .split(/[^a-z0-9]+/).filter((w) => w.length >= 4 && !GENERIC.has(w) && !/^\d+$/.test(w) && !ORDINAL.test(w));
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

export function trustedRename(o: {
  labelWine: string | null | undefined;       // the wine name as read / typed
  canonicalWine: string | null | undefined;   // the model's "correct" name
  producer: string | null | undefined;        // label + canonical producer words are never "added"
  canonicalProducer?: string | null;
  context: (string | null | undefined)[];     // the LABEL's region / grape / style (not the model's): additions allowed
  verifiedWines: string[];                    // this producer's verified catalogue wine names
}): boolean {
  const canon = (o.canonicalWine ?? '').trim();
  const label = (o.labelWine ?? '').trim();
  if (!canon || !label) return true;
  const producerW = [...words(o.producer), ...words(o.canonicalProducer)];
  const labelW = words(label);
  const canonW = words(canon);
  const contextW = o.context.flatMap((c) => words(c));
  const added = canonW.filter((w) => !has(labelW, w) && !has(producerW, w) && !has(contextW, w));
  const dropped = labelW.filter((w) => w.length >= 5 && !has(canonW, w) && !has(producerW, w) && !has(contextW, w));
  if (added.length === 0 && dropped.length === 0) return true;
  // Every label word kept, new ones added: that's making the label MORE
  // specific than what's printed ("Barolo" → "Barolo Rocche di Castiglione") —
  // never, even when the result is a real wine of this producer.
  if (dropped.length === 0) return false;
  // Words changed (a garbled read corrected — "Palladiums" → "Palladius"):
  // trust it only when the result is a VERIFIED catalogue wine of this producer.
  const cw = new Set(canonW);
  return o.verifiedWines.some((v) => {
    const vw = words(v);
    return vw.length === cw.size && vw.every((w) => cw.has(w));
  });
}
