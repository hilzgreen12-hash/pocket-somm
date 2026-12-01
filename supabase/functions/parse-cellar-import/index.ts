// Intelligent cellar-document import.
//
// Merchant / broker / cellar-app exports are wildly inconsistent: the count can
// mean cases or bottles, the pack can be "6x75cl" / "Case, 6 Bottles" / a plain
// "Quantity in Bottles" column, headers aren't always the first row, names come
// as one long description, and a single workbook can hold several unrelated
// lists. Rather than hand-code rules per format, we hand ONE already-decoded
// list (clean rows, encoding fixed on the client; a long one ~40 rows at a
// time) to Claude and get back normalized wines with the case structure preserved.

import Anthropic from 'npm:@anthropic-ai/sdk';
import { checkRateLimit } from '../_shared/rateLimit.ts';
import { requireSignedIn } from '../_shared/auth.ts';

const client = new Anthropic({ apiKey: Deno.env.get('ANTHROPIC_API_KEY')! });

// Usage limits per account. The app sends a big spreadsheet ~40 rows per call,
// so a ~9,000-row cellar is ~225 calls in one sitting: the hourly limit lets one
// such import finish with room for retries, the daily one allows about two and
// a half. Files from a known merchant are read on the phone and never get here.
const HOURLY_LIMIT = 300;
const DAILY_LIMIT = 600;

// Reply room. A 40-row part needs a few thousand tokens; the headroom is for
// long PDF statements, which arrive whole.
const MAX_REPLY_TOKENS = 32000;

// A storage statement PDF is a few hundred KB; anything near Claude's request
// cap isn't one. Text arrives in ~40-row chunks, well under the text cap.
const MAX_PDF_CHARS = 14_000_000; // ≈ 10 MB decoded
const MAX_TEXT_CHARS = 120_000;
const MAX_BODY_BYTES = MAX_PDF_CHARS + 64 * 1024;
const TOO_LARGE = 'That file is too large to read. Please try a smaller file, or a spreadsheet export.';

const SYSTEM = `You are a meticulous wine-cellar data extractor. You are given ONE cellar/merchant/broker list — EITHER the raw rows of a spreadsheet export (tab-separated, one row per line) OR a storage invoice / annual reserves statement as a PDF document. Extract every real wine holding as structured JSON. A long spreadsheet arrives in parts: you may be given one part, with the lines above its header (titles, column names) repeated at the top.

The lists vary enormously — read them intelligently:
- The header row (or invoice column layout) is often NOT at the very top (there may be titles, logos, addresses, account numbers, or blank rows above it). Find the real columns.
- Ignore anything that isn't a wine holding: titles, section labels ("Bordeaux", "Red wines"), addresses, account details, subtotals/totals/VAT/carriage lines, page headers/footers, and blank rows.
- On an invoice/statement each line item is usually one holding; a value may embed the format, e.g. "Château Providence, Pomerol, 2008, 6x75cl".

QUANTITY — the crux. Work out how many INDIVIDUAL BOTTLES each holding is:
- If a column gives bottles directly (e.g. "Quantity in Bottles", "Btls.", or a plain "Quantity"/"Qty" that is not labelled as cases), use it AS BOTTLES — that IS totalBottles.
- CRITICAL — DO NOT DOUBLE-COUNT. A pack/format like "6x75cl" describes the BOTTLE SIZE and how a full case is composed; it is NOT a multiplier to apply to a quantity column. NEVER multiply a bottle quantity by the pack size. Example: a row "Quantity: 7" with format "6x75cl" is 7 BOTTLES of 750ml (bottleSizeMl 750, totalBottles 7) — it is NOT 7 cases (42). Only multiply when the count column is EXPLICITLY cases/units.
- Only when the count EXPLICITLY refers to CASES/UNITS (column labelled "Cases", "Cs", "Units", "OWC", or the value plainly means cases) AND a pack is given, then totalBottles = cases × bottlesPerCase.
- Some rows give BOTH cases and loose bottles (e.g. a "Cs." column AND a "Btls." column): totalBottles = cases × bottlesPerCase + looseBottles.
- If unsure whether a number is bottles or cases, treat it as BOTTLES — under-counting a case is far less harmful than multiplying a bottle count into a huge phantom holding.
- Formats: "6x75cl" = a case of 6 bottles, each 750ml (so bottleSizeMl 750; "6" is the case composition, use it for bottlesPerCase ONLY when the row is genuinely counted in cases). "1x150cl" = 1 × 1500ml (magnum); "24x37.5cl" = 24 × 375ml. cl→ml is ×10. "75 cl" = 750ml. Treat X/x the same.

PACKAGING — preserve the case structure:
- "owc" for a complete/original case of a single wine (the default when a wine is held as full cases).
- "non_owc" only if explicitly a non-OWC / loose-lidded case.
- "mixed" if explicitly a mixed case.
- "loose" if the holding is loose bottles with no case.

NAMES — split every description into producer / wine name / region; never leave the whole line in one field.
- Merchant and broker lists often LEAD WITH THE REGION OR COUNTRY: "Bordeaux Palmer", "California Dominus", "Burgundy Rousseau Chambertin", "Bordeaux Canon (Saint Emilion)". That first word is the REGION, not part of the producer: "Bordeaux Palmer" → producer "Château Palmer", region "Margaux, Bordeaux"; "California Dominus" → producer "Dominus Estate", region "Napa Valley, California"; "Bordeaux Canon (Saint Emilion)" → producer "Château Canon", region "Saint-Émilion, Bordeaux".
- Write the estate's full, proper name (accents, "Château", "Domaine", "Bodegas"…) ONLY when you are certain which estate it is. If you are not certain, keep the words as written (minus the leading region) — never guess a different or more famous wine.
- Fill region with the appellation and wider region ("Margaux, Bordeaux", "Brunello di Montalcino, Tuscany") whenever the text names one OR the estate is one you are certain of; otherwise null.
- Classification words ("2ème Cru", "Grand Cru Classé", "Gran Reserva") belong to the wine, not the producer; drop them from the producer.

For each wine return these keys (leave a key out when its value is unknown — never invent data):
- producer: the maker/estate (split from the description when you can, e.g. "Château Ducru-Beaucaillou").
- wineName: the specific cuvée/bottling if distinct from the producer, else null.
- vintage: 4-digit string, or "NV", or null.
- region, country: when derivable from the row (e.g. "Pauillac, Bordeaux" / "France"); else null.
- colour: one of "Red","White","Rosé","Sparkling","Fortified" or null.
- bottleSizeMl: integer ml PER BOTTLE (750, 1500, 375, …).
- totalBottles: integer, the total individual bottles (computed as above).
- packaging: "owc" | "non_owc" | "mixed" | "loose".
- bottlesPerCase: integer bottles in one case, or null if loose.
- cases: integer number of full cases, or null if loose.
- looseBottles: integer loose bottles beyond full cases, or null/0.
- drinkingWindowFrom, drinkingWindowTo: 4-digit year strings, or null (parse "2016 - 2025", "Ready 2025 - 2032", etc.).
- purchasePricePerBottle: number in the row's currency, or null — what the owner PAID. Column labels: "price", "purchase price", "cost", "unit cost", "purchase value", "book value", "paid", "ex-cellar". If the sheet has only ONE monetary column (however it's labelled — including "value" / "stock value"), treat it as the purchase price and put it here.
- marketPricePerBottle: number in the row's currency, or null — the wine's CURRENT/MARKET worth. Column labels: "market value", "market price", "current value", "current price", "valuation", "value now", "stock value" (when a separate purchase/cost column also exists). Only set this when the sheet has a distinct market/current-value column IN ADDITION to (or instead of an explicit purchase column). Leave null if there's no such column.
- BE THOROUGH: if the sheet plainly has monetary figures, you MUST extract them — do not return null prices when a price/value column exists. When a sheet has TWO monetary columns (e.g. "Purchase Price" and "Market Value"), populate BOTH fields; when it has one, populate purchasePricePerBottle.
- For BOTH price fields work out PER BOTTLE: if the figure is per case, divide by bottlesPerCase; if it's a TOTAL holding value (the value of all the bottles on that row), divide by totalBottles. Strip currency symbols and thousands separators before returning the number.
- currency: 3-letter code if determinable (GBP/USD/EUR…), else null.
- notes: a tasting note from the row if present, else null.

Return ONLY a JSON object: {"wines": [ ... ]}, written compactly on a single line with no indentation or line breaks. No markdown, no commentary.`;

Deno.serve(async (req) => {
  try {
    // Imported wines go into the caller's own cellar, so this needs an account.
    const auth = await requireSignedIn(req);
    if (auth instanceof Response) return auth;
    if (Number(req.headers.get('content-length') ?? 0) > MAX_BODY_BYTES) return jsonError(TOO_LARGE, 413);

    const limited = await checkRateLimit(auth.userId, 'parse-cellar-import', HOURLY_LIMIT, DAILY_LIMIT);
    if (limited) return limited;

    const { text, pdfBase64, source, stream } = await req.json().catch(() => ({}));
    if (typeof pdfBase64 === 'string' && pdfBase64.length > MAX_PDF_CHARS) return jsonError(TOO_LARGE, 413);
    const hint = typeof source === 'string' && source ? source : 'unknown';

    // The whole parse (input selection → Claude read → normalisation). Extracted
    // so the buffered and streamed paths produce the identical result for EITHER
    // input (pdfBase64 or text). `truncated` means some of the list wasn't read:
    // the text was over the cap, or the reply ran out of room part-way.
    async function run(): Promise<{ wines: any[]; truncated: boolean }> {
    // Two inputs: a PDF invoice/statement (sent as a document block Claude reads
    // directly) or decoded spreadsheet rows as text.
    let content: unknown;
    let truncated = false;
    if (typeof pdfBase64 === 'string' && pdfBase64) {
      content = [
        { type: 'document', source: { type: 'base64', media_type: 'application/pdf', data: pdfBase64 } },
        { type: 'text', text: `Source hint: ${hint}\n\nExtract every wine holding from this document.` },
      ];
    } else {
      const body = typeof text === 'string' ? text : '';
      if (!body.trim()) return { wines: [], truncated: false };
      truncated = body.length > MAX_TEXT_CHARS;
      content = `Source hint: ${hint}\n\nList rows:\n${truncated ? body.slice(0, MAX_TEXT_CHARS) : body}`;
    }

    // Streamed from Claude because the SDK refuses a reply this size as one
    // buffered request.
    const resp = await client.messages.stream({
      model: 'claude-sonnet-5-5',
      thinking: { type: 'between_tools' },
      max_tokens: MAX_REPLY_TOKENS,
      system: SYSTEM,
      messages: [{ role: 'user', content: content as any }],
    }).finalMessage();

    // With thinking on, the reply's first block isn't necessarily the text.
    const raw = resp.content.find((b) => b.type === 'text')?.text ?? '';
    const winesIn = winesFromReply(raw);
    // Out of reply room, or a reply that wasn't the JSON asked for: some or all
    // of this list wasn't read.
    if (resp.stop_reason === 'max_tokens' || winesIn === null) truncated = true;

    // Normalise + sanity-clamp every field so the client can trust the shape.
    const wines = (winesIn ?? []).map((w: any) => {
      const sizeNum = toInt(w?.bottleSizeMl);
      // null when the file gave no bottle size — the client defaults to 750ml and
      // flags it, rather than silently assuming a format.
      const bottleSizeMl = sizeNum && sizeNum >= 50 && sizeNum <= 30000 ? sizeNum : null;
      const perCase = toInt(w?.bottlesPerCase);
      const cases = toInt(w?.cases);
      let loose = toInt(w?.looseBottles);
      let total = toInt(w?.totalBottles);
      // The stated total is what the list says the owner holds, so it's never
      // overwritten (a case count misread from a format like "6x75cl" would
      // shrink or inflate it). The case parts only fill in what's missing.
      if (perCase && cases != null) {
        if (!total) total = perCase * cases + (loose ?? 0);
        else if (loose == null) loose = Math.max(0, total - perCase * cases);
      }
      if (!total || total < 1) total = 1;
      const pk = ['owc', 'non_owc', 'mixed', 'loose'].includes(w?.packaging) ? w.packaging : (perCase ? 'owc' : 'loose');
      return {
        producer: str(w?.producer),
        wineName: str(w?.wineName),
        vintage: str(w?.vintage),
        region: str(w?.region),
        country: str(w?.country),
        colour: colourOf(w?.colour),
        bottleSizeMl,
        totalBottles: total,
        packaging: pk,
        bottlesPerCase: perCase ?? null,
        cases: cases ?? null,
        looseBottles: loose ?? null,
        drinkingWindowFrom: year(w?.drinkingWindowFrom),
        drinkingWindowTo: year(w?.drinkingWindowTo),
        purchasePricePerBottle: toNum(w?.purchasePricePerBottle),
        marketPricePerBottle: toNum(w?.marketPricePerBottle),
        currency: typeof w?.currency === 'string' && /^[A-Za-z]{3}$/.test(w.currency) ? w.currency.toUpperCase() : null,
        notes: str(w?.notes),
      };
    }).filter((w: any) => w.producer || w.wineName);

      return { wines, truncated };
    }

    // Buffered path (stream !== true): one JSON response. The fallback when
    // streaming isn't available.
    if (stream !== true) return json(await run());

    // Streamed path: parsing a long import list/PDF can take long enough for a
    // mobile connection to be severed mid-flight. Keep the connection alive with
    // an SSE heartbeat every few seconds, then emit one final `data:` frame with
    // the same { wines } object the buffered path returns (or an error). Mirrors ocr.
    const encoder = new TextEncoder();
    const streamBody = new ReadableStream({
      async start(controller) {
        const send = (s: string) => {
          try { controller.enqueue(encoder.encode(s)); } catch { /* closed */ }
        };
        send(': open\n\n');
        const heartbeat = setInterval(() => send(': ping\n\n'), 8000);
        try {
          const result = await run();
          send(`data: ${JSON.stringify(result)}\n\n`);
        } catch (err) {
          console.error('parse-cellar-import stream error:', err instanceof Error ? err.message : String(err));
          send(`data: ${JSON.stringify({ error: 'Something went wrong. Please try again.' })}\n\n`);
        } finally {
          clearInterval(heartbeat);
          controller.close();
        }
      },
    });
    return new Response(streamBody, {
      headers: {
        'Content-Type': 'text/event-stream',
        'Cache-Control': 'no-cache',
        'Connection': 'keep-alive',
      },
    });
  } catch (err) {
    console.error('parse-cellar-import error:', err instanceof Error ? err.message : String(err));
    return jsonError('Something went wrong. Please try again.', 500);
  }
});

// The { wines: [...] } object in Claude's reply, or null when there isn't one.
// A reply cut off at max_tokens ends part-way through a wine; the wines are
// flat objects, so cutting back to the last closing brace and closing the array
// keeps every complete one.
// A colour in any case or accenting, mapped to the app's labels; else null.
function colourOf(v: unknown): string | null {
  if (typeof v !== 'string') return null;
  const c = v.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();
  if (c === 'red') return 'Red';
  if (c === 'white') return 'White';
  if (['rose', 'rosado', 'rosato'].includes(c)) return 'Rosé';
  if (['sparkling', 'champagne', 'fizz'].includes(c)) return 'Sparkling';
  if (['fortified', 'port', 'sherry'].includes(c)) return 'Fortified';
  if (['sweet', 'dessert'].includes(c)) return 'Sweet';
  return null;
}

function winesFromReply(raw: string): any[] | null {
  const cleaned = raw.replace(/```json\n?/g, '').replace(/```\n?/g, '').trim();
  const start = cleaned.indexOf('{');
  if (start < 0) return null;
  const body = cleaned.slice(start, cleaned.lastIndexOf('}') + 1);
  for (const candidate of [body, `${body}]}`]) {
    try {
      const parsed = JSON.parse(candidate);
      return Array.isArray(parsed?.wines) ? parsed.wines : null;
    } catch { /* try the next */ }
  }
  return null;
}

function str(v: unknown): string | null {
  if (typeof v !== 'string') return null;
  const t = v.trim();
  return t ? t : null;
}
function toInt(v: unknown): number | null {
  if (v == null) return null;
  const n = typeof v === 'number' ? v : parseInt(String(v).replace(/[^0-9]/g, ''), 10);
  return Number.isFinite(n) ? Math.round(n) : null;
}
function toNum(v: unknown): number | null {
  if (v == null) return null;
  const n = typeof v === 'number' ? v : parseFloat(String(v).replace(/[^0-9.]/g, ''));
  return Number.isFinite(n) ? n : null;
}
function year(v: unknown): string | null {
  const m = String(v ?? '').match(/\d{4}/);
  return m ? m[0] : null;
}

function json(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), { status, headers: { 'Content-Type': 'application/json' } });
}
// { error, message } — the shape the app's edge clients read a reason from.
function jsonError(message: string, status: number): Response {
  return json({ error: message, message }, status);
}
