// Producer range — "where does this wine sit in the producer's lineup?"
//
// Most wine apps stop at the single bottle. This surfaces the wider context a
// sommelier would give: the producer's real range, ordered by prestige, with a
// relative price band per wine, the scanned bottle flagged, and a one-line note
// placing it in the range. Claude carries producers' lineups; we ask it for the
// real, distinct wines this producer makes and where the scanned one sits.
//
// Bands are RELATIVE (1–5) within this producer's own range — not absolute
// prices — so the client renders a clean price/prestige ladder in the user's
// currency symbol without N live market lookups.

import Anthropic from 'npm:@anthropic-ai/sdk';
import { createClient } from 'npm:@supabase/supabase-js';
import { requireSignedIn } from '../_shared/auth.ts';
import { checkRateLimit } from '../_shared/rateLimit.ts';

const client = new Anthropic({ apiKey: Deno.env.get('ANTHROPIC_API_KEY')! });

// Cache the generated lineup by (producer + wine) so the SAME wine's intel card
// returns the identical range every time (the LLM is non-deterministic, which
// made the range change on each re-open). Service-role client bypasses RLS.
const admin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
const cacheKeyOf = (producer: string, wineName: string) =>
  `${producer}|${wineName}`.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();

interface RangeWine {
  wineName: string;
  band: number;         // 1 (entry) … 5 (flagship), relative within this producer
  tier: string | null;  // short word: Entry / Estate / Premium / Flagship, etc.
  isThis: boolean;      // the scanned wine
  grouped: boolean;     // a single consolidated entry-level line (not one wine)
}

Deno.serve(async (req) => {
  try {
    const auth = await requireSignedIn(req);
    if (auth instanceof Response) return auth;

    const { producer, region, wineName, vintage } = await req.json().catch(() => ({}));
    if (!producer || !String(producer).trim()) {
      return json({ wines: [], summary: null }, 200);
    }

    // Catalogue first (cheap, no model call): this producer's REAL cuvées from
    // Vinster's own wines_catalog. Read before the cache so a cached range can be
    // checked against it — the catalogue grows as wines are identified
    // (recordIdentifiedWine), and a range cached before a cuvée was added would
    // otherwise go on missing it for ever. Keep only the best-matching producer
    // variant(s) so a different producer sharing a word (e.g. "Domaine Dutraive"
    // vs "Domaine Leflaive") doesn't leak in.
    let catalogLines: string[] = [];
    let catalogOk = false;
    // Names that must never appear in a range (owner, 2026-12-14): catalogue rows
    // marked not real ("Dom Pérignon Blanc de Blancs") and old-label aliases
    // ("Oenothèque", now P2) — the lookup returns every status, so filter here.
    const excludedNames = new Set<string>();
    try {
      const { data: rows, error } = await admin.rpc('catalog_producer_wines', { p: String(producer), lim: 40 });
      if (error) throw error;
      catalogOk = true;
      if (Array.isArray(rows) && rows.length) {
        const topSim = Number(rows[0].sim) || 0;
        const cutoff = Math.max(0.4, topSim - 0.15);
        let kept = rows.filter((r: any) => (Number(r.sim) || 0) >= cutoff);
        const producers = Array.from(new Set(kept.map((r: any) => String(r.producer))));
        const { data: statusRows } = await admin.from('wines_catalog')
          .select('producer, wine_name, verification_status, verification_notes')
          .in('producer', producers);
        const bad = new Set<string>();
        for (const r of (statusRows ?? []) as any[]) {
          const notes = String(r.verification_notes ?? '');
          if (r.verification_status === 'implausible' || /^(Former|Alternative)/i.test(notes) || /Former \/ alternative label name|Former label name/i.test(notes)) {
            bad.add(`${r.producer}\u0000${r.wine_name ?? ''}`);
            if (r.wine_name) excludedNames.add(rangeKey(String(r.wine_name), String(r.producer)));
          }
        }
        kept = kept.filter((r: any) => !bad.has(`${r.producer}\u0000${r.wine_name ?? ''}`));
        catalogLines = Array.from(new Set(
          kept.map((r: any) => `- ${r.producer} — ${r.wine_name}`),
        )).slice(0, 40);
      }
    } catch (e) { console.warn('[producer-range] catalog lookup failed (continuing):', e); }
    // What the catalogue held when a range was generated, stored with the cached
    // range so we can tell when it has since gained a wine.
    const catalogSig = catalogLines.map(lineKey).sort();

    // Cache hit → return the exact same range as last time (deterministic) —
    // unless the catalogue now has a wine it didn't when the range was made
    // (or the entry predates this check), in which case regenerate once so the
    // new wine is folded in.
    const cacheKey = cacheKeyOf(String(producer), String(wineName ?? ''));
    let staleCached: any = null;
    try {
      const { data: cached } = await admin.from('producer_range_cache').select('response').eq('cache_key', cacheKey).maybeSingle();
      if (cached?.response) {
        const seen: unknown = cached.response._catalog;
        const fresh = !catalogOk
          || (Array.isArray(seen) && catalogSig.every((k) => (seen as string[]).includes(k)));
        if (fresh) return json(publicRange(cached.response), 200);
        staleCached = cached.response;
      }
    } catch (e) { console.warn('[producer-range] cache read failed (continuing):', e); }

    // Saved results above are free; only new (paid) work counts towards the limit.
    // A stale cached range is still better than nothing for a rate-limited caller.
    const limited = await checkRateLimit(auth.userId, 'producer-range', 30, 100);
    if (limited) return staleCached ? json(publicRange(staleCached), 200) : limited;

    // The catalogue is a FLOOR, not a ceiling: it holds only the cuvées Vinster
    // has seen so far, so capping the range at it dropped real wines until
    // someone happened to scan them. Its wines must appear; the model adds the
    // producer's other real core wines it genuinely knows, under the same
    // never-invent rules as the prompt below.
    const catalogBlock = catalogLines.length >= 1
      ? `\n\nVinster's catalogue already lists these REAL wines for this producer — CONFIRMED wines: include every one of them in the range (merging obvious variant spellings of the SAME wine, e.g. "Domaine Georges Roumier" and "Georges Roumier"). Only use entries whose producer matches the scanned producer; ignore any that clearly belong to a different producer. This list may be INCOMPLETE — Vinster only holds the wines it has seen so far — so ALSO add this producer's other real core wines that you genuinely know they make. Never pad it with guesses: anything you add must be a real bottling of THIS estate.\n${catalogLines.join('\n')}`
      : '';

    const prompt = `A wine label was scanned and identified as:
- Producer: "${producer ?? ''}"
- Region: "${region ?? ''}"
- Wine name / cuvée: "${wineName ?? ''}"
- Vintage: "${vintage ?? ''}"
${catalogBlock}

If the producer text is a minor misspelling or OCR misread of a producer you clearly recognise, correct the spelling (e.g. "Pazo Senorans" → Pazo de Señorans). Never map a garbled or unfamiliar name onto a DIFFERENT producer or wine that merely sounds similar. If you do not genuinely recognise the PRODUCER, return {"wines": [], "summary": null} — never invent a range. Otherwise give that producer's core range so the user can see WHERE this wine sits within it.

List the REAL, DISTINCT wines this producer is known to make — be THOROUGH and include their WHOLE core range (up to 12), from entry level to flagship, not just the scanned one. Even when the scanned wine is a specific or prestige bottling, you MUST still list the producer's OTHER core wines — above all their standard / entry bottling. A well-known estate's core lineup is easy to recall (e.g. Pazo de Señoráns makes the standard Albariño AND the aged Selección de Añada, plus the sweet Sol de Señoráns; Krug makes Grande Cuvée, Rosé, Vintage, Clos du Mesnil, Clos d'Ambonnay, Collection). Order them STRICTLY by real-world PRESTIGE / price, entry-level first, the rarest/most-expensive flagship last.

ACCURACY IS CRITICAL — a wrong lineup is worse than a short one:
- SAME ESTATE ONLY: list ONLY wines made by THIS exact château / domaine / estate. Do NOT pull in wines from a SIBLING or affiliated estate under the same ownership group, even when the names are similar or they share an appellation — that is a serious, common error. Example: Château Haut-Brion's range is its red Grand Vin, Le Clarence de Haut-Brion (second red), Château Haut-Brion Blanc, and La Clarté de Haut-Brion (second white). It must NOT include Château La Mission Haut-Brion or its white "Laville Haut-Brion" — those belong to a DIFFERENT château (same owner, Domaine Clarence Dillon, but a separate estate). Likewise never merge a négociant's or group's other brands into one estate's range.
- Do NOT invent bottlings. Only real wines this producer actually makes.
- Do NOT list the same wine under several near-identical names (e.g. never "Clos d'Ambonnay", "Clos d'Ambonnay Brut" and "Clos d'Ambonnay Vintage" — that is ONE wine). One entry per distinct wine.
- Get the ORDER right: a producer's rare single-vineyard / prestige cuvée belongs at the TOP (band 5), never at entry level (e.g. Krug's Clos d'Ambonnay and Clos du Mesnil are their most prestigious, NOT entry).
- If you are unsure of an OBSCURE bottling, leave it out rather than guessing — but "fewer" means no invented guesses, it does NOT mean dropping the producer's well-known core wines (their standard / entry bottling above all).
- MINIMUM RANGE (guidance for well-known producers whose range you genuinely know): the list should contain at least their standard / entry wine as well as the scanned wine — a single-item list for such a producer usually means you've left out their core wines. This is NOT licence to invent: if you don't genuinely know a producer's other wines, list only what you actually know. (Pazo de Señoráns, for example, must never come back as only "Selección de Añada" — the standard Albariño belongs there too.)
- ENTRY TIER ACROSS APPELLATIONS: always include the producer's entry-level wine even when it sits in a DIFFERENT appellation to their flagship. For a Montalcino estate the Rosso di Montalcino MUST appear alongside the Brunello di Montalcino (and any Brunello Riserva) — a Brunello producer's range that omits their Rosso is wrong. Likewise include the Langhe Nebbiolo for a Barolo/Barbaresco estate, and the Bourgogne / village wine for a Burgundy grand-cru domaine. These entry wines anchor the range and are frequently the exact bottle a user scanned.

ENTRY-LEVEL CONSOLIDATION (important — top-tier wines are what interest the user):
- If this producer makes MORE THAN THREE entry-level bottlings, do NOT list them individually. Collapse ALL of them into ONE entry and set "grouped": true on it:
  - If those entry wines are single-varietal, name the entry "<N> Individual Varietal Bottlings: <Grape>, <Grape>, …" listing each grape, e.g. "6 Individual Varietal Bottlings: Sauvignon, Pinot Gris, Chardonnay, Gewürztraminer, Pinot Noir, Riesling".
  - If they are NOT varietal, name it "<N> Entry Level Bottlings" and, only where genuinely helpful, append the names in the same entry.
  - Give this consolidated entry band 1 and tier "Entry".
- Three or fewer entry-level wines are listed individually as normal (grouped: false).
- ALWAYS list the producer's TOP-TIER / prestige wines INDIVIDUALLY — never group or drop them. They are the most intriguing to the user and MUST appear. If the range is large, prefer trimming lesser entry wines (via the consolidation above) over omitting any prestige wine.

If you genuinely recognise the scanned wine as one of this producer's wines, include it in the list (set "isThis": true on exactly one entry — the one matching "${wineName || producer}"). If the scanned wine isn't one you recognise in this producer's range (it may be misheard, misread or not a real cuvée), do NOT add it or guess its level: mark NO entry "isThis" and set "summary" to null. If the scanned wine is itself an entry-level varietal that you consolidate, keep it INSIDE the grouped entry and set that grouped entry's "isThis": true.

Each "wineName" must be ONLY the distinguishing cuvée/bottling name — NEVER repeat the producer's name in it (e.g. "Rosal", not "Pazo de Señorans Rosal"). For a flagship sold simply under the producer's own name, use its grape or appellation.

For each wine give a relative price band from 1 to 5 WITHIN THIS PRODUCER'S OWN RANGE (1 = their entry level, 5 = their flagship) — a relative ladder, not an absolute price. Also give a short tier word.

Return ONLY a JSON object (no markdown, no prose) with exactly these keys:
{
  "wines": [
    { "wineName": "<full distinguishing bottling name, OR the consolidated entry-level line>", "band": <integer 1-5>, "tier": "<Entry|Estate|Classic|Premium|Prestige|Flagship or similar single word>", "isThis": <true|false>, "grouped": <true only for a consolidated entry-level line, else false> }
  ],
  "summary": "<ONE short sentence — 25 words max — placing the scanned wine in the producer's range, e.g. 'Bin 707 sits near the top of Penfolds' range, one tier below the flagship Grange.'>"
}

If you do not genuinely recognise the producer, or cannot confidently identify their range, return {"wines": [], "summary": null}.`;

    const resp = await client.messages.create({
      // Sonnet, not Haiku: producer-range needs real, accurate lineup knowledge —
      // Haiku fabricated and misranked bottlings (e.g. inventing "Clos d'Ambonnay"
      // variants and ranking Krug's flagship as entry level).
      model: 'claude-sonnet-5-5',
      thinking: { type: 'between_tools' },
      // Headroom so a full ~12-wine JSON (plus the consolidated entry line) never
      // truncates mid-object — a cut-off response fails to parse and the range
      // silently comes back empty.
      max_tokens: 10000,
      messages: [{ role: 'user', content: prompt }],
    });

    const text = resp.content[0]?.type === 'text' ? resp.content[0].text : '';
    const cleaned = text.replace(/```json\n?/g, '').replace(/```\n?/g, '').trim();
    const match = cleaned.match(/\{[\s\S]*\}/);
    if (!match) return json({ wines: [], summary: null }, 200);

    let parsed: any;
    try { parsed = JSON.parse(match[0]); } catch { return json({ wines: [], summary: null }, 200); }

    const rawWines = Array.isArray(parsed?.wines) ? parsed.wines : [];
    let wines: RangeWine[] = rawWines
      .map((w: any) => ({
        wineName: typeof w?.wineName === 'string' ? w.wineName.trim() : '',
        band: clampBand(w?.band),
        tier: typeof w?.tier === 'string' && w.tier.trim() ? w.tier.trim() : null,
        isThis: w?.isThis === true,
        grouped: w?.grouped === true,
      }))
      .filter((w: RangeWine) => w.wineName)
      // Never a not-real or old-label name, even if the model adds one.
      .filter((w: RangeWine) => w.isThis || !excludedNames.has(rangeKey(w.wineName, String(producer))));
    // Entry level first, flagship last — a stable ladder (owner, 2026-12-14).
    wines = wines.map((w, i) => ({ w, i })).sort((a, b) => a.w.band - b.w.band || a.i - b.i).map(({ w }) => w);

    // Cap the list, but top-tier wines are the most intriguing — so when trimming
    // drop the LOWEST-band (entry) wines first, always keeping the scanned wine,
    // any consolidated entry line, and the highest-prestige bottlings.
    const MAX = 12;
    if (wines.length > MAX) {
      const priority = [...wines].sort((a, b) =>
        (b.isThis ? 1 : 0) - (a.isThis ? 1 : 0) || b.band - a.band,
      ).slice(0, MAX);
      const keepSet = new Set(priority);
      wines = wines.filter((w) => keepSet.has(w)); // preserve entry→flagship order
    }

    // Guarantee exactly one flagged wine: if Claude flagged none (or several),
    // keep the first flag and clear the rest; if none, leave unflagged rather
    // than guessing — the client simply renders the ladder without a highlight.
    let seenThis = false;
    for (const w of wines) {
      if (w.isThis && !seenThis) { seenThis = true; continue; }
      w.isThis = false;
    }

    // The summary places the SCANNED wine in the range — if no entry is flagged
    // (the model didn't recognise the scanned wine), there's nothing true to say.
    const summary = seenThis && typeof parsed?.summary === 'string' && parsed.summary.trim()
      ? parsed.summary.trim()
      : null;

    const result = { wines, summary };
    // Cache it so this wine's range is stable on every future open, with the
    // catalogue snapshot it was built from (see the staleness check above).
    // Only cache a non-empty result — an empty range (failed generation OR unrecognised
    // producer) is never cached, so it's retried next time.
    if (wines.length > 0) {
      try { await admin.from('producer_range_cache').upsert({ cache_key: cacheKey, response: { ...result, _catalog: catalogSig } }); }
      catch (e) { console.warn('[producer-range] cache write failed:', e); }
    }
    return json(result, 200);
  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    console.error('producer-range error:', message);
    return json({ wines: [], summary: null }, 200);
  }
});

// Normalised catalogue line, for comparing snapshots across calls.
function lineKey(s: string): string {
  return s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();
}

// The cached row carries an internal catalogue snapshot; the app never sees it.
function publicRange(r: any): { wines: unknown[]; summary: string | null } {
  return { wines: Array.isArray(r?.wines) ? r.wines : [], summary: r?.summary ?? null };
}

// A wine name reduced for matching: no accents, no producer-ish prefix words.
function rangeKey(name: string, producer: string): string {
  const plain = (t: string) => t.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, ' ').trim();
  const prod = new Set(plain(producer).split(' ').filter(Boolean));
  return plain(name).split(' ').filter((w) => w && !prod.has(w)).join(' ');
}

// Coerce band to an integer in [1, 5]; default the middle when unparseable.
function clampBand(v: unknown): number {
  const n = Math.round(Number(v));
  if (!Number.isFinite(n)) return 3;
  return Math.max(1, Math.min(5, n));
}

function json(payload: unknown, status: number): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}
