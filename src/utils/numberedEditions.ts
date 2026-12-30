// Numbered non-vintage editions in manual search (owner, 2026-12-30).
//
// Pierre Paillard numbers Les Parcelles and Les Terres Roses with a Roman
// numeral (XIX = the 2019 base) instead of a vintage. The vintage box only
// takes a year or NV, and the catalogue files each cuvée once, so a typed
// "Paillard Parcelles XIX" or "Parcelles NV" found nothing useful. When a
// search names one of these cuvées, the typeahead lists every edition to pick
// from instead; the numeral then rides in the wine name, where Wine Intel
// reads the base year (supabase/functions/_shared/nvEdition.ts).
//
// HARD RULE (never fabricate): only editions confirmed on the web are listed
// (2026-12-30: Les Parcelles XIII–XXII — Nick's, Gault&Millau, Skurnik;
// Les Terres Roses XVII–XX — Gault&Millau, Flatiron, Skurnik). Add a new
// edition here once it is on sale.

import type { WineSearchResult } from '../api/label';

const ROMAN = ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX'];
const toRoman = (n: number) => 'X'.repeat(Math.floor(n / 10)) + ROMAN[n % 10];

interface EditionLine {
  producer: string;
  // Which typed words point at this cuvée (after the producer matched).
  cuvee: RegExp;
  first: number; // first and latest confirmed edition (2000 + n = base year)
  latest: number;
  name: (numeral: string) => string;
  region: string;
  colour: string;
  grape: string | null;
}

const LINES: EditionLine[] = [
  {
    producer: 'Pierre Paillard',
    cuvee: /\bparc/,
    first: 13,
    latest: 22,
    name: (r) => `Les Parcelles ${r} Bouzy Grand Cru Extra Brut`,
    region: 'Bouzy Grand Cru, Montagne de Reims, Champagne, France',
    colour: 'white',
    grape: 'Pinot Noir, Chardonnay',
  },
  {
    producer: 'Pierre Paillard',
    cuvee: /\bterres?\b|\broses?\b/,
    first: 17,
    latest: 20,
    name: (r) => `Les Terres Roses ${r} Bouzy Grand Cru Rosé Extra Brut`,
    region: 'Bouzy Grand Cru, Montagne de Reims, Champagne, France',
    colour: 'rosé',
    grape: 'Chardonnay, Pinot Noir',
  },
];

const ROMAN_TOKEN = /^(?=[ivxl]{2,6}$)(xc|xl|l?x{0,3})(ix|iv|v?i{0,3})$/;

function romanValue(t: string): number | null {
  if (!ROMAN_TOKEN.test(t)) return null;
  const v: Record<string, number> = { i: 1, v: 5, x: 10, l: 50 };
  let n = 0;
  for (let i = 0; i < t.length; i++) {
    const a = v[t[i]], b = v[t[i + 1]] ?? 0;
    n += a < b ? -a : a;
  }
  return n;
}

// Every confirmed edition of the cuvée the query names, newest first; the
// edition typed (if any) goes to the top. Null when the query isn't one of
// these cuvées, so the normal catalogue search runs.
export function numberedEditionResults(query: string): WineSearchResult[] | null {
  const q = query.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
  // "Paillard" alone could be Bruno Paillard, a different house.
  if (!/\bpaillard\b/.test(q) || /\bbruno\b/.test(q)) return null;
  const tokens = q.split(/[^a-z]+/).filter(Boolean);
  // A typed year is read as the base year ("Parcelles 2019" → XIX first).
  const year = Number(query.match(/\b20\d{2}\b/)?.[0] ?? NaN);
  const typed = tokens.map(romanValue).find((n) => n != null) ?? (Number.isFinite(year) ? year - 2000 : null);
  let lines = LINES.filter((l) => l.cuvee.test(q));
  // A bare numeral ("Pierre Paillard XIX") — every line that has that edition.
  if (!lines.length && typed != null) lines = LINES.filter((l) => typed >= l.first && typed <= l.latest);
  if (!lines.length) return null;
  const out: WineSearchResult[] = [];
  for (const l of lines) {
    for (let n = l.latest; n >= l.first; n--) {
      out.push({
        producer: l.producer,
        wineName: l.name(toRoman(n)),
        region: l.region,
        style: 'Sparkling',
        colour: l.colour,
        grape: l.grape,
        // Always NV: the numeral in the name carries the base year.
        vintage: 'NV',
      });
    }
  }
  if (typed != null) {
    const hit = (r: WineSearchResult) => new RegExp(`\\s${toRoman(typed)}\\s`).test(` ${r.wineName} `);
    out.sort((a, b) => Number(hit(b)) - Number(hit(a)));
  }
  return out;
}
