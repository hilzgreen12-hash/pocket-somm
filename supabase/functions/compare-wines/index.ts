import Anthropic from 'npm:@anthropic-ai/sdk';
import { requireSignedIn } from '../_shared/auth.ts';
import { checkRateLimit } from '../_shared/rateLimit.ts';

// Compare Wines or Vintages (Home → Search & Discover). Two to four wines the
// user picked (catalogue search or a label scan), each with its Wine-Searcher
// score and price when found. Returns Vinster's side-by-side comparison:
// per-wine critic score, drinking window, critical reception and a vintage
// report (and region + grape when the wines differ), then which to drink now,
// which to lay down, best value, the market comparison and an Inside Line on
// the nuances between them.
//
// mode 'vintages' = the same wine in different vintages; 'wines' = different
// wines (adds a region and grape comparison).

const client = new Anthropic({ apiKey: Deno.env.get('ANTHROPIC_API_KEY')! });

const HOURLY_LIMIT = 20;
const DAILY_LIMIT = 60;

interface InWine {
  producer?: string; wineName?: string | null; region?: string | null; grape?: string | null;
  vintage?: string | null; wsScore?: number | null; wsPrice?: number | null;
  // Lineup mode: a drinking window Vinster already holds for the bottle.
  windowFrom?: number | null; windowTo?: number | null;
}

// Lineup mode (owner, 2026-12-16): up to 8 bottles from a saved lineup — a
// compact comparison. Scores, values and windows Vinster already holds are
// passed in and kept; the model only fills gaps, writes one line per wine and
// picks drink now / lay down / best value, plus a short verdict.
function buildLineupPrompt(wines: InWine[], currency: string): string {
  const lines = wines.map((w, i) => {
    const name = [w.producer, w.wineName].filter(Boolean).join(' ');
    const known = [
      w.wsScore != null ? `critic score ${w.wsScore}/100` : null,
      w.wsPrice != null ? `market value ${Math.round(w.wsPrice)} ${currency}` : null,
      w.windowFrom != null || w.windowTo != null ? `drinking window ${w.windowFrom ?? '?'}–${w.windowTo ?? '?'}` : null,
    ].filter(Boolean).join(', ');
    return `Wine ${i + 1}: ${name} ${w.vintage || 'NV'}${w.region ? `, ${w.region}` : ''}${known ? ` — known: ${known}` : ''}`;
  }).join('\n');
  return `You are Vinster, a world-class sommelier. Compare these ${wines.length} wines from one lineup, briefly.

${lines}

This year: ${new Date().getFullYear()}

RECOGNITION GATE (per wine) — "identified" true ONLY if you genuinely know this producer AND this wine; otherwise identified false and every other field null. Never invent a wine.
KNOWN FIGURES — where a score, value or window is given as known, return it unchanged. Only fill a missing one, and only when you are confident; else null.
VOICE — third person ("Vinster…"), never "I" or "we".

Return ONLY valid JSON:
{
  "wines": [
    {
      "identified": <true|false>,
      "criticScore": <integer 0-100 or null>,
      "estimatedValue": <number in ${currency} or null>,
      "drinkingWindowFrom": <year or null>,
      "drinkingWindowTo": <year or null>,
      "note": "ONE short sentence on what sets this wine apart in this lineup."
    }
  ],
  "drinkNow": { "wine": <1-based number of the best to drink now, or null>, "reason": "one sentence" },
  "layDown": { "wine": <1-based number best to lay down, or null if none should be kept>, "reason": "one sentence" },
  "bestValue": { "wine": <1-based number of the best value, or null>, "reason": "one sentence" },
  "verdict": "2 sentences: Vinster's verdict on the lineup."
}
One entry per wine, in order. Raw JSON only.`;
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), { status, headers: { 'Content-Type': 'application/json' } });
}

function describe(w: InWine, i: number, currency: string, producers = false): string {
  const name = [w.producer, w.wineName].filter(Boolean).join(' ');
  const bits = [
    producers ? `Wine ${i + 1}: ${name} (no specific vintage)` : `Wine ${i + 1}: ${name} ${w.vintage || 'NV'}`,
    w.region ? `region: ${w.region}` : null,
    w.grape ? `grape: ${w.grape}` : null,
    w.wsScore != null ? `Wine-Searcher aggregate critic score: ${w.wsScore}/100` : 'Wine-Searcher critic score: not found',
    w.wsPrice != null ? `Wine-Searcher average market price${producers ? ' across vintages' : ''}: ${Math.round(w.wsPrice)} ${currency}` : 'Wine-Searcher market price: not found',
  ].filter(Boolean);
  return bits.join(' · ');
}

// Producers mode (owner, 2026-12-14; refocused 2026-12-17): no specific
// vintage, so NO market comparison — no scores, prices or value. Compare the
// producers and wines on reputation, house style, quality, appellation and
// terroir (and their impact on style and quality), with a note on rarity and
// general market trends for each.
function buildProducerPrompt(wines: InWine[]): string {
  const year = new Date().getFullYear();
  const list = wines.map((w, i) => {
    const name = [w.producer, w.wineName].filter(Boolean).join(' ');
    return [`Wine ${i + 1}: ${name} (no specific vintage)`, w.region ? `Region: ${w.region}` : null, w.grape ? `Grape: ${w.grape}` : null].filter(Boolean).join(' · ');
  }).join('\n');
  return `You are Vinster, a world-class sommelier. The user wants to compare these producers and their wines in general — NO specific vintage, so make NO market comparison: no critic scores, prices, price-per-point or value judgements. The current year is ${year}.

${list}

RECOGNITION GATE (per wine) — set "identified" true ONLY if you genuinely know this producer AND this specific wine. If not identified, set every other field for that wine to null; never describe it as if you know it and never substitute a similar wine.

FACTS — only state vineyard holdings, soils, classifications, production or allocation facts you genuinely know; when unsure, stay general. Never invent numbers or quotes.

VOICE — write as Vinster in the third person, never "I" or "we".

Return ONLY valid JSON, no markdown:
{
  "wines": [ one object per wine, in the order given:
    {
      "identified": <true|false>,
      "reputation": "2 sentences: the producer's and this wine's general reputation and standing.",
      "houseStyle": "2 sentences: the house style — winemaking approach and what the wines taste like.",
      "quality": "1-2 sentences: the level and consistency of quality across vintages.",
      "terroirNote": "2-3 sentences: the appellation, vineyards and terroir (soils, aspect, climate) and how they shape this wine's style and quality.",
      "rarityNote": "1-2 sentences: rarity and availability, and the general market trend for this producer (rising, steady or softening demand) — no prices."
    }
  ],
  "producerComparison": "3-4 sentences comparing these producers side by side — reputation, house style and quality.",
  "appellationComparison": "3-4 sentences on the appellation and terroir differences between these wines and their impact on style and quality.",
  "insideLine": "2-4 sentences: Vinster's Inside Line — the nuances between these producers that labels and reputations alone don't show.",
  "verdict": "2 sentences: Vinster's overall verdict on the selection."
}

Be specific to these producers and wines. Raw JSON only.`;
}

function buildPrompt(wines: InWine[], mode: 'vintages' | 'wines', currency: string): string {
  const year = new Date().getFullYear();
  const list = wines.map((w, i) => describe(w, i, currency)).join('\n');
  const winesMode = mode === 'wines';
  return `You are Vinster, a world-class sommelier and fine-wine market analyst. The user wants to compare ${winesMode ? 'these different wines' : 'these vintages of the same wine'} in detail. The current year is ${year}. Currency: ${currency}.

${list}

RECOGNITION GATE (per wine) — set "identified" true ONLY if you genuinely know this producer AND this specific wine. Names may be misread from a label photo. If a wine is not identified, set every other field for that wine to null and never describe it as if you know it, and never substitute a similar wine you do know. Leave unidentified wines out of drinkNow / layDown / bestValue.

SCORES — where a Wine-Searcher score is given, use it as the criticScore unless you have a specific, well-founded reason to adjust it by a few points. Otherwise estimate the consensus critic score for that exact wine and vintage.

REVIEWS — summarise how critics have received this wine and vintage in your own words. NEVER invent a quote, and never attribute a score or remark to a named critic or publication unless you genuinely recall it was published.

VOICE — write as Vinster in the third person ("Vinster estimates…"), never "I" or "we". Don't explain where a score or price came from inside "reviews", "vintageReport" or "styleImpact"; the app labels its sources. In "marketComparison", call an estimated price "Vinster's estimate".

Return ONLY valid JSON, no markdown:
{
  "wines": [ one object per wine, in the order given:
    {
      "identified": <true|false>,
      "criticScore": <integer 0-100 or null>,
      "drinkingWindowFrom": <year or null>,
      "drinkingWindowTo": <year or null>,
      "drinkingWindowStatus": <"too_young" | "approaching" | "peak" | "declining" | null>,
      "estimatedValue": <number in ${currency}: ONLY when no Wine-Searcher price was given, your best estimate of current market value; otherwise null>,
      "reviews": "2-3 sentences: the critical reception of this wine and vintage.",
      "vintageReport": "3-4 sentences: a detailed report on this vintage in this region — the growing season and harvest conditions — and how it compares with the wine's other recent vintages.",
      "styleImpact": "2 sentences: how the vintage shapes this wine's style — fruit, structure, acidity, tannin, alcohol, ageing potential."${winesMode ? `,
      "regionNote": "2 sentences: this wine's region or appellation and what it brings to the glass.",
      "grapeNote": "1-2 sentences: the grape variety or blend and its contribution."` : ''}
    }
  ],
  "drinkNow": { "wine": <1-based wine number best to drink now, or null>, "reason": "1-2 sentences" },
  "layDown": { "wine": <1-based wine number best to lay down, or null if none should be kept>, "reason": "1-2 sentences" },
  "bestValue": { "wine": <1-based wine number offering the best value, or null>, "reason": "1 sentence" },
  "marketComparison": "2-3 sentences comparing the market prices and value across the selection${winesMode ? '' : ' and how the market rates these vintages against each other'}.",${winesMode ? `
  "regionGrapeComparison": "3-4 sentences contrasting the regions and grape varieties of these wines — climate, soils, style — and what that means side by side.",` : ''}
  "insideLine": "2-4 sentences: Vinster's Inside Line — the nuances between these ${winesMode ? 'wines' : 'vintages'} that the scores alone don't show (e.g. a lighter year drinking more charmingly now, a hidden-gem vintage, a style shift, a winemaking change, bottle variation, a vintage the market undervalues).",
  "verdict": "2 sentences: Vinster's overall verdict on the selection."
}

Be specific to these producers, wines and vintages. Raw JSON only.`;
}

Deno.serve(async (req) => {
  try {
    const auth = await requireSignedIn(req);
    if (auth instanceof Response) return auth;
    const limited = await checkRateLimit(auth.userId, 'compare-wines', HOURLY_LIMIT, DAILY_LIMIT);
    if (limited) return limited;

    const body = await req.json().catch(() => ({}));
    const isLineup = body.mode === 'lineup';
    const wines: InWine[] = Array.isArray(body.wines) ? body.wines.slice(0, isLineup ? 8 : 4) : [];
    const mode: 'vintages' | 'wines' | 'producers' = body.mode === 'vintages' ? 'vintages' : body.mode === 'producers' ? 'producers' : 'wines';
    const currency = typeof body.currency === 'string' && /^[A-Z]{3}$/.test(body.currency) ? body.currency : 'GBP';
    if (wines.length < 2 || wines.some((w) => !(w?.producer || w?.wineName))) {
      return json({ error: 'bad_input', message: 'Add at least two wines to compare.' }, 400);
    }

    if (isLineup) {
      const response = await client.messages.create({
        model: 'claude-sonnet-5-5',
        max_tokens: 2500,
        messages: [{ role: 'user', content: buildLineupPrompt(wines, currency) }],
      });
      const block = response.content.find((b) => b.type === 'text');
      const text = block?.type === 'text' ? block.text : '';
      const match = text.match(/\{[\s\S]*\}/);
      const lp = match ? JSON.parse(match[0]) : null;
      if (!lp || !Array.isArray(lp.wines)) throw new Error('no lineup comparison');
      const num = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? v : null);
      // Known figures always win over the model's.
      const out = wines.map((w, i) => {
        const r = lp.wines[i] ?? {};
        if (r.identified !== true) {
          return { identified: false, criticScore: w.wsScore ?? null, estimatedValue: w.wsPrice ?? null, drinkingWindowFrom: w.windowFrom ?? null, drinkingWindowTo: w.windowTo ?? null, note: null };
        }
        return {
          identified: true,
          criticScore: w.wsScore ?? num(r.criticScore),
          estimatedValue: w.wsPrice ?? num(r.estimatedValue),
          drinkingWindowFrom: w.windowFrom ?? num(r.drinkingWindowFrom),
          drinkingWindowTo: w.windowTo ?? num(r.drinkingWindowTo),
          note: typeof r.note === 'string' ? r.note : null,
        };
      });
      const pickL = (p: any) => {
        const n = Number(p?.wine);
        return Number.isInteger(n) && n >= 1 && n <= out.length && out[n - 1].identified ? { wine: n, reason: String(p.reason ?? '') } : null;
      };
      return json({ mode: 'lineup', wines: out, drinkNow: pickL(lp.drinkNow), layDown: pickL(lp.layDown), bestValue: pickL(lp.bestValue), verdict: lp.verdict ?? null });
    }

    let parsed: any = null;
    const started = Date.now();
    for (let attempt = 1; attempt <= 2 && !parsed; attempt++) {
      // Retry only when the first try failed quickly, so one comparison never
      // outlasts the app's wait (and is never billed as several).
      if (attempt === 2 && Date.now() - started > 40_000) break;
      try {
        const response = await client.messages.create({
          model: 'claude-sonnet-5-5',
          max_tokens: 8000,
          messages: [{ role: 'user', content: mode === 'producers' ? buildProducerPrompt(wines) : buildPrompt(wines, mode, currency) }],
        });
        const block = response.content.find((b) => b.type === 'text');
        const text = block?.type === 'text' ? block.text : '';
        const match = text.match(/\{[\s\S]*\}/);
        if (match) parsed = JSON.parse(match[0]);
      } catch (err) {
        if (attempt === 2) throw err;
      }
    }
    if (!parsed || !Array.isArray(parsed.wines)) throw new Error('no comparison');

    // Keep one entry per input wine, in order, and drop picks that point at an
    // unidentified or missing wine.
    const out = wines.map((_, i) => {
      const r = parsed.wines[i] ?? { identified: false };
      // Producers mode: no market figures at all; reputation also fills
      // "reviews" so builds before 2026-12-17 still show it.
      return mode === 'producers'
        ? { ...r, criticScore: null, estimatedValue: null, reviews: r.reputation ?? null }
        : r;
    });
    const pick = (p: any) => {
      const n = Number(p?.wine);
      return Number.isInteger(n) && n >= 1 && n <= out.length && out[n - 1]?.identified ? { wine: n, reason: String(p.reason ?? '') } : null;
    };
    return json({
      mode,
      wines: out,
      drinkNow: mode === 'producers' ? null : pick(parsed.drinkNow),
      layDown: mode === 'producers' ? null : pick(parsed.layDown),
      bestValue: mode === 'producers' ? null : pick(parsed.bestValue),
      // Producers mode has no market comparison; older builds show this box,
      // so it carries the producer comparison for them.
      marketComparison: mode === 'producers' ? (parsed.producerComparison ?? null) : (parsed.marketComparison ?? null),
      producerComparison: mode === 'producers' ? (parsed.producerComparison ?? null) : null,
      appellationComparison: mode === 'producers' ? (parsed.appellationComparison ?? null) : null,
      regionGrapeComparison: mode === 'wines' ? (parsed.regionGrapeComparison ?? null) : null,
      insideLine: parsed.insideLine ?? null,
      verdict: parsed.verdict ?? null,
    });
  } catch (err) {
    console.error('[compare-wines] error:', err instanceof Error ? err.message : String(err));
    return json({ error: 'failed', message: "Vinster couldn't compare these wines just now. Please try again." }, 500);
  }
});
