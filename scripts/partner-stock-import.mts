// Turn a Vinster Partner's stock list (CSV) into SQL that replaces that
// partner's stock in merchant_stock (migration 162).
//
//   node --experimental-strip-types scripts/partner-stock-import.mts <merchant-id> <stock.csv> [out.sql]
//
// Then paste the SQL into the Supabase SQL editor (or run it with
// `supabase db query`). Columns are found by their heading, in any order:
//   producer        (optional)  Producer, Domaine, Château, Estate
//   wine            (required)  Wine, Wine Name, Name, Description
//   vintage         (optional)  Vintage, Year — blank means NV
//   size            (optional)  Size, Bottle Size, Format — 75cl, 150cl, 1.5L, 750ml, Magnum
//   price           (optional)  Price, Price per Bottle, RRP — per bottle, inc VAT
//   url             (required)  URL, Link, Product URL, Product Page
//   in stock        (optional)  In Stock, Available, Stock — "no"/"0"/"false" = not in stock

import { readFileSync, writeFileSync } from 'node:fs';
import { wineTokens } from '../src/utils/docWineMatch.ts';

const [merchantId, csvPath, outPath = 'partner-stock.sql'] = process.argv.slice(2);
if (!/^[0-9a-f-]{36}$/i.test(merchantId ?? '') || !csvPath) {
  console.error('Usage: node --experimental-strip-types scripts/partner-stock-import.mts <merchant-id> <stock.csv> [out.sql]');
  process.exit(1);
}

function parseCsv(text: string): string[][] {
  const rows: string[][] = [];
  let row: string[] = [], cell = '', quoted = false;
  for (let i = 0; i < text.length; i++) {
    const ch = text[i];
    if (quoted) {
      if (ch === '"' && text[i + 1] === '"') { cell += '"'; i++; }
      else if (ch === '"') quoted = false;
      else cell += ch;
    } else if (ch === '"') quoted = true;
    else if (ch === ',') { row.push(cell); cell = ''; }
    else if (ch === '\n' || ch === '\r') {
      if (ch === '\r' && text[i + 1] === '\n') i++;
      row.push(cell); cell = '';
      if (row.some((c) => c.trim())) rows.push(row);
      row = [];
    } else cell += ch;
  }
  row.push(cell);
  if (row.some((c) => c.trim())) rows.push(row);
  return rows;
}

const HEADINGS: Record<string, RegExp> = {
  producer: /^(producer|domaine|chateau|château|estate|winery)$/i,
  wine: /^(wine|wine name|name|description|product|product name)$/i,
  vintage: /^(vintage|year)$/i,
  size: /^(size|bottle size|format|volume)$/i,
  price: /^(price|price per bottle|bottle price|rrp|price \(inc vat\)|retail price)$/i,
  url: /^(url|link|product url|product link|product page|web link)$/i,
  stock: /^(in stock|available|availability|stock)$/i,
};

function sizeMl(raw: string): number {
  const t = raw.trim().toLowerCase();
  if (!t) return 750;
  if (/magnum/.test(t)) return 1500;
  if (/half/.test(t)) return 375;
  const n = parseFloat(t.replace(',', '.'));
  if (!Number.isFinite(n)) return 750;
  if (/ml/.test(t)) return Math.round(n);
  if (/cl/.test(t)) return Math.round(n * 10);
  if (/l/.test(t)) return Math.round(n * 1000);
  return n < 20 ? Math.round(n * 1000) : n < 200 ? Math.round(n * 10) : Math.round(n);
}

const sq = (v: string | null) => (v == null ? 'null' : `'${v.replace(/'/g, "''")}'`);

const rows = parseCsv(readFileSync(csvPath, 'utf8').replace(/^﻿/, ''));
const header = rows.shift() ?? [];
const col: Record<string, number> = {};
header.forEach((h, i) => {
  for (const [key, re] of Object.entries(HEADINGS)) if (col[key] == null && re.test(h.trim())) col[key] = i;
});
if (col.wine == null || col.url == null) {
  console.error(`Couldn't find the Wine and URL columns. Headings found: ${header.join(' | ')}`);
  process.exit(1);
}

const values: string[] = [];
let skipped = 0;
for (const r of rows) {
  const get = (k: string) => (col[k] != null ? (r[col[k]] ?? '').trim() : '');
  const wine = get('wine');
  const url = get('url');
  if (!wine || !/^https?:\/\//i.test(url)) { skipped++; continue; }
  const producer = get('producer') || null;
  const vintage = get('vintage').match(/\b(?:19|20)\d{2}\b/)?.[0] ?? (wine.match(/\b(?:19|20)\d{2}\b/)?.[0] ?? 'NV');
  const price = parseFloat(get('price').replace(/[£,\s]/g, ''));
  const inStock = !/^(no|0|false|out of stock|sold out)$/i.test(get('stock'));
  const tokens = wineTokens(producer, wine);
  if (!tokens.length) { skipped++; continue; }
  values.push(`(${sq(merchantId)}, ${sq(producer)}, ${sq(wine)}, ${sq(vintage)}, ${sizeMl(get('size'))}, ${Number.isFinite(price) ? price.toFixed(2) : 'null'}, ${sq(url)}, array[${tokens.map(sq).join(',')}]::text[], ${inStock})`);
}

const sql = `-- Partner stock for ${merchantId}: ${values.length} wines (${skipped} lines skipped)
begin;
delete from merchant_stock where merchant_id = ${sq(merchantId)};
insert into merchant_stock (merchant_id, producer, wine_name, vintage, bottle_size_ml, price, product_url, tokens, in_stock) values
${values.join(',\n')};
commit;
`;
if (!values.length) { console.error('No usable lines found.'); process.exit(1); }
writeFileSync(outPath, sql);
console.log(`Wrote ${outPath}: ${values.length} wines, ${skipped} lines skipped.`);
