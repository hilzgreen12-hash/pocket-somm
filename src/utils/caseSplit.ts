// How a cellar line's bottles are cased, e.g. "2 × case of 6" or
// "Case of 6 + case of 3" (case_sizes, migration 172). Null when nothing is
// recorded, or once bottles have come and gone so the cases no longer add up.
export function caseSplitLabel(caseSizes: number[] | null | undefined, quantity: number | null | undefined): string | null {
  const sizes = (caseSizes ?? []).filter((n) => Number.isFinite(n) && n > 0);
  if (sizes.length < 2 && !(sizes.length === 1 && sizes[0] > 1)) return null;
  if (sizes.reduce((a, b) => a + b, 0) !== (quantity ?? 0)) return null;
  const counts = new Map<number, number>();
  for (const n of sizes) counts.set(n, (counts.get(n) ?? 0) + 1);
  const parts = [...counts.entries()].sort((a, b) => b[0] - a[0])
    .map(([n, c]) => (c > 1 ? `${c} × case of ${n}` : `case of ${n}`));
  const text = parts.join(' + ');
  return text.charAt(0).toUpperCase() + text.slice(1);
}
