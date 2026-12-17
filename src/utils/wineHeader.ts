// Shared wine-name rules used throughout the app.
//
// Many wines — especially French — are named after their producer, and the
// producer and wine name are stored separately, so joining them naively shows
// the name twice ("Château Grand-Puy-Lacoste Château Grand-Puy-Lacoste").
// wineNameParts() decides what to show, comparing names without accents,
// punctuation, spacing or case:
//   - same name ("Château X" / "Chateau X")          → producer only
//   - wine name inside the producer ("Tenuta dell'Ornellaia" / "Ornellaia",
//     "Château Grand-Puy-Lacoste" / "Grand Puy Lacoste") → producer only
//   - wine name starts with the producer ("Chateau Palmer" /
//     "Chateau Palmer 3eme Cru Classe")             → wine name only
//   - otherwise                                     → producer, then wine name
// Display only — stored names are never changed (lookups rely on them).

// Words without accents, punctuation or case: "Château Grand-Puy-Lacoste" →
// ["chateau","grand","puy","lacoste"]. Whole words, so a wine called "Rosé"
// is never hidden inside a producer called "Domaine des Roses".
function nameWords(s: string | null | undefined): string[] {
  return (s ?? '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .split(/[^a-z0-9]+/)
    .filter(Boolean);
}

function wordsAt(hay: string[], needle: string[], at: number): boolean {
  return needle.every((w, i) => hay[at + i] === w);
}

export function wineNameParts(
  producer: string | null | undefined,
  wineName: string | null | undefined,
): string[] {
  const p = (producer ?? '').trim();
  const n = (wineName ?? '').trim();
  if (!p) return n ? [n] : [];
  if (!n) return [p];
  const pw = nameWords(p);
  const nw = nameWords(n);
  if (!pw.length || !nw.length) return [p, n];
  // Wine name is the producer, or a run of whole words inside it.
  if (nw.length <= pw.length) {
    for (let i = 0; i + nw.length <= pw.length; i++) if (wordsAt(pw, nw, i)) return [p];
  }
  // Wine name begins with the whole producer name.
  if (nw.length > pw.length && wordsAt(nw, pw, 0)) return [n];
  return [p, n];
}

// "Producer Wine Name" as one string, deduped — for titles and list rows.
export function wineDisplayName(
  producer: string | null | undefined,
  wineName: string | null | undefined,
  sep = ' ',
): string {
  return wineNameParts(producer, wineName).join(sep);
}

// The wine card header line: Producer · Wine Name · Vintage, deduped.
// Region is displayed separately below this line.
export function wineHeaderLine(
  producer: string | null | undefined,
  wineName: string | null | undefined,
  vintage: string | number | null | undefined,
): string {
  const v = vintage != null && String(vintage).trim() ? String(vintage).trim() : null;
  return [...wineNameParts(producer, wineName), v].filter((x): x is string => !!x).join(' · ');
}
