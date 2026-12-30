// A wine name that repeats its producer at the end (owner report 2026-12-30:
// "Schloss Lieser" / "Wehlener Sonnenuhr Riesling Grosses Gewächs Schloss
// Lieser") makes every Wine-Searcher lookup read "Schloss Lieser … Schloss
// Lieser". When a wine is saved, the repeated producer is dropped.
//
// Left alone when what's before it ends in a joining word, because there the
// producer is part of the wine's real name: "Grand Vin de Château Latour",
// "Pavillon Rouge du Château Margaux".

const fold = (s: string) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim();

const JOINING = /\b(de|du|des|d|di|del|della|dei|da|do|dos|von|vom|van|of|by|la|le|les|the|and|et|y|e)$/i;

export function tidyWineName(producer: string | null | undefined, wineName: string | null | undefined): string | null | undefined {
  if (!producer || !wineName) return wineName;
  const p = fold(producer);
  const n = fold(wineName);
  if (!p || n === p || !n.endsWith(' ' + p)) return wineName;
  // Cut the same number of words off the original (keeps its accents and case).
  const pWords = p.split(' ').length;
  const words = wineName.trim().split(/\s+/);
  if (words.length <= pWords) return wineName;
  const kept = words.slice(0, words.length - pWords).join(' ').replace(/[\s,–—-]+$/, '');
  if (!kept || JOINING.test(fold(kept))) return wineName;
  // The cut must match the producer word for word (guards odd punctuation).
  if (fold(words.slice(words.length - pWords).join(' ')) !== p) return wineName;
  return kept;
}
