import type { CellarImportWine } from '../api/label';
import { foldAccents, wineNameKey } from './wineIdentity';

// Deterministic profiles for known merchant and cellar-app exports. When a
// sheet's header matches a profile's fingerprint, we map it exactly in code —
// instant, free, and 100% accurate, with that source's own case rules baked in. Anything
// unrecognized falls through to the Claude parser. Adding a new merchant is a
// small, self-contained function below + an entry in PROFILES.

type Cols = Record<string, number>;
const N = (s: unknown): string => (s ?? '').toString().trim().toLowerCase();

// Find the header row (not always row 0) by requiring every fingerprint column
// to be present, and return a name→index map for it.
function headerMatch(rows: string[][], required: string[]): { idx: number; cols: Cols } | null {
  const want = required.map(N);
  for (let i = 0; i < Math.min(rows.length, 25); i++) {
    const cells = rows[i].map(N);
    if (want.every((req) => cells.includes(req))) {
      const cols: Cols = {};
      rows[i].forEach((c, j) => { const k = N(c); if (!(k in cols)) cols[k] = j; });
      return { idx: i, cols };
    }
  }
  return null;
}
function ci(cols: Cols, ...names: string[]): number {
  for (const n of names) { const i = cols[N(n)]; if (i != null) return i; }
  return -1;
}
function get(row: string[], i: number): string { return i >= 0 && i < row.length ? (row[i] ?? '').toString().trim() : ''; }
function intOf(s: string): number | null { const n = parseInt(String(s).replace(/[^0-9]/g, ''), 10); return Number.isFinite(n) ? n : null; }
// A number from a cell. A comma before 1–2 final digits is a decimal point
// ("12,50" → 12.5, "1.250,50" → 1250.5); otherwise commas group thousands
// ("1,250" → 1250).
function numOf(s: string): number | null {
  const t = String(s).replace(/[^0-9.,]/g, '');
  const n = parseFloat(/^[\d.]*,\d{1,2}$/.test(t) ? t.replace(/\./g, '').replace(',', '.') : t.replace(/,/g, ''));
  return Number.isFinite(n) ? n : null;
}
function yr(s: string): string | null { const m = String(s).match(/(?:19|20)\d{2}/); return m ? m[0] : null; }
function yrTo(s: string): string | null { const m = String(s).match(/(?:19|20)\d{2}\D+((?:19|20)\d{2})/); return m ? m[1] : null; }
function stripLeadingVintage(name: string): string { return name.replace(/^\s*(?:19|20)\d{2}\s+/, '').trim(); }

function volToMl(s: string): number {
  const t = N(s);
  if (/magnum/.test(t)) return 1500;
  if (/jeroboam/.test(t)) return 3000;
  if (/methuselah/.test(t)) return 6000;
  if (/half/.test(t)) return 375;
  let m = t.match(/([\d.]+)\s*cl/); if (m) return Math.round(parseFloat(m[1]) * 10);
  m = t.match(/([\d.]+)\s*ml/); if (m) return Math.round(parseFloat(m[1]));
  m = t.match(/([\d.]+)\s*l\b/); if (m) return Math.round(parseFloat(m[1]) * 1000);
  return 750;
}
// Parse a pack descriptor into bottles-per-case + per-bottle size. Handles
// "6x75cl" / "12X75cl" / "1x150cl" / "24x37.5cl" and "Case, 6 Bottles" / "Bottle".
function parsePack(s: string): { bottlesPerCase: number; bottleSizeMl: number } {
  const t = N(s);
  let m = t.match(/(\d+)\s*[x×]\s*([\d.]+\s*(?:cl|ml|l))/);
  if (m) return { bottlesPerCase: parseInt(m[1], 10) || 1, bottleSizeMl: volToMl(m[2]) };
  m = t.match(/case[,\s]+(\d+)\s*bottle/);
  if (m) return { bottlesPerCase: parseInt(m[1], 10) || 1, bottleSizeMl: volToMl(t) };
  return { bottlesPerCase: 1, bottleSizeMl: volToMl(t) };
}
function colourOf(s: string): CellarImportWine['colour'] {
  const t = N(s);
  if (/ros[eé]/.test(t)) return 'Rosé';
  if (/spark|champ/.test(t)) return 'Sparkling';
  if (/fort|port|sherry|madeira/.test(t)) return 'Fortified';
  if (/white|blanc/.test(t)) return 'White';
  if (/red|rouge|rosso/.test(t)) return 'Red';
  return null;
}

// The cuvée name with the producer taken out where it only repeats it, so a row
// doesn't read "Château Margaux Château Margaux": "Château Margaux" /
// "Chateau Margaux" → null, "Penfolds" / "Penfolds Grange" → "Grange".
export function cuveeName(producer: string | null, wineName: string | null): string | null {
  const p = (producer ?? '').trim();
  const n = (wineName ?? '').trim();
  if (!n) return null;
  if (!p) return n;
  const key = wineNameKey(p, null);
  if (key && key === wineNameKey(n, null)) return null;
  if (!foldAccents(n).startsWith(`${foldAccents(p)} `)) return n;
  return n.split(/\s+/).slice(p.split(/\s+/).length).join(' ');
}

// A merchant description often ends with the region and country it also gives
// in their own columns ("Guidalberto, Tenuta San Guido, Tuscany, Italy"); drop
// those trailing repeats so the line reads as the wine (2026-12-07 test files).
function trimPlaceTail(desc: string, ...places: (string | null)[]): string {
  const known = new Set(places.filter(Boolean).flatMap((p) => String(p).split(/\s*,\s*/)).map((p) => foldAccents(N(p))));
  const parts = desc.split(/\s*,\s*/).map((x) => x.trim()).filter(Boolean);
  while (parts.length > 1 && known.has(foldAccents(N(parts[parts.length - 1])))) parts.pop();
  return parts.join(', ');
}
// Release notes in a name: "… Domaine Leflaive Ex Cellar 2023" → "… Domaine Leflaive".
function stripReleaseNote(name: string): string {
  return name.replace(/\s*\bex[- ](?:cellars?|ch[aâ]teau|domaine|estate)\b(?:\s+(?:19|20)\d{2})?\s*$/i, '').trim();
}
// Countries a heading may give on its own ("Italy" rather than "France - Bordeaux").
const COUNTRIES = new Set(['france', 'italy', 'spain', 'portugal', 'germany', 'austria', 'usa', 'united states', 'australia', 'new zealand', 'south africa', 'argentina', 'chile', 'hungary', 'greece', 'lebanon', 'england', 'switzerland', 'canada']);

function mkWine(p: Partial<CellarImportWine>): CellarImportWine {
  return {
    producer: null, wineName: null, vintage: null, region: null, country: null, colour: null,
    bottleSizeMl: 750, totalBottles: 1, packaging: 'loose', bottlesPerCase: null, cases: null, looseBottles: null,
    drinkingWindowFrom: null, drinkingWindowTo: null, purchasePricePerBottle: null, marketPricePerBottle: null, currency: 'GBP', notes: null,
    ...p,
  };
}

// Berry Bros & Rudd — "My Cellar View". Count is already in bottles; Case Size
// gives bottles-per-case; rich extras (region/colour/drinking window/price).
function parseBerryBros(rows: string[][]): CellarImportWine[] | null {
  // Some My Cellar View exports have no Parent ID column (2026-12-07 test file).
  const h = headerMatch(rows, ['parent id', 'quantity in bottles']) ?? headerMatch(rows, ['description', 'quantity in bottles', 'eligible for sale on bbx']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    desc: ci(cols, 'description'), vint: ci(cols, 'vintage'), region: ci(cols, 'region'), country: ci(cols, 'country'),
    colour: ci(cols, 'colour'), vol: ci(cols, 'bottle volume'), qty: ci(cols, 'quantity in bottles'), size: ci(cols, 'case size'),
    dwf: ci(cols, 'drinking window (from)'), dwt: ci(cols, 'drinking window (to)'), price: ci(cols, 'purchase price per case'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const desc = get(r, c.desc); const total = intOf(get(r, c.qty));
    if (!desc || !total) continue;
    const per = intOf(get(r, c.size));
    const cased = !!per && per > 1;
    const perCase = numOf(get(r, c.price));
    out.push(mkWine({
      producer: trimPlaceTail(desc, get(r, c.region), get(r, c.country)), vintage: yr(get(r, c.vint)), region: get(r, c.region) || null, country: get(r, c.country) || null,
      colour: colourOf(get(r, c.colour)), bottleSizeMl: volToMl(get(r, c.vol)), totalBottles: total,
      packaging: cased ? 'owc' : 'loose', bottlesPerCase: cased ? per : null,
      cases: cased ? Math.floor(total / (per as number)) : null, looseBottles: cased ? total % (per as number) : null,
      drinkingWindowFrom: yr(get(r, c.dwf)), drinkingWindowTo: yr(get(r, c.dwt)),
      purchasePricePerBottle: perCase && per ? +(perCase / per).toFixed(2) : null,
    }));
  }
  return out.length ? out : null;
}

// Justerini & Brooks — personal cellar. Format ("12x75cl") + separate Cs.
// (full cases) and Btls. (loose) columns.
function parseJB(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['description', 'format', 'cs.', 'btls.']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    region: ci(cols, 'region'), vint: ci(cols, 'vint.', 'vintage'), desc: ci(cols, 'description'),
    format: ci(cols, 'format'), cs: ci(cols, 'cs.'), btls: ci(cols, 'btls.'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const desc = get(r, c.desc); if (!desc) continue;
    const pack = parsePack(get(r, c.format));
    const cs = intOf(get(r, c.cs)) ?? 0; const btls = intOf(get(r, c.btls)) ?? 0;
    const total = cs * pack.bottlesPerCase + btls;
    if (total < 1) continue;
    out.push(mkWine({
      producer: desc, vintage: yr(get(r, c.vint)), region: get(r, c.region) || null, bottleSizeMl: pack.bottleSizeMl,
      totalBottles: total, packaging: cs > 0 ? 'owc' : 'loose', bottlesPerCase: cs > 0 ? pack.bottlesPerCase : null,
      cases: cs > 0 ? cs : null, looseBottles: btls || null,
    }));
  }
  return out.length ? out : null;
}

// Lay & Wheeler — reserves/broking list. Quantity × Size, where Size is
// "Bottle" / "Case, N Bottles". Region+country in Heading, colour in Subheading.
function parseLayWheeler(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['wine name', 'size', 'on broking']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    heading: ci(cols, 'heading'), sub: ci(cols, 'subheading'), vint: ci(cols, 'vintage'), name: ci(cols, 'wine name'),
    qty: ci(cols, 'quantity'), size: ci(cols, 'size'), drink: ci(cols, 'drink dates'), pv: ci(cols, 'purchase value'), notes: ci(cols, 'notes'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const name0 = get(r, c.name); if (!name0) continue;
    const qty = intOf(get(r, c.qty)) ?? 1;
    const pack = parsePack(get(r, c.size));
    const cased = /case/.test(N(get(r, c.size))) || pack.bottlesPerCase > 1;
    const total = qty * pack.bottlesPerCase;
    if (total < 1) continue;
    const heading = get(r, c.heading);
    const [country, region] = heading.includes(' - ') ? heading.split(' - ').map((s) => s.trim())
      : COUNTRIES.has(N(heading)) ? [heading, null] : [null, heading || null];
    const pv = numOf(get(r, c.pv));
    out.push(mkWine({
      producer: stripLeadingVintage(name0), vintage: yr(get(r, c.vint)) || yr(name0), region: region || null, country: country || null,
      colour: colourOf(get(r, c.sub)), bottleSizeMl: pack.bottleSizeMl, totalBottles: total,
      packaging: cased ? 'owc' : 'loose', bottlesPerCase: cased ? pack.bottlesPerCase : null, cases: cased ? qty : null,
      drinkingWindowFrom: yr(get(r, c.drink)), drinkingWindowTo: yrTo(get(r, c.drink)),
      purchasePricePerBottle: pv && total ? +(pv / total).toFixed(2) : null, notes: get(r, c.notes) || null,
    }));
  }
  return out.length ? out : null;
}

// Corney & Barrow — "No bottles" is total bottles, "Pack size" is
// bottles-per-case; full multiples become OWC cases, a remainder is loose.
function parseCorneyBarrow(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['no bottles', 'pack size', 'account code']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    name: ci(cols, 'wine name'), vint: ci(cols, 'vintage display', 'vintage'), type: ci(cols, 'type'), size: ci(cols, 'bottle size'),
    bottles: ci(cols, 'no bottles'), pack: ci(cols, 'pack size'), country: ci(cols, 'country'), region: ci(cols, 'region'), sub: ci(cols, 'sub region'),
    price: ci(cols, 'purchase cost per case'), dwf: ci(cols, 'drink from'), dwt: ci(cols, 'drink to'), note: ci(cols, 'tasting note'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const name = get(r, c.name); const total = intOf(get(r, c.bottles));
    if (!name || !total) continue;
    const pk = intOf(get(r, c.pack)) ?? 1;
    const cases = pk > 1 ? Math.floor(total / pk) : 0;
    const loose = pk > 1 ? total % pk : total;
    const region = [get(r, c.sub), get(r, c.region)].filter(Boolean).join(', ');
    const perCase = numOf(get(r, c.price));
    out.push(mkWine({
      producer: stripReleaseNote(name), vintage: yr(get(r, c.vint)), region: region || null, country: get(r, c.country) || null,
      colour: colourOf(get(r, c.type)), bottleSizeMl: volToMl(get(r, c.size)), totalBottles: total,
      packaging: cases > 0 ? 'owc' : 'loose', bottlesPerCase: cases > 0 ? pk : null, cases: cases > 0 ? cases : null, looseBottles: loose || null,
      drinkingWindowFrom: yr(get(r, c.dwf)), drinkingWindowTo: yr(get(r, c.dwt)),
      purchasePricePerBottle: perCase && pk ? +(perCase / pk).toFixed(2) : null, notes: get(r, c.note) || null,
    }));
  }
  return out.length ? out : null;
}

// Cru World Wine — one row per storage item (one case). Case Size is
// bottles-per-case, so each row is a single OWC case of that many bottles. The
// pack is also echoed in the Product Name ("Muga Aro 2019 (3x75cl)").
function parseCru(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['cru id', 'product name', 'case size']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    name: ci(cols, 'product name'), vint: ci(cols, 'vintage'), caseSize: ci(cols, 'case size'), size: ci(cols, 'bottle size'),
    country: ci(cols, 'country'), region: ci(cols, 'region'), cost: ci(cols, 'cost (gbp)', 'cost (real)'), cur: ci(cols, 'currency'), dw: ci(cols, 'drinking window'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i];
    let name = get(r, c.name); if (!name) continue;
    // Drop a trailing pack suffix "(3x75cl)" and a trailing year (both are in
    // their own columns) so the name isn't doubled up.
    name = name.replace(/\s*\(\s*\d+\s*[x×][\d.]+\s*[a-z]+\s*\)\s*$/i, '').replace(/\s+(?:19|20)\d{2}\s*$/, '').trim();
    if (!name) continue;
    const per = intOf(get(r, c.caseSize)) ?? 1;
    const cased = per > 1;
    const dw = get(r, c.dw);
    const cost = numOf(get(r, c.cost));
    const cur = get(r, c.cur);
    out.push(mkWine({
      producer: name, vintage: yr(get(r, c.vint)), region: get(r, c.region) || null, country: get(r, c.country) || null,
      bottleSizeMl: volToMl(get(r, c.size)), totalBottles: per,
      packaging: cased ? 'owc' : 'loose', bottlesPerCase: cased ? per : null, cases: cased ? 1 : null, looseBottles: cased ? null : per,
      drinkingWindowFrom: yr(dw), drinkingWindowTo: yrTo(dw),
      purchasePricePerBottle: cost && per ? +(cost / per).toFixed(2) : null,
      currency: /^[a-z]{3}$/i.test(cur) ? cur.toUpperCase() : 'GBP',
    }));
  }
  return out.length ? out : null;
}

// Goedhuis (Private Reserves) — Cs (full cases) + Bt (loose bottles) + Size
// pack ("6x75cl"), with Ready/Drink By window and £ per case. Header sits below
// account title rows.
function parseGoedhuis(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['cs', 'bt', 'wine', 'drink by']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    cs: ci(cols, 'cs'), bt: ci(cols, 'bt'), vint: ci(cols, 'vintage'), wine: ci(cols, 'wine'),
    size: ci(cols, 'size'), price: ci(cols, '£ per cs'), ready: ci(cols, 'ready'), drink: ci(cols, 'drink by'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const wine = get(r, c.wine); if (!wine) continue;
    const pack = parsePack(get(r, c.size));
    const cs = intOf(get(r, c.cs)) ?? 0; const bt = intOf(get(r, c.bt)) ?? 0;
    const total = cs * pack.bottlesPerCase + bt;
    if (total < 1) continue;
    const perCase = numOf(get(r, c.price));
    out.push(mkWine({
      producer: wine, vintage: yr(get(r, c.vint)), bottleSizeMl: pack.bottleSizeMl, totalBottles: total,
      packaging: cs > 0 ? 'owc' : 'loose', bottlesPerCase: cs > 0 ? pack.bottlesPerCase : null, cases: cs > 0 ? cs : null, looseBottles: bt || null,
      drinkingWindowFrom: yr(get(r, c.ready)), drinkingWindowTo: yr(get(r, c.drink)),
      purchasePricePerBottle: perCase && pack.bottlesPerCase ? +(perCase / pack.bottlesPerCase).toFixed(2) : null,
    }));
  }
  return out.length ? out : null;
}

// London City Bond — stock report ("Rotation … Cases, Singles, TSingles") or
// "Product List". SPC = bottles per case, SS = bottle size in litres. The stock
// report's TSingles is the bottles held (Cases × SPC + Singles); a Product List
// has no holding columns, so one case of SPC is assumed. (Reading SPC as the
// holding under-counted 2-case lines: 683 of 901 bottles in the 2026-12-07
// test file.) A Brand that is only a region ("Bordeaux" / "Angelus") becomes
// the region, not part of the name.
const LCB_REGION_BRANDS = new Set(['bordeaux', 'burgundy', 'bourgogne', 'champagne', 'rhone', 'rhône', 'loire', 'alsace', 'port', 'sherry', 'madeira', 'tuscany', 'piedmont', 'rioja']);
function parseLCB(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['spc', 'ss', 'description', 'brand']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    brand: ci(cols, 'brand'), desc: ci(cols, 'description'), year: ci(cols, 'year'), spc: ci(cols, 'spc'), ss: ci(cols, 'ss'),
    cases: ci(cols, 'cases'), singles: ci(cols, 'singles'), tsingles: ci(cols, 'tsingles'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i];
    const brand = get(r, c.brand);
    const regionBrand = LCB_REGION_BRANDS.has(N(brand));
    const producer = (regionBrand ? get(r, c.desc) : [brand, get(r, c.desc)].filter(Boolean).join(' ')).trim();
    if (!producer) continue;
    const spc = intOf(get(r, c.spc)) ?? 1;
    const casesHeld = c.cases >= 0 ? intOf(get(r, c.cases)) : null;
    const singles = c.singles >= 0 ? intOf(get(r, c.singles)) : null;
    const held = c.tsingles >= 0 ? intOf(get(r, c.tsingles)) : null;
    const total = held ?? (casesHeld != null || singles != null ? (casesHeld ?? 0) * spc + (singles ?? 0) : spc);
    if (!total || total < 1) continue;
    const litres = numOf(get(r, c.ss));
    const ml = litres ? Math.round(litres * 1000) : 750;
    const bottleSizeMl = ml >= 50 && ml <= 30000 ? ml : 750;
    const cased = spc > 1 && total >= spc;
    const fullCases = cased ? Math.floor(total / spc) : 0;
    out.push(mkWine({
      producer, vintage: yr(get(r, c.year)), bottleSizeMl, totalBottles: total, region: regionBrand ? brand : null,
      packaging: cased ? 'owc' : 'loose', bottlesPerCase: cased ? spc : null, cases: cased ? fullCases : null,
      looseBottles: cased ? total - fullCases * spc : total,
    }));
  }
  return out.length ? out : null;
}

// Fine & Rare Wines — Producer and Product given separately (Product carries a
// vintage prefix). Qty = number of cases, Case size = bottles-per-case, so
// total = Qty × Case size. Bottle size in cl; Customer cost is per case.
function parseFRW(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['producer', 'product', 'case size']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    qty: ci(cols, 'qty'), producer: ci(cols, 'producer'), product: ci(cols, 'product'), colour: ci(cols, 'colour'),
    vint: ci(cols, 'vintage'), size: ci(cols, 'bottle size (cl)', 'bottle size'), caseSize: ci(cols, 'case size'), cost: ci(cols, 'customer cost'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const producer = get(r, c.producer); const product = get(r, c.product);
    if (!producer && !product) continue;
    const caseSize = intOf(get(r, c.caseSize)) ?? 1;
    const qty = intOf(get(r, c.qty)) ?? 1; // number of cases
    const total = qty * caseSize;
    if (total < 1) continue;
    const cl = numOf(get(r, c.size));
    const ml = cl ? Math.round(cl * 10) : 750;
    const cased = caseSize > 1;
    const perCase = numOf(get(r, c.cost));
    out.push(mkWine({
      producer: producer || null, wineName: stripLeadingVintage(product) || null, vintage: yr(get(r, c.vint)) || yr(product),
      colour: colourOf(get(r, c.colour)), bottleSizeMl: ml >= 50 && ml <= 30000 ? ml : 750, totalBottles: total,
      packaging: cased ? 'owc' : 'loose', bottlesPerCase: cased ? caseSize : null, cases: cased ? qty : null, looseBottles: cased ? null : total,
      purchasePricePerBottle: perCase && caseSize ? +(perCase / caseSize).toFixed(2) : null,
    }));
  }
  return out.length ? out : null;
}

// Nexus — very rich. Total Bottles is given directly, plus Full Cases / Loose
// Bottles / Case Pack Size and separate Producer + Wine Name.
function parseNexus(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['wine producer', 'total bottles', 'case pack size']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    producer: ci(cols, 'wine producer'), name: ci(cols, 'wine name'), type: ci(cols, 'wine type'), vint: ci(cols, 'product vintage'),
    pack: ci(cols, 'case pack size'), size: ci(cols, 'bottle size (cl)'), fullCases: ci(cols, 'full cases'), loose: ci(cols, 'loose bottles'), total: ci(cols, 'total bottles'),
    country: ci(cols, 'wine country'), region: ci(cols, 'wine region'), sub: ci(cols, 'wine sub region'), price: ci(cols, 'case price gbp'), ds: ci(cols, 'drink start'), de: ci(cols, 'drink end'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const producer = get(r, c.producer); const name = get(r, c.name);
    if (!producer && !name) continue;
    const total = intOf(get(r, c.total)); if (!total) continue;
    const pack = intOf(get(r, c.pack)) ?? 1;
    const fullCases = intOf(get(r, c.fullCases)) ?? 0;
    const loose = intOf(get(r, c.loose)) ?? 0;
    const cl = numOf(get(r, c.size)); const ml = cl ? Math.round(cl * 10) : 750;
    const region = [get(r, c.sub), get(r, c.region)].filter(Boolean).join(', ');
    const perCase = numOf(get(r, c.price));
    const cased = fullCases > 0 && pack > 1;
    out.push(mkWine({
      producer: producer || null, wineName: name || null, vintage: yr(get(r, c.vint)), colour: colourOf(get(r, c.type)),
      region: region || null, country: get(r, c.country) || null, bottleSizeMl: ml >= 50 && ml <= 30000 ? ml : 750, totalBottles: total,
      packaging: cased ? 'owc' : 'loose', bottlesPerCase: cased ? pack : null, cases: cased ? fullCases : null, looseBottles: loose || null,
      drinkingWindowFrom: yr(get(r, c.ds)), drinkingWindowTo: yr(get(r, c.de)), purchasePricePerBottle: perCase && pack ? +(perCase / pack).toFixed(2) : null,
    }));
  }
  return out.length ? out : null;
}

// Wine Bourse — Number of Cases + Number of Singles + Case Size; bottle size in
// ml (or cl if small). Description is the full name.
function parseWineBourse(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['wine description', 'case size', 'number of cases', 'number of singles']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    desc: ci(cols, 'wine description'), vint: ci(cols, 'vintage'), colour: ci(cols, 'colour'), size: ci(cols, 'bottle size'),
    caseSize: ci(cols, 'case size'), cases: ci(cols, 'number of cases'), singles: ci(cols, 'number of singles'), price: ci(cols, 'price per case'), region: ci(cols, 'region'),
  };
  const out: CellarImportWine[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i]; const desc = get(r, c.desc); if (!desc) continue;
    const caseSize = intOf(get(r, c.caseSize)) ?? 1;
    const nCases = intOf(get(r, c.cases)) ?? 0;
    const singles = intOf(get(r, c.singles)) ?? 0;
    const total = nCases * caseSize + singles;
    if (total < 1) continue;
    const bs = numOf(get(r, c.size)); const ml = bs ? (bs < 100 ? Math.round(bs * 10) : Math.round(bs)) : 750;
    const cased = nCases > 0 && caseSize > 1;
    const perCase = numOf(get(r, c.price));
    out.push(mkWine({
      producer: desc, vintage: yr(get(r, c.vint)), colour: colourOf(get(r, c.colour)), region: get(r, c.region) || null,
      bottleSizeMl: ml >= 50 && ml <= 30000 ? ml : 750, totalBottles: total,
      packaging: cased ? 'owc' : 'loose', bottlesPerCase: cased ? caseSize : null, cases: cased ? nCases : null, looseBottles: singles || null,
      purchasePricePerBottle: perCase && caseSize ? +(perCase / caseSize).toFixed(2) : null,
    }));
  }
  return out.length ? out : null;
}

// The first column whose header contains any of `parts` — for exports whose
// header wording has drifted between versions.
function ciLike(cols: Cols, ...parts: string[]): number {
  for (const [name, i] of Object.entries(cols)) if (parts.some((p) => name.includes(p))) return i;
  return -1;
}
// A vintage cell, with non-vintage as "NV" (CellarTracker writes NV as 1001,
// Vivino as "N.V." or "U.V.").
function vintageOf(s: string): string | null {
  if (/^\s*1001\s*$/.test(s) || /\b[nu]\.?\s?v\.?(?:\s|$)/i.test(s)) return 'NV';
  return yr(s);
}
// Wines repeated in a list (one row per bottle) become one holding.
function sumRepeats(wines: { key: string; wine: CellarImportWine }[]): CellarImportWine[] {
  const byKey = new Map<string, CellarImportWine>();
  for (const { key, wine } of wines) {
    const prev = byKey.get(key);
    if (!prev) byKey.set(key, wine);
    else { prev.totalBottles += wine.totalBottles; prev.looseBottles = prev.totalBottles; }
  }
  return Array.from(byKey.values());
}

// CellarTracker — the CSV from "My Cellar" → Export. The Wines view gives one
// row per wine with its bottle count; the Bottles view one row per bottle, so
// repeated rows of a wine (iWine) and size are added up. Price is what the
// owner paid, Value (or Valuation) CellarTracker's valuation. Column names are
// matched loosely: they differ a little between views and over the years.
function parseCellarTracker(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['iwine', 'vintage', 'wine', 'producer']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    id: ci(cols, 'iwine'), wine: ci(cols, 'wine'), producer: ci(cols, 'producer'), vint: ci(cols, 'vintage'),
    qty: ci(cols, 'quantity', 'totalquantity', 'qty'), size: ci(cols, 'size', 'bottlesize'), colour: ci(cols, 'color', 'colour'), type: ci(cols, 'type'),
    country: ci(cols, 'country'), region: ci(cols, 'region'), sub: ci(cols, 'subregion'), app: ci(cols, 'appellation'),
    from: ciLike(cols, 'beginconsume', 'drink from'), to: ciLike(cols, 'endconsume', 'drink to'),
    price: ci(cols, 'price', 'nativeprice'), value: ci(cols, 'value'), valuation: ci(cols, 'valuation'), cur: ci(cols, 'currency'),
  };
  const out: { key: string; wine: CellarImportWine }[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i];
    const producer = get(r, c.producer); const full = get(r, c.wine);
    if (!producer && !full) continue;
    // No count column (the Bottles view): each row is one bottle.
    const total = c.qty >= 0 ? intOf(get(r, c.qty)) ?? 0 : 1;
    if (total < 1) continue;
    const region = Array.from(new Set([get(r, c.app), get(r, c.sub), get(r, c.region)].filter(Boolean))).join(', ');
    const cur = get(r, c.cur);
    const size = volToMl(get(r, c.size));
    out.push({
      key: `${get(r, c.id) || full}|${size}`,
      wine: mkWine({
        // "Wine" is the full name, usually starting with the producer.
        producer: producer || full, wineName: cuveeName(producer || full, full), vintage: vintageOf(get(r, c.vint)),
        region: region || null, country: get(r, c.country) || null, colour: colourOf(`${get(r, c.colour)} ${get(r, c.type)}`),
        bottleSizeMl: size, totalBottles: total, looseBottles: total,
        drinkingWindowFrom: yr(get(r, c.from)), drinkingWindowTo: yr(get(r, c.to)),
        // Value is empty or 0 in some views, where Valuation carries it.
        purchasePricePerBottle: numOf(get(r, c.price)) || null, marketPricePerBottle: numOf(get(r, c.value)) || numOf(get(r, c.valuation)) || null,
        currency: /^[a-z]{3}$/i.test(cur) ? cur.toUpperCase() : null,
      }),
    });
  }
  return out.length ? sumRepeats(out) : null;
}

// Vivino — cellar.csv from "Export your data". One row per wine with its count
// in a "cellar count" column. Vivino has renamed headers over the years, so the
// count is matched loosely. A file with no count is the full wine list — every
// wine ever scanned, not bottles owned — so it's turned away, not imported.
const VIVINO_FULL_LIST = "That's Vivino's full wine list, which holds every wine you've scanned rather than the bottles you own. Please choose cellar.csv from the same Vivino export instead.";

function parseVivinoCellar(rows: string[][]): CellarImportWine[] | null {
  const h = headerMatch(rows, ['winery', 'wine name', 'vintage']);
  if (!h) return null;
  const { idx, cols } = h;
  const c = {
    winery: ci(cols, 'winery'), name: ci(cols, 'wine name'), vint: ci(cols, 'vintage'), region: ci(cols, 'region'),
    country: ci(cols, 'country'), type: ci(cols, 'wine type'), count: ciLike(cols, 'cellar count', 'quantity', 'bottles'),
    window: ciLike(cols, 'drinking window'),
  };
  if (c.count < 0) throw new Error(VIVINO_FULL_LIST);
  const out: { key: string; wine: CellarImportWine }[] = [];
  for (let i = idx + 1; i < rows.length; i++) {
    const r = rows[i];
    const winery = get(r, c.winery); const name = get(r, c.name);
    const total = intOf(get(r, c.count)) ?? 0;
    if ((!winery && !name) || total < 1) continue;
    const vintage = vintageOf(get(r, c.vint));
    const dw = get(r, c.window);
    out.push({
      key: `${winery}|${name}|${vintage ?? ''}`,
      wine: mkWine({
        producer: winery || name, wineName: cuveeName(winery || name, name), vintage,
        region: get(r, c.region) || null, country: get(r, c.country) || null, colour: colourOf(get(r, c.type)),
        totalBottles: total, looseBottles: total, drinkingWindowFrom: yr(dw), drinkingWindowTo: yrTo(dw), currency: null,
      }),
    });
  }
  return out.length ? sumRepeats(out) : null;
}

const PROFILES: { source: string; parse: (rows: string[][]) => CellarImportWine[] | null }[] = [
  { source: 'Justerini & Brooks', parse: parseJB },
  { source: 'Berry Bros & Rudd', parse: parseBerryBros },
  { source: 'Lay & Wheeler', parse: parseLayWheeler },
  { source: 'Corney & Barrow', parse: parseCorneyBarrow },
  { source: 'Cru World Wine', parse: parseCru },
  { source: 'Goedhuis (Private Reserves)', parse: parseGoedhuis },
  { source: 'London City Bond', parse: parseLCB },
  { source: 'Fine & Rare Wines', parse: parseFRW },
  { source: 'Nexus', parse: parseNexus },
  { source: 'Wine Bourse', parse: parseWineBourse },
  { source: 'CellarTracker', parse: parseCellarTracker },
  { source: 'Vivino', parse: parseVivinoCellar },
];

// Try every known-merchant profile against a sheet. Returns the matched source
// + wines, or null to signal "unknown — hand it to Claude".
// True when the sheet's header names how many bottles/cases each line holds.
// Without one (e.g. a London City Bond Product List) the import assumes one
// case of each wine, and the user is told first (owner, 2026-12-07).
export function hasQuantityColumn(rows: string[][]): boolean {
  const q = /\b(qty|quantity|bottles|btls|cases|cs|singles|tsingles|units|count)\b/;
  // Only the header row (the first with 4+ filled cells) — a wine such as
  // "Léoville Las Cases" further down must not count as a "cases" column.
  const header = rows.slice(0, 25).find((r) => r.filter((c) => N(c)).length >= 4) ?? [];
  return header.some((c) => q.test(N(c)));
}

export function parseKnownSource(rows: string[][]): { source: string; wines: CellarImportWine[] } | null {
  for (const p of PROFILES) {
    const wines = p.parse(rows);
    if (wines && wines.length) return { source: p.source, wines };
  }
  return null;
}
