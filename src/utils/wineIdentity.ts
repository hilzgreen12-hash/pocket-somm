// Standalone wine-identity matching key — kept dependency-free so it can be
// shared by wineConnections, reviewDedup and the chosen-wines API without
// creating an import cycle (reviewDedup ↔ cellarReview ↔ wineConnections).

// Normalize for identity matching, tolerant of the formatting differences that
// crop up between a label scan and a list scan of the SAME wine: strip
// diacritics ("Château" == "Chateau"), drop any 4-digit vintage embedded in the
// name (we match vintage-agnostically anyway, so "Barolo Ravera 2019" ==
// "Barolo Ravera"), fold punctuation to spaces, collapse and trim.
const norm = (s: string | null | undefined) => (s ?? '')
  .normalize('NFD').replace(/[̀-ͯ]/g, '')
  .toLowerCase()
  // Same classification written two ways: "Grosses Gewächs" == "GG",
  // "Premier Cru" == "1er Cru" (a scan reads one, the cellar holds the other).
  .replace(/\bgro(?:ss|ß)es\s+gewa(?:e)?chs\b/g, ' gg ')
  .replace(/\bpremier\s+cru\b/g, ' 1er cru ')
  .replace(/\b(?:19|20)\d{2}\b/g, ' ')
  .replace(/[^a-z0-9]+/g, ' ')
  .trim();

// Definite articles that appear (or not) on a producer name without changing the
// wine — "Il Marroneto" == "Marroneto", "Le Pin" == "Pin". Dropped from the key.
// Prepositions that carry meaning inside an appellation (di, de, del, du…) are
// deliberately NOT here — "Brunello di Montalcino" keeps its "di".
const ARTICLES = new Set(['il', 'lo', 'la', 'le', 'les', 'gli', 'the', 'el', 'los', 'las', 'der', 'die', 'das']);

// Generic winery-TYPE words that may or may not prefix a producer without
// changing which wine it is — "Château Pontet-Canet" == "Pontet-Canet",
// "Kellerei/Cantina Terlan" == "Terlan", "Weingut Keller" == "Keller". Dropped
// from the identity key so the same wine filed with or without them matches.
// Kept deliberately conservative: identity-BEARING words (Clos, Mas, Castello,
// Quinta, Finca, Hospices…) are NOT here, so distinct estates don't over-merge.
const PRODUCER_WORDS = new Set([
  'chateau', 'domaine', 'domaines', 'weingut', 'weinhaus', 'kellerei', 'cantina', 'cantine',
  'bodega', 'bodegas', 'tenuta', 'tenute', 'azienda', 'maison', 'estate', 'winery', 'weinbau',
  'vineyard', 'vineyards', 'wines', 'wine', 'family', 'champagne',
]);

// Words dropped from the identity key — articles + winery-type words.
const KEY_STOPWORDS = new Set([...ARTICLES, ...PRODUCER_WORDS]);

// Fold accents + lowercase for accent-insensitive text search ("Müller" ==
// "Muller"). Keeps everything else (punctuation, digits) so it's safe for
// free-text "does this contain that" matching, unlike the stricter key below.
export function foldAccents(s: string | null | undefined): string {
  return (s ?? '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
}

// Search a wine's details the way people type: every word of the query must
// appear somewhere in the fields, in any order — "Stella Rosa" finds "Stella di
// Campalto Brunello di Montalcino Rosa". Accent- and case-insensitive.
export function matchesWineSearch(fields: ReadonlyArray<string | number | null | undefined>, query: string): boolean {
  const words = foldAccents(query).split(/\s+/).filter(Boolean);
  if (words.length === 0) return true;
  const hay = foldAccents(fields.filter((f) => f != null && f !== '').join(' '));
  return words.every((w) => hay.includes(w));
}

// Canonical search string for the Wine-Searcher API and any external lookup —
// the SAME producer/name identity the header displays, collapsed to one query
// string. Producer + wine name, but never repeating the producer when the name
// already leads with it (or equals it), so "Penfolds" + "Penfolds Grange" →
// "Penfolds Grange", not "Penfolds Penfolds Grange". Keeps display, lookup and
// stored record documenting the wine the same way.
export function wineQueryName(
  producer: string | null | undefined,
  wineName: string | null | undefined,
): string {
  // The PLAIN producer + name is always the first query: adding an appellation
  // can match a different listing ("Château Lafite Rothschild Pauillac" priced
  // above the Grand Vin). See wineQueryAltName for the fallback.
  const p = (producer ?? '').trim();
  const n = (wineName ?? '').trim();
  if (!p) return n;
  if (!n) return p;
  const pl = p.toLowerCase();
  const nl = n.toLowerCase();
  if (nl === pl || nl.startsWith(pl + ' ')) return n;
  return `${p} ${n}`;
}

// Order- and field-placement-independent identity key. A label scan and a list
// scan of the same wine often split producer vs name differently (or repeat the
// producer inside the name), so we match on the SET of significant words across
// BOTH fields: same words in any order/placement → same wine; different words →
// different wine (kept conservative so distinct cuvées don't merge). Definite
// articles are dropped so "Il Marroneto" and "Marroneto" match.
export function wineNameKey(producer: string | null | undefined, wineName: string | null | undefined): string {
  const tokens = norm(`${producer ?? ''} ${wineName ?? ''}`).split(' ').filter((t) => t && !KEY_STOPWORDS.has(t));
  return Array.from(new Set(tokens)).sort().join(' ');
}

// Significant-word token set across the supplied fields (producer, wine name,
// grape…). 3+ chars so short connectors don't count; articles dropped.
function identityTokens(...parts: (string | number | null | undefined)[]): Set<string> {
  const joined = parts.filter((p) => p != null && p !== '').map(String).join(' ');
  return new Set(norm(joined).split(' ').filter((t) => t.length >= 3 && !KEY_STOPWORDS.has(t)));
}

// LOOSER identity match, used only as a FALLBACK after wineNameKey exact fails.
// The same wine scanned twice often splits producer/name/grape differently — one
// row folds the grape into the name ("Iron Syrah Kasteelsig"), another keeps it
// as a separate field ("Iron Kasteelsig" + grape Syrah). We treat them as the
// same wine when the (normalised) vintage matches AND one side's significant
// words are a SUBSET of the other's, tokenising producer + name + grape. The
// smaller set must have ≥2 tokens so a lone shared grape word can't false-match.
export function looseWineMatch(
  a: { producer?: string | null; wineName?: string | null; grape?: string | null; vintage?: string | number | null; region?: string | null },
  b: { producer?: string | null; wineName?: string | null; grape?: string | null; vintage?: string | number | null; region?: string | null },
): boolean {
  const av = String(a.vintage ?? '').trim().toLowerCase();
  const bv = String(b.vintage ?? '').trim().toLowerCase();
  if (!av || av !== bv) return false;
  const at = identityTokens(a.producer, a.wineName, a.grape);
  const bt = identityTokens(b.producer, b.wineName, b.grape);
  if (at.size < 2 || bt.size < 2) return false;
  const [small, big] = at.size <= bt.size ? [at, bt] : [bt, at];
  for (const t of small) if (!big.has(t)) return false;
  // Short cuvée codes count too: "Roses de Jeanne HL/R21" vs "BO/R21" share
  // every 3+ letter word but are different wines — the smaller side's short
  // tokens must also appear on the bigger side.
  const shortOf = (w: typeof a) => new Set(norm([w.producer, w.wineName, w.grape].filter(Boolean).join(' ')).split(' ').filter((t) => t && t.length < 3 && !/^\d+$/.test(t) && !KEY_STOPWORDS.has(t) && !SHORT_CONNECTORS.has(t)));
  const [sa, sb] = [shortOf(a), shortOf(b)];
  const [ss, sbg] = small === at ? [sa, sb] : [sb, sa];
  for (const t of ss) if (!sbg.has(t)) return false;
  // The longer name's EXTRA words (owner, 2026-12-08): a word that only
  // describes the wine — its appellation or region, a grape, a colour or a
  // classification — keeps it the same wine ("Pieve Santa Restituta" ==
  // "Pieve Santa Restituta Brunello di Montalcino"). Any other word in the
  // WINE NAME names a different cuvée: Gaja's Rennina and Sugarille are not its
  // plain Brunello, Sorì Tildìn is not Gaja Barbaresco. Extra words in the
  // PRODUCER field are allowed — producers are written with and without first
  // names and suffixes ("Armand Rousseau" / "Rousseau").
  const bigSide = small === at ? b : a;
  const producerWords = identityTokens(bigSide.producer);
  const regionWords = identityTokens(a.region, b.region);
  for (const t of big) {
    if (small.has(t) || producerWords.has(t) || regionWords.has(t)) continue;
    if (!DESCRIPTIVE_WORDS.has(t)) return false;
  }
  return true;
}

// Words that describe a wine without naming which cuvée it is: places
// (appellations, regions, countries), grapes, colours, styles and
// classifications. Used only to decide whether a longer name is the same wine
// written more fully (see looseWineMatch).
const DESCRIPTIVE_WORDS = new Set(norm([
  // classification and filler. NOT here, because they name a different wine:
  // premier/1er (village vs 1er Cru), riserva/reserva/gran/crianza, classico,
  // superiore, white/rosé colours (Châteauneuf vs Châteauneuf Blanc), and
  // sweetness or dosage (Brut vs Brut Nature, Sec).
  'grand cru classe classified growth saint sainte blend blonde brune',
  'doc docg aoc aop igt igp dop vdp appellation controlee protegee origine denominazione origen calificada',
  'grand vin cuvee red rouge tinto rosso brut still magnum bottle cases case vino vin vins',
  // countries and big regions
  'france italy italia spain espana portugal germany deutschland austria osterreich usa america australia zealand',
  'new south africa argentina chile greece hungary lebanon england',
  'bordeaux burgundy bourgogne champagne rhone loire alsace jura savoie languedoc roussillon provence beaujolais',
  'tuscany toscana piedmont piemonte veneto sicily sicilia sardinia sardegna campania puglia friuli alto adige',
  'rioja ribera duero priorat jerez sherry douro porto port mosel rheingau pfalz nahe wachau kamptal',
  'california napa sonoma valley county coast oregon willamette washington columbia barossa mclaren vale',
  'margaret river yarra hunter coonawarra marlborough otago central hawkes bay stellenbosch swartland mendoza',
  // appellations
  'brunello montalcino montepulciano nobile chianti bolgheri barolo barbaresco langhe alba asti roero gattinara',
  'amarone valpolicella soave etna taurasi',
  'medoc haut pauillac margaux julien estephe emilion pomerol graves pessac leognan sauternes barsac fronsac',
  'cote cotes nuits beaune chablis meursault puligny chassagne montrachet gevrey chambertin vosne romanee',
  'chambolle musigny morey denis volnay pommard corton santenay marsannay mercurey givry rully macon pouilly fuisse',
  'chateauneuf pape hermitage crozes rotie cornas gigondas vacqueyras condrieu joseph',
  'sancerre fume vouvray savennieres chinon bourgueil muscadet',
  'morgon fleurie moulin brouilly julienas chiroubles regnie chenas',
].join(' ')).split(' ').concat(
  // grapes (one word at a time: "Pinot Noir" → pinot, noir)
  norm([
    'pinot noir gris grigio meunier cabernet sauvignon franc merlot syrah shiraz grenache garnacha mourvedre',
    'nebbiolo sangiovese tempranillo malbec zinfandel primitivo barbera dolcetto gamay carignan cinsault',
    'chardonnay riesling chenin semillon viognier marsanne roussanne gewurztraminer gruner veltliner albarino',
    'verdejo godello vermentino fiano greco garganega aglianico nerello mascalese touriga nacional blaufrankisch',
    'pinotage muscat moscato furmint assyrtiko xinomavro carmenere petit verdot mencia trousseau poulsard savagnin',
  ].join(' ')).split(' '),
));

// Two-letter connectors that may appear in one rendering of a name and not the
// other ("Brunello di Montalcino" vs "Brunello Montalcino") — never identity.
const SHORT_CONNECTORS = new Set(['di', 'de', 'du', 'da', 'do', 'la', 'le', 'el', 'en', 'et', 'y', 'e', 'a', 'of', 'am', 'im', 'an', 'zu', 'st', 'ch']);

// The wine name to LOOK UP with. When the stored name is blank or just repeats
// the producer ("Il Marroneto" / "Il Marroneto"), the wine is the producer's
// appellation wine, so borrow the appellation from the region — only when the
// region is "Appellation, Region, Country" (3+ parts), so a broad "Tuscany,
// Italy" never gets bolted on. "Il Marroneto" + "Brunello di Montalcino,
// Tuscany, Italy" → "Brunello di Montalcino" (Wine-Searcher and the model both
// miss the bare producer name).
export function lookupWineName(
  producer: string | null | undefined,
  wineName: string | null | undefined,
  region?: string | null,
): string {
  const n = (wineName ?? '').trim();
  const repeatsProducer = !n || norm(n) === norm(producer);
  if (!repeatsProducer || !region) return n;
  // A self-named Château / Clos / Domaine IS its wine ("Château Latour" is the
  // Grand Vin, not "Pauillac") — never swap in the appellation.
  if (/^(ch[aâ]teau|chateau|clos|domaine|dom\.?)\b/i.test((producer ?? '').trim())) return n;
  const parts = region.split(',').map((x) => x.trim()).filter(Boolean);
  if (parts.length < 3) return n;
  const appellation = parts[0];
  if (norm(producer).includes(norm(appellation))) return n;
  return appellation;
}

// The producer as Wine-Searcher would write it: without an aside in brackets
// or a second name after a slash ("Famille Perrin (Perrin & Fils)" or
// "Famille Perrin / Perrin & Fils" → "Famille Perrin").
function plainProducer(producer: string | null | undefined): string {
  return (producer ?? '')
    .replace(/\([^)]*\)/g, ' ')
    .split(/\s+\/\s+/)[0]
    .replace(/\s{2,}/g, ' ')
    .trim();
}

// FALLBACK query when the plain name finds nothing on Wine-Searcher. Its API
// matches names strictly and writes most French wines as producer +
// appellation + cuvée ("Famille Perrin Chateauneuf-du-Pape Les Sinards"), so:
//   • blank name, or one that only repeats the producer: producer + the
//     region's appellation ("Il Marroneto" → "Il Marroneto Brunello di Montalcino");
//   • a cuvée name: producer + appellation + cuvée, unless the appellation is
//     already in the name;
//   • otherwise, a producer written with extras in brackets or after a slash,
//     without them.
// Null when there's no better name to try.
export function wineQueryAltName(
  producer: string | null | undefined,
  wineName: string | null | undefined,
  region?: string | null,
): string | null {
  const plain = wineQueryName(producer, wineName);
  const p = plainProducer(producer);
  const n = (wineName ?? '').trim();
  const differs = (alt: string) => (alt && alt.toLowerCase() !== plain.toLowerCase() ? alt : null);

  // Blank or repeated name: the appellation stands in for it (or, for a
  // self-named château, nothing better is tried).
  const repeats = !n || norm(n) === norm(producer) || norm(n) === norm(p);
  const swapped = lookupWineName(producer, wineName, region);
  if (swapped !== n) return differs(!p ? swapped : !swapped ? p : `${p} ${swapped}`);
  if (repeats) return differs(wineQueryName(p, n));

  // A cuvée: put the appellation between producer and cuvée.
  const parts = (region ?? '').split(',').map((x) => x.trim()).filter(Boolean);
  const appellation = parts.length >= 3 ? parts[0] : null;
  if (appellation && n && p && !norm(n).includes(norm(appellation)) && !norm(p).includes(norm(appellation))) {
    return differs(`${p} ${appellation} ${wineQueryName(p, n).slice(p.length).trim() || n}`);
  }
  return differs(wineQueryName(p, n));
}

// A typed vintage as Vinster stores it: a plausible 4-digit year, or 'NV' for
// "NV" / "non vintage". Anything else (blank, "19", "2O19") → null, so the
// caller asks again instead of guessing.
export function normaliseVintage(input: string | null | undefined): string | null {
  const t = (input ?? '').trim();
  if (/^(nv|non[\s-]?vintage)$/i.test(t)) return 'NV';
  if (/^\d{4}$/.test(t)) {
    const y = Number(t);
    if (y >= 1800 && y <= new Date().getFullYear() + 1) return t;
  }
  return null;
}
