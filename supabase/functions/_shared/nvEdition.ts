// Numbered Champagne releases (owner request 2026-12-11).
//
// Some houses number their non-vintage releases, and for a few the number
// fixes the BASE VINTAGE by a known rule (Pierre Paillard Les Parcelles XIV =
// base 2014; Krug Grande Cuvée 169ème Édition = base 2013). Others mark a later
// release of a real vintage (Dom Pérignon P2 / P3), or a blend of named
// vintages (Laurent-Perrier Grand Siècle Itération). A label can also simply
// state "Base 21".
//
// HARD RULE (never fabricate): a base year is only ever worked out for a house
// whose rule below was confirmed on the web (two or more edition → base
// examples each, 2026-12-11), or read straight off the label ("Base 2017").
// Any other edition number is left alone. Pure string work — no lookups — so
// it adds no time to a scan.

// 'harvest': a numbered single-harvest release (Pertois-Lebrun No.16 = the 2016
// harvest) — a real vintage, not an NV base, so no baseVintage (bug sweep 2026-12-11).
export type EditionKind = 'base' | 'plenitude' | 'blend' | 'solera' | 'harvest';

export interface EditionInfo {
  kind: EditionKind;
  edition: string;            // as it reads on the label: "XIV", "169ème Édition", "P2", "Itération N°26", "Base 2021"
  baseVintage: number | null; // base year (kind 'base' only)
  blendVintages: string | null; // "2012, 2008 and 2007" (kind 'blend' only)
  catalogWineName: string | null; // the catalogue's name for the wine itself, when editions share one row
  harvestVintage?: number | null; // the harvest year (kind 'harvest' only) — its own vintage-facts record
  note: string;               // one line for the card
  promptLine: string;         // for the Wine Intel request
}

const norm = (s: string) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();

function roman(s: string): number | null {
  const v: Record<string, number> = { i: 1, v: 5, x: 10, l: 50, c: 100 };
  const t = s.toLowerCase();
  if (!/^[ivxlc]+$/.test(t)) return null;
  let n = 0;
  for (let i = 0; i < t.length; i++) {
    const a = v[t[i]], b = v[t[i + 1]] ?? 0;
    n += a < b ? -a : a;
  }
  return n;
}

// A plausible base year: not before 1990, not after this year.
function okYear(y: number): number | null {
  return Number.isInteger(y) && y >= 1990 && y <= new Date().getFullYear() ? y : null;
}

function base(edition: string, year: number, how: string, catalogWineName: string | null = null): EditionInfo {
  return {
    kind: 'base', edition, baseVintage: year, blendVintages: null, catalogWineName,
    note: `${edition}: a non-vintage blend built on the ${year} harvest, with reserve wines${how ? ` (${how})` : ''}.`,
    promptLine: `\n- Edition: ${edition} — a numbered non-vintage release built on the ${year} harvest plus reserve wines. Write the tasting notes, drinking window, critic scores and value for THIS edition, treating ${year} as its base year, and mention the ${year} base in the tasting notes. Do not describe it as a generic, undated NV.`,
  };
}

interface Rule {
  producer: RegExp;
  match: (wine: string, rawWine: string, vintage: string | null) => EditionInfo | null;
}

const LP_ITERATIONS: Record<number, string> = {
  24: '2007, 2006 and 2004',
  25: '2008, 2007 and 2006',
  26: '2012, 2008 and 2007',
};

const BOLLINGER_VILLAGES: Record<string, string> = { vz: 'Verzenay', tx: 'Tauxières', ayc: 'Aÿ' };

function solera(name: string, since: number): EditionInfo {
  return {
    kind: 'solera', edition: 'Solera', baseVintage: null, blendVintages: null, catalogWineName: null,
    note: `${name}: a solera (perpetual reserve) begun in ${since}, so no single base year; the back label gives the disgorgement date.`,
    promptLine: `\n- Edition: ${name} is a solera (perpetual reserve) begun in ${since} — there is NO single base year. Never state or imply a base year for it; describe it as a solera, and you may mention the disgorgement date if known.`,
  };
}

const SELOSSE_LIEUX_DITS: [RegExp, string][] = [
  [/les carelles/, 'Les Carelles'], [/chemin de chalons/, 'Chemin de Châlons'], [/les chantereines/, 'Les Chantereines'],
  [/sous le mont/, 'Sous le Mont'], [/la cote faron/, 'La Côte Faron'], [/le bout du clos/, 'Le Bout du Clos'],
];

const RULES: Rule[] = [
  // Georges Remy (Bouzy) Les Quatre Terroirs / Les Vaudayants "No.22": base = 2000 + N
  // (No.21 → 2021, No.22 → 2022; SIP Champagnes product pages).
  {
    producer: /georges remy/,
    match: (w) => {
      const m = w.match(/\bn[o°]\.?\s?(\d{2})\b/);
      const y = m ? okYear(2000 + Number(m[1])) : null;
      return y ? base(`No.${m![1]}`, y, '') : null;
    },
  },
  // Pertois-Lebrun (Cramant) lieux-dits "No. 16": the 2016 harvest — a single-harvest
  // release (No.16 → 2016, No.12 → 2012; SIP Champagnes).
  {
    producer: /pertois[- ]lebrun/,
    match: (w) => {
      const m = w.match(/\bn[o°]\.?\s?(\d{2})\b/);
      const y = m ? okYear(2000 + Number(m[1])) : null;
      if (!y) return null;
      // Single harvest, not an NV base: kind 'harvest', no baseVintage, so the
      // card shows the real vintage rather than "NV · Base".
      const info: EditionInfo = { ...base(`No.${m![1]}`, y, ''), kind: 'harvest', baseVintage: null, harvestVintage: y };
      info.note = `No.${m![1]}: wine from the ${y} harvest (Pertois-Lebrun number their lieu-dit releases by harvest).`;
      info.promptLine = `\n- Edition: No.${m![1]} — Pertois-Lebrun's release from the ${y} harvest. Treat ${y} as its vintage for character, drinking window and scores, and mention it in the tasting notes.`;
      return info;
    },
  },
  // Cédric Bouchard Roses de Jeanne: label codes "VV/R23", "UR/R21", "HL/R21" =
  // cuvée initials + R(écolte) + harvest year. Every cuvée is a single harvest with
  // no reserve wine, so R23 is the 2023 vintage (Zafferano VV/R23, Leon & Son VV/R24,
  // Astor UR/R21; owner-approved 2026-12-16).
  {
    producer: /roses de jeanne|cedric bouchard/,
    match: (w) => {
      const m = w.match(/\b([a-z]{2})\s*\/\s*r\s?(\d{2})\b/);
      const y = m ? okYear(2000 + Number(m[2])) : null;
      if (!y) return null;
      const code = `${m![1].toUpperCase()}/R${m![2]}`;
      const info: EditionInfo = { ...base(code, y, ''), kind: 'harvest', baseVintage: null, harvestVintage: y };
      info.note = `${code}: wine from the ${y} harvest (Roses de Jeanne mark each single-harvest release with R + the year).`;
      info.promptLine = `\n- Edition: ${code} — Roses de Jeanne's single-harvest release from ${y} (no reserve wines). Treat ${y} as its vintage for character, drinking window and scores, and mention it in the tasting notes.`;
      return info;
    },
  },
  // Goutorbe-Bouillot Rétrospective "80-16": a perpetual reserve begun in 19/20AA whose
  // youngest wine is 20YY ("the youngest vintage being the last two numbers"; SIP).
  {
    producer: /goutorbe[- ]bouillot/,
    match: (w) => {
      const m = w.match(/\b(\d{2})\s?-\s?(\d{2})\b/);
      if (!m || !/retrospective/.test(w)) return null;
      const start = Number(m[1]) >= 50 ? 1900 + Number(m[1]) : 2000 + Number(m[1]);
      const young = okYear(2000 + Number(m[2]));
      if (!young) return null;
      return {
        kind: 'solera', edition: `${m[1]}-${m[2]}`, baseVintage: null, blendVintages: null, catalogWineName: null,
        note: `Rétrospective ${m[1]}-${m[2]}: a perpetual reserve begun in ${start}, its youngest wine from ${young}.`,
        promptLine: `\n- Edition: Rétrospective ${m[1]}-${m[2]} — a perpetual reserve begun in ${start} whose youngest wine is from ${young}. There is no single base year; describe it as a perpetual reserve spanning ${start}–${young}.`,
      };
    },
  },
  // Lanson Le Black Création NNN: blends counted since the house's founding in
  // 1760, so base = 1760 + N (257 → 2017, 258 → 2018).
  {
    producer: /^lanson\b/,
    match: (w) => {
      const m = w.match(/creation\s*(?:n[o°]\.?\s*)?(2[5-9]\d)\b/);
      const n = m ? Number(m[1]) : NaN;
      const y = Number.isFinite(n) ? okYear(1760 + n) : null;
      return y ? base(`Création ${n}`, y, '') : null;
    },
  },
  // Charles Dufour Bulles de Comptoir #N: base = 2009 + N (#9 → 2018, #11 → 2020).
  {
    producer: /charles dufour/,
    match: (w) => {
      const m = w.match(/bulles de comptoir\s*(?:#|n[o°]\.?\s*)?\s*(\d{1,2})\b/);
      const y = m ? okYear(2009 + Number(m[1])) : null;
      return y ? base(`#${m![1]}`, y, '') : null;
    },
  },
  // Henriot Cuve 38 Édition N (Blanc de Blancs magnum, a perpetual reserve since
  // 1990): base = 2006 + N (1st → 2007, 6th → 2012).
  {
    producer: /henriot/,
    match: (w) => {
      if (!/cuve\s*38/.test(w)) return null;
      const m = w.replace(/cuve\s*38/, ' ').match(/(?:edition\s*(?:n[o°]\.?\s*)?(\d{1,2})|(\d{1,2})\s*(?:e|eme|th|st|nd|rd)?\s*edition)\b/);
      const n = m ? Number(m[1] ?? m[2]) : NaN;
      const y = Number.isFinite(n) ? okYear(2006 + n) : null;
      return y ? base(`Édition ${n}`, y, 'from a perpetual reserve begun in 1990') : null;
    },
  },
  // Charles Heidsieck Brut Réserve "Mis en cave YYYY" (older labels): the year it
  // went into the cellar; the main harvest is the year before (2017 → 2016).
  {
    producer: /charles heidsieck/,
    match: (w) => {
      const m = w.match(/mis en cave\s*(?:en\s*)?((?:19|20)\d{2})\b/);
      const y = m ? okYear(Number(m[1]) - 1) : null;
      return y ? base(`Mis en Cave ${m![1]}`, y, `cellared in ${m![1]}`) : null;
    },
  },
  // Vouette & Sorbée Fidèle Rxx: base = 20xx (R18 → 2018, R20 → 2020).
  {
    producer: /vouette/,
    match: (w) => {
      const m = w.match(/\br\s?(\d{2})\b/);
      const y = m ? okYear(2000 + Number(m[1])) : null;
      return y ? base(`R${m![1]}`, y, '') : null;
    },
  },
  // Jacques Selosse: Substance (solera since 1986) and the six Lieux-dits
  // (soleras since 2003) have no base year — keep Wine Intel from inventing one.
  {
    producer: /selosse/,
    match: (w) => {
      if (/substance/.test(w)) return solera('Substance', 1986);
      const ld = SELOSSE_LIEUX_DITS.find(([re]) => re.test(w));
      return ld ? solera(ld[1], 2003) : null;
    },
  },
  // Pierre Paillard Les Parcelles: Roman numeral = base year (XVII = 2017, XVIII = 2018).
  {
    producer: /pierre paillard/,
    match: (w, raw) => {
      // The numeral can sit anywhere after "Parcelles" ("Les Parcelles Extra
      // Brut XVIII"); only well-formed numerals count, so "Cru" never does.
      const after = raw.match(/\bparcelles\b(.*)$/i)?.[1] ?? '';
      const tok = after.split(/[^A-Za-z]+/).find((t) => /^(?=[ivxlc]{2,7}$)c{0,3}(xc|xl|l?x{0,3})(ix|iv|v?i{0,3})$/i.test(t));
      const n = tok ? roman(tok) : null;
      const y = n != null ? okYear(2000 + n) : null;
      return y ? base(tok!.toUpperCase(), y, '', 'Les Parcelles Bouzy Grand Cru Extra Brut') : null;
    },
  },
  // Krug Grande Cuvée NNNème Édition: base = 2000 + (N − 156) (169 → 2013, 171 → 2015).
  // Krug Rosé NNème Édition: base = 2000 + (N − 12) (25 → 2013, 27 → 2015).
  {
    producer: /^krug\b|\bkrug$/,
    match: (w) => {
      const m = w.match(/(\d{2,3})\s*(?:e|eme|th|st|nd|rd)?\s*edition|edition\s*(?:n[o°]\.?\s*)?(\d{2,3})/);
      const n = m ? Number(m[1] ?? m[2]) : NaN;
      if (!Number.isFinite(n)) return null;
      if (/grande cuvee/.test(w) && n >= 157) {
        const y = okYear(2000 + n - 156);
        return y ? base(`${n}ème Édition`, y, '') : null;
      }
      if (/\brose\b/.test(w) && n >= 13 && n < 100) {
        const y = okYear(2000 + n - 12);
        return y ? base(`${n}ème Édition`, y, '') : null;
      }
      return null;
    },
  },
  // Jacquesson Cuvée 7xx: base = 2000 + (N − 728) (744 → 2016, 745 → 2017).
  {
    producer: /jacquesson/,
    match: (w) => {
      const m = w.match(/\b(7[2-9]\d)\b/);
      const n = m ? Number(m[1]) : NaN;
      const y = n > 728 ? okYear(2000 + n - 728) : null;
      return y ? base(`Cuvée ${n}`, y, /degorgement tardif|\bdt\b/.test(w) ? 'late-disgorged release' : '') : null;
    },
  },
  // Louis Roederer Collection 2xx: base = 2000 + (N − 225) (242 → 2017, 244 → 2019).
  {
    producer: /roederer/,
    match: (w) => {
      const m = w.match(/collection\s*(2\d\d)\b/);
      const n = m ? Number(m[1]) : NaN;
      const y = n >= 240 ? okYear(2000 + n - 225) : null;
      return y ? base(`Collection ${n}`, y, '') : null;
    },
  },
  // Bollinger PN: village letters + base year (VZ15 = Verzenay 2015).
  {
    producer: /bollinger/,
    match: (w) => {
      const m = w.match(/\bpn\s*([a-z]{2,4})\s?(\d{2})\b/);
      if (!m) return null;
      const y = okYear(2000 + Number(m[2]));
      const village = BOLLINGER_VILLAGES[m[1]];
      return y ? base(`PN ${m[1].toUpperCase()}${m[2]}`, y, village ? `Pinot Noir led by ${village}` : 'Pinot Noir led') : null;
    },
  },
  // Marguet Shaman NN: base = 20NN (Shaman 18 → 2018).
  {
    producer: /marguet/,
    match: (w) => {
      const m = w.match(/\bshaman\b(?:\s+(?:rose|grand cru))*\s+(\d{2})\b/);
      const y = m ? okYear(2000 + Number(m[1])) : null;
      return y ? base(`Shaman ${m![1]}`, y, '') : null;
    },
  },
  // Lallier Réflexion R.0NN: base = 20NN (R.018 → 2018).
  {
    producer: /lallier/,
    match: (w) => {
      const m = w.match(/\br\.?\s?0(\d{2})\b/);
      const y = m ? okYear(2000 + Number(m[1])) : null;
      return y ? base(`R.0${m![1]}`, y, '') : null;
    },
  },
  // Henri Giraud MVNN: base = 20NN (MV18 → 2018), about two-thirds base year plus a perpetual reserve.
  {
    producer: /henri giraud/,
    match: (w) => {
      const m = w.match(/\bmv\s?(\d{2})\b/);
      const y = m ? okYear(2000 + Number(m[1])) : null;
      return y ? base(`MV${m![1]}`, y, 'about two-thirds the base year, plus a perpetual reserve') : null;
    },
  },
  // Laurent-Perrier Grand Siècle Itération N°NN: a blend of three vintages, no single base.
  {
    producer: /laurent[- ]perrier/,
    match: (w) => {
      const m = w.match(/iteration\s*(?:n[o°]\.?\s*)?(\d{2})\b/);
      if (!m) return null;
      const n = Number(m[1]);
      const vs = LP_ITERATIONS[n] ?? null;
      return {
        kind: 'blend', edition: `Itération N°${n}`, baseVintage: null, blendVintages: vs, catalogWineName: null,
        note: vs ? `Itération N°${n}: a blend of the ${vs} vintages.` : `Itération N°${n}: a blend of three vintages.`,
        promptLine: `\n- Edition: Grand Siècle Itération N°${n} — a blend of three vintages${vs ? ` (${vs})` : ''}, not a single-vintage wine. Write the notes, scores, value and drinking window for THIS iteration${vs ? ' and name its vintages in the tasting notes' : ''}.`,
      };
    },
  },
  // Dom Pérignon Plénitude: P2 / P3 = a later, longer-aged release of a real vintage.
  {
    producer: /dom perignon/,
    match: (w, _raw, vintage) => {
      // Oenothèque: the late-release label for vintages up to 1996; P2 replaced
      // it from 1998 (owner 2026-12-14; Decanter).
      if (/oenotheque/.test(w)) {
        const v = vintage && /^\d{4}$/.test(vintage) ? vintage : null;
        const rose = /\brose\b/.test(w);
        return {
          kind: 'plenitude', edition: 'Oenothèque', baseVintage: null, blendVintages: null, catalogWineName: null,
          note: `Oenothèque${rose ? ' Rosé' : ''}: Dom Pérignon's late-release label for vintages up to 1996 — from the 1998 vintage these releases are called P2${rose ? ' Rosé' : ''}.`,
          promptLine: `\n- Release: Oenothèque${rose ? ' Rosé' : ''} — ${v ? `the ${v} vintage` : 'a vintage'} held back for a later release after extended lees ageing (the label used for vintages up to 1996; from 1998 the same release is called P2). Treat it as a DIFFERENT release from the standard ${v ?? ''} Dom Pérignon, with its own scores, value and drinking window.`,
        };
      }
      const m = w.match(/\bp\s?([23])\b|plenitude\s*(2|3|ii|iii|deux|trois)\b/);
      if (!m) return null;
      const t = m[1] ?? m[2];
      const p = t === '3' || t === 'iii' || t === 'trois' ? 3 : 2;
      const rose = /\brose\b/.test(w);
      const yrs = p === 2 ? 'around 15 years or more' : 'around 25 years or more';
      const v = vintage && /^\d{4}$/.test(vintage) ? vintage : null;
      return {
        // The catalogue lists the Plénitudes as their own wines ("P2", "P2 Rosé",
        // "P3"); without this "Rosé P2" resolved to the standard "Rosé" row and
        // shared its vintage facts (bug sweep 2026-12-11).
        kind: 'plenitude', edition: `P${p}`, baseVintage: null, blendVintages: null, catalogWineName: `P${p}${rose ? ' Rosé' : ''}`,
        note: `P${p}: Dom Pérignon's ${p === 2 ? 'second' : 'third'} Plénitude${rose ? ' (Rosé)' : ''} — ${v ? `the ${v} vintage` : 'a vintage'} held back and released after ${yrs} on the lees.`,
        promptLine: `\n- Release: P${p} (Dom Pérignon's ${p === 2 ? 'second' : 'third'} Plénitude${rose ? ', Rosé' : ''}) — ${v ? `the ${v} vintage` : 'the vintage'} held back for a later release after ${yrs} on the lees. Treat it as a DIFFERENT release from the standard ${v ?? ''} Dom Pérignon: its own critic scores, its own (much higher) value and its own drinking window. Mention the extended lees ageing in the tasting notes.`,
      };
    },
  },
];

// A base year printed on the label in words — "Base 2021", "Base 21" — for any
// producer (Bérêche, Agrapart and others state it this way).
function statedBase(raw: string): EditionInfo | null {
  const m = raw.match(/\bbase\s*(?:d[eu]\s*)?((?:19|20)?\d{2})\b/i);
  if (!m) return null;
  const t = m[1];
  const y = okYear(t.length === 4 ? Number(t) : 2000 + Number(t));
  if (!y) return null;
  const info = base(`Base ${y}`, y, 'as stated on the label');
  info.catalogWineName = raw.replace(m[0], '').replace(/\s{2,}/g, ' ').replace(/[\s,–—-]+$/, '').trim() || null;
  return info;
}

// The edition this wine name carries, if Vinster knows how to read it.
export function detectEdition(producer: string | null | undefined, wineName: string | null | undefined, vintage: string | null | undefined): EditionInfo | null {
  const rawWine = (wineName ?? '').trim();
  const p = norm(producer ?? '');
  if (!rawWine || !p) return null;
  const w = norm(rawWine);
  const v = vintage ? String(vintage).trim() : null;
  for (const r of RULES) {
    if (!r.producer.test(p)) continue;
    const hit = r.match(w, rawWine, v);
    if (hit) return hit;
  }
  return statedBase(rawWine);
}
