// Matching a priced document line (a merchant statement, reserves list,
// invoice) to a wine already in the cellar, for Import Purchase Prices and
// Import Current Values.
//
// Imported wines are often stored as one name with a region in front and no
// producer ("Bordeaux Angelus", "Bordeaux Cos d Estournel"), while a merchant
// writes "Ch Angélus St Emilion 1er Grand Cru Classé". The exact key misses
// those, so when it does we compare the significant words instead: same
// vintage, same bottle size, and one side's words all found in the other's,
// once region, classification and "Château"-type words are set aside. The
// closest cellar wine wins; a tie is left alone. Every match is shown on the
// review screen before anything is saved.

const fold = (s: string | number | null | undefined) => String(s ?? '')
  .normalize('NFD').replace(/[̀-ͯ]/g, '')
  .toLowerCase()
  .replace(/\b(?:19|20)\d{2}\b/g, ' ')
  .replace(/[^a-z0-9]+/g, ' ')
  .trim();

// Words that say where or how grand a wine is, or what kind of house made it —
// never which wine it is.
const IGNORED = new Set([
  // articles and connectors
  'il', 'lo', 'la', 'le', 'les', 'gli', 'the', 'el', 'los', 'las', 'der', 'die', 'das',
  'di', 'de', 'des', 'del', 'della', 'du', 'da', 'do', 'dos', 'et', 'and', 'von', 'van', 'of', 'en', 'y', 'e', 'a', 'd', 'l',
  // house types and abbreviations
  'ch', 'chateau', 'chateaux', 'chat', 'dom', 'domaine', 'domaines', 'weingut', 'kellerei', 'cantina', 'cantine',
  'bodega', 'bodegas', 'tenuta', 'tenute', 'azienda', 'agricola', 'maison', 'estate', 'winery', 'wines', 'wine',
  'vineyard', 'vineyards', 'family', 'fattoria', 'podere', 'cave', 'caves',
  // regions a cellar import puts in front of the name
  'bordeaux', 'burgundy', 'bourgogne', 'champagne', 'california', 'rhone', 'loire', 'alsace', 'tuscany', 'toscana',
  'piedmont', 'piemonte', 'italy', 'france', 'spain', 'portugal', 'germany', 'austria', 'usa', 'australia',
  // classifications and colour
  'grand', 'cru', 'crus', '1er', 'premier', 'classe', 'gcc', 'aoc', 'doc', 'docg', 'red', 'white', 'rouge', 'blanc', 'rosso', 'bianco',
  'st', 'ste', 'saint', 'sainte',
]);

function words(...parts: (string | number | null | undefined)[]): Set<string> {
  return new Set(fold(parts.filter((p) => p != null && p !== '').join(' ')).split(' ').filter((t) => t && !IGNORED.has(t)));
}

// A name's significant words, as stored on partner stock (merchant_stock.tokens)
// so a wine card can find the partner rows that may be the same wine.
export function wineTokens(producer: string | null | undefined, wineName: string | null | undefined): string[] {
  return [...words(producer, wineName)].sort();
}

export interface DocLine { producer?: string | null; wineName?: string | null; vintage?: string | number | null; bottleSizeMl?: number | null }
export interface CellarLine { id: string; producer?: string | null; wine_name?: string | null; vintage?: string | number | null; bottle_size_ml?: number | null }

// The cellar wines this document line most likely is, or [] when no cellar
// wine is a clear match. Several come back only when the cellar holds the same
// wine on more than one line. Pass EVERY cellar wine (priced or not), so a
// line never lands on a near neighbour just because its own wine is priced.
// `lineWithin`: every word of `line` must be in the candidate (not either
// way round) — for partner offers, so a card for "Barbaresco Riserva Asili"
// never offers a merchant's plain "Barbaresco".
// `optionalWords`: words of `line` that may be missing from the candidate —
// the card's own region and appellation, which merchants often leave out.
export function looseDocMatch<T extends CellarLine>(line: DocLine, candidates: T[], opts?: { lineWithin?: boolean; optionalWords?: string | null }): T[] {
  const v = String(line.vintage ?? '').match(/\b(?:19|20)\d{2}\b/)?.[0] ?? '';
  const size = line.bottleSizeMl ?? 750;
  const doc = words(line.producer, line.wineName);
  if (opts?.optionalWords) {
    const optional = words(opts.optionalWords);
    for (const t of [...doc]) if (optional.has(t) && doc.size > 1) doc.delete(t);
  }
  if (doc.size === 0) return [];
  const scored: { w: T; key: string; extra: number }[] = [];
  for (const w of candidates) {
    const wv = String(w.vintage ?? '').match(/\b(?:19|20)\d{2}\b/)?.[0] ?? '';
    // Non-vintage on both sides is fine; otherwise the years must agree.
    if (wv !== v) continue;
    if ((w.bottle_size_ml ?? 750) !== size) continue;
    const cel = words(w.producer, w.wine_name);
    if (cel.size === 0) continue;
    const [small, big] = opts?.lineWithin ? [doc, cel] : cel.size <= doc.size ? [cel, doc] : [doc, cel];
    let inside = true;
    for (const t of small) if (!big.has(t)) { inside = false; break; }
    if (!inside) continue;
    // One shared word is only enough when it is a real name, not a short scrap.
    if (small.size === 1 && [...small][0].length < 4) continue;
    scored.push({ w, key: [...cel].sort().join(' '), extra: big.size - small.size });
  }
  if (!scored.length) return [];
  scored.sort((a, b) => a.extra - b.extra);
  const best = scored[0];
  // A different cellar wine just as close: can't tell which, so leave it.
  if (scored.some((s) => s.key !== best.key && s.extra === best.extra)) return [];
  return scored.filter((s) => s.key === best.key).map((s) => s.w);
}
