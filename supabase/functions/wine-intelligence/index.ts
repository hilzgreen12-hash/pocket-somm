import Anthropic from 'npm:@anthropic-ai/sdk';
import { resolveCatalogKey, vintageKey, readVintageFacts, recordIdentifiedWine, verifiedProducerWines, verifiedBrandWines, webLookupConfirmed, webResearchGuidance, databaseEvidence } from '../_shared/vintageFacts.ts';
import { intelCacheKey, readIntelCache, saveIntelCache } from '../_shared/intelCache.ts';
import { detectEdition } from '../_shared/nvEdition.ts';
import { trustedRename, producerSwapped } from '../_shared/renameGuard.ts';
import { requireSignedIn } from '../_shared/auth.ts';
import { checkRateLimit } from '../_shared/rateLimit.ts';

// Usage limits per account for NEW generations; saved results
// don't count. Covers scans, searches, compares and reopens.
const HOURLY_LIMIT = 40;
const DAILY_LIMIT = 150;

const client = new Anthropic({ apiKey: Deno.env.get('ANTHROPIC_API_KEY')! });

// The rename guard, with the verified-catalogue lookup made lazy (bug sweep
// 2026-12-11): checked first with no list; only a changed-words rename (not a
// pure addition) fetches the verified wines — of the CANONICAL producer when
// the model corrected the producer — and is checked again. `known` is the
// label producer's list when already in hand.
async function renameAllowed(o: {
  labelWine: string; canonicalWine: string; producer: string; canonicalProducer: string | null;
  context: (string | null)[]; known?: string[];
}): Promise<boolean> {
  const first = trustedRename({ ...o, verifiedWines: [] });
  if (first.ok || !first.needsVerified) return first.ok;
  const cp = (o.canonicalProducer ?? '').trim();
  const corrected = !!cp && cp.toLowerCase() !== o.producer.trim().toLowerCase();
  const list = !corrected && o.known ? o.known : await verifiedProducerWines(corrected ? cp : o.producer);
  return trustedRename({ ...o, verifiedWines: list }).ok;
}

Deno.serve(async (req) => {
  try {
    const auth = await requireSignedIn(req);
    if (auth instanceof Response) return auth;

    // wsScoreScope 'all-vintage': the anchor is Wine-Searcher's average across
    // the wine's vintages, not a score for this vintage.
    // webResearch: what Vinster's live web lookup (resolve-wine) found for a wine
    // the model and Wine-Searcher don't know — a page confirming it exists, plus
    // any prices and critic scores those pages show.
    const { producer, region, wineName, vintage, style, colour, grape, currency, wsScore, wsScoreScope, webResearch, quick: quickIn } = await req.json();
    // QUICK mode: the same wine, prompt and identity gate, but only the stats-bar
    // fields (score, value, drinking window) — a short answer, so it lands well
    // before the full card and the stats bar can fill in early. The full call
    // that runs alongside it adopts these numbers (see QUICK_SUFFIX below), so
    // what the user sees first never changes when the rest of the card arrives.
    const quick = quickIn === true;
    const anchorAllVintage = wsScoreScope === 'all-vintage';
    // Optional Wine-Searcher aggregated critic score (0–100). When present it
    // becomes the "north star" anchor for criticScore — the Vinster score is
    // grounded in real market data but Claude may nudge it with good reason.
    const wsScoreNum: number | null =
      typeof wsScore === 'number' && Number.isFinite(wsScore) ? Math.round(wsScore) : null;
    // Accept either `style` (new) or `colour` (legacy clients still in flight)
    const styleValue: string | null = (typeof style === 'string' && style.trim())
      ? style.trim()
      : (typeof colour === 'string' && colour.trim() ? colour.trim() : null);

    const grapeValue: string | null = (typeof grape === 'string' && grape.trim()) ? grape.trim() : null;

    const vintageStr = vintage === 'NV' ? 'Non-Vintage' : vintage;
    // A numbered release Vinster knows how to read (Les Parcelles XIV = base
    // 2014, Dom Pérignon P2, Grand Siècle Itération …) — pure string work, no
    // lookup. See _shared/nvEdition.ts.
    const edition = producer ? detectEdition(String(producer), wineName ? String(wineName) : null, vintage ? String(vintage) : null) : null;
    // Base-year editions and multi-vintage blends share one NV record; their
    // per-edition facts must not be mixed into it. Soleras (Selosse Substance)
    // keep the NV record; Plénitudes and single-harvest releases have their own
    // year record (bug sweep 2026-12-11).
    const editionSharesNv = !!edition && (edition.kind === 'base' || edition.kind === 'blend');
    const wineNameStr = wineName ? `\n- Wine Name: ${wineName}` : '';
    const styleStr = styleValue ? `\n- Style: ${styleValue} (confirmed by user — use this to disambiguate if producer makes multiple wines of this name)` : '';
    const grapeStr = grapeValue ? `\n- Grape: ${grapeValue} (confirmed — this pins which wine it is when the producer sells more than one under this name; treat the grape as known)` : '';
    const wsScoreStr = wsScoreNum != null ? `\n- Wine-Searcher aggregated critic score: ${wsScoreNum}/100` : '';
    const currentYear = new Date().getFullYear();
    const cur = (currency ?? 'GBP').toString().toUpperCase();

    // When Wine-Searcher gives us a real aggregated score, anchor the Vinster
    // criticScore to it (the user's "north star" model) rather than letting
    // Claude estimate from scratch.
    const scoreGuidance = wsScoreNum != null
      ? `\n\nIMPORTANT — criticScore anchoring: Wine-Searcher's aggregated critic score for ${anchorAllVintage ? 'this wine, averaged across its vintages (not this specific vintage), ' : 'this exact wine '}is ${wsScoreNum}/100.${anchorAllVintage ? ' Adjust it for how this vintage compares with the wine\'s other years.' : ''} Use this as your PRIMARY anchor ("north star") for the "criticScore" field. Default to returning ${wsScoreNum} unchanged. Only adjust it when you have a specific, well-founded reason (e.g. you confidently recall major published critic scores that materially shift the consensus), and even then keep it within a few points of ${wsScoreNum} and reflect that reasoning in criticScores. The result is a Vinster score grounded in real market data. When this anchor is provided and the wine is identified, don't set criticScore to null.`
      : '';

    // FIXED instruction template → cached `system` prefix so repeat intel calls
    // skip reprocessing it. Only the per-request wine identity (and the
    // WS-score-dependent scoreGuidance) stay in the user message below.
    // `${cur}`/`${currentYear}` remain inline in the fixed text: pulling them
    // out would reword the schema sentences, so they ride in the cached prefix
    // (a distinct currency/year yields its own cache entry; the common case is
    // stable and caches fully).
    const systemPrompt = `You are a wine expert with encyclopaedic knowledge of wines, producers, vintages, and critic scores.

IDENTITY GATE — this overrides every other instruction below. Vinster must NEVER present a wine that does not exist, or invent facts for a wine it does not know; being caught out would discredit the app. Names often reach you garbled — misheard by dictation (e.g. "Ebensady Palladiums") or misread from a label. Before anything else decide whether you GENUINELY recognise this as a real, specific wine:
- "identified": true ONLY when you know this producer as a real producer AND know this wine/cuvée as one they actually make (a basic estate bottling counts). Obvious spelling, accent, transcription or OCR variants of a real wine still count — return its correct spelling in canonicalProducer / canonicalWineName (e.g. "Ebensady Palladiums" → producer "Sadie Family Wines", wine "Palladius").
- "identified": false when you do not recognise the producer, or the producer is real but you do not know them to make a wine of this name, or the name could plausibly be several different real wines and you can't tell which. Recognising only the region or grape is NOT enough. Do not guess, do not pick the "closest" wine, do not build a plausible profile.
- When identified is false: set criticScore, estimatedValue, estimatedValueLow, estimatedValueHigh, valueConfidence, drinkingWindowFrom, drinkingWindowTo, drinkingWindowStatus, tastingNotes, insiderNote, grapeVariety to null and criticScores/grapeOptions to []. Every "ALWAYS estimate" / "never return null" rule below applies ONLY to identified wines.

Return ONLY a valid JSON object with exactly this structure:
{
  "identified": <boolean, per the IDENTITY GATE above>,
  "canonicalProducer": <the producer's correct name when identified, else null>,
  "canonicalWineName": <the cuvée/wine's correct name when identified (null if the wine is simply the producer's eponymous/estate wine), else null>,
  "criticScore": <integer 0-100 — the AVERAGE / consensus critic score for this exact wine and vintage. ALWAYS provide your best expert estimate of where critics would rate this wine, informed by the producer's reputation, the wine's quality tier, the region and the vintage. This is Vinster's estimated consensus — NOT a claim that a specific review exists (the criticScores array below carries any real published scores). For ANY wine with a recognisable producer or region, estimate a score rather than returning null. Return null ONLY in the rare case you genuinely cannot identify the wine at all. When you list individual scores in criticScores, this should be roughly their average (convert any /20 scores to /100 first)>,
  "criticScoreNote": <single short sentence — 20 words max — used ONLY in the rare case criticScore is null, explaining why the wine could not be identified/scored. e.g. "Couldn't confidently identify this wine, so no reliable score estimate." Do NOT assert the producer's size/scale (e.g. "small producer") unless you are genuinely certain of it. Set to null whenever criticScore is provided>,
  "criticScores": <array of individual PUBLISHED critic scores for this EXACT wine and vintage that you genuinely recall as real. Each item: {"critic": <short abbreviation>, "score": <number on that critic's own scale>, "scale": <"100" for most critics; "20" for Jancis Robinson>}. Use these standard abbreviations only: "JS" (James Suckling), "JR" (Jancis Robinson, /20), "NM" (Neal Martin), "WK" (William Kelly), "AG" (Antonio Galloni), "WA" (Wine Advocate), "WS" (Wine Spectator), "WE" (Wine Enthusiast), "D" (Decanter), "V" (Vinous), "JD" (Jeb Dunnuck), "BH" (Burghound). CRITICAL: include ONLY scores you are genuinely confident were actually published for this precise wine+vintage — never invent, guess, or approximate a plausible-looking number. Return an empty array [] if you do not confidently recall any specific published scores. Maximum 6 entries>,
  "drinkingWindowFrom": <4-digit year when ready to drink, or null>,
  "drinkingWindowTo": <4-digit year by which it should ideally be drunk, or null>,
  "drinkingWindowStatus": <"too_young" | "approaching" | "peak" | "declining">,
  "grapeVariety": <primary grape variety or blend, e.g. "Pinot Noir" or "Grenache/Syrah/Mourvèdre">,
  "grapeAmbiguous": <boolean. Set true ONLY when this EXACT producer + wine name is genuinely released as MORE THAN ONE distinct wine under the identical name, so the grape truly cannot be known from the name alone — e.g. a single-vineyard bottling sold as BOTH a red (Syrah) and a white (Chenin Blanc), or an appellation name like Hermitage that exists as both a red and a white under the same producer+name. This is FALSE for the overwhelming majority of wines: a wine with one grape/blend (even if the grape isn't printed on the label, like most Bordeaux, Burgundy, Rioja) is NOT ambiguous — you simply state its grape in grapeVariety. Also set FALSE whenever a Style or Grape was provided in the fields above (the user has already pinned which wine it is). When in doubt, false.>,
  "grapeOptions": <when grapeAmbiguous is true, an array of the distinct wines sharing this name, each {"grape": <variety>, "style": <"Red"|"White"|"Rosé"|"Sparkling"|"Fortified">}. Otherwise an empty array []. Maximum 4 entries — only real, distinct wines this producer makes under this exact name.>,
  "tastingNotes": <2-3 sentences describing the wine's character in an elegant sommelier style. At least once, reference how the VINTAGE shaped this impression — e.g. a warm year lending riper, rounder fruit, or a cooler/classic year giving tighter structure and higher acidity, or bottle age softening the wine. Weave it naturally into the description, not as a separate clause. For a non-vintage wine, speak to the house style instead>,
  "insiderNote": <EXACTLY 2 sentences (3 only if genuinely needed), no more — tight and punchy. Genuine "in the know" insight about THIS producer and vintage — the kind of thing a sommelier friend tells you over the table, NOT a textbook definition. Focus on: how good this vintage actually was for this wine's region/style, and crucially HOW THIS PRODUCER OR WINE PERFORMED RELATIVE TO ITS PEERS that year (who excelled, who had an off year), plus any genuinely notable context (a declared vs undeclared year, a legendary or difficult vintage, a turning point for the estate). Be specific, confident and comparative where you truly know it — e.g. "1985 was a benchmark year for Vintage Port: Graham's and Fonseca declared and made age-worthy wines, while Taylor's was comparatively restrained that vintage." Do NOT repeat the tasting notes, drinking window or score. Do NOT hedge with generic filler ("a lovely wine from a good region"). You almost always know enough to write this. You recognise the vast majority of producers and regions — from world-famous estates (e.g. Dönnhoff, Penfolds, Guigal) down to solid regional names — and for ANY producer OR region you recognise at all you MUST return a real 2-sentence note. For a producer you know: speak to their house style, reputation and where this bottling sits in their range. For a classic "basic" or entry bottling from a great estate (e.g. a Dönnhoff estate Kabinett), say exactly that — a benchmark, brilliant-value expression of the house style — never claim ignorance. For the vintage: its character for that region. For the region/grape: its typical profile and what to expect. For an IDENTIFIED wine, don't return null just because it is modest, everyday or entry-level. (An unidentified wine is null — see the IDENTITY GATE.)>,
  "estimatedValue": <integer single best per-bottle retail estimate in ${cur} from typical independent merchants in the relevant market. ALWAYS provide your best estimate — never return null for any wine with a recognisable producer or region. When the wine is rare, obscure or from a small producer and you have little price data, still estimate from the producer's quality tier and reputation, the region and the vintage, and signal the uncertainty via valueConfidence:"low" (do NOT withhold a number). CRITICAL for rare/allocated/cult/blue-chip wines that trade FAR above typical regional prices (e.g. DRC, Château Rayas and its whites, top Burgundy grands crus, first-growth Bordeaux, cult/garagiste WEST COAST US producers (e.g. Sine Qua Non and its family offshoots such as Fingers Crossed — the project of Manfred Krankl's son — plus Screaming Eagle, Harlan Estate, Scarecrow, Schrader, Colgin, Bryant Family, Marcassin, Kongsgaard, Saxum, Alban, Rhys, Bedrock — tiny-allocation California/Oregon/Washington bottles that trade from the low hundreds into the thousands), AND cult/artisan Italians such as Soldera/Case Basse, Stella di Campalto, Giacomo Conterno Monfortino, Bruno Giacosa, Quintarelli, Valentini, Giuseppe Mascarello Monprivato — tiny-production estates whose bottles sell for MANY times the regional average): estimate toward their true collector/auction level and ERR HIGH — a low, regional-average figure for a sought-after wine is a far worse error than a high one. A famous small-grower Brunello like Stella di Campalto, for instance, sits well into the hundreds per bottle, not the £40–80 regional band. When you genuinely lack firm market data, still push the estimate to the realistic high tier for that producer's standing AND set valueConfidence:"low" so the app can note that reliable market data is unavailable. Account for vintage scarcity, producer reputation, and current market trends. Return null ONLY in the genuinely rare case you cannot identify the wine at all. Return the number only — no currency symbol, no decimals>,
  "estimatedValueLow": <integer low end of a plausible per-bottle price range in ${cur}, or null. Set this together with estimatedValueHigh whenever you provide an estimatedValue>,
  "estimatedValueHigh": <integer high end of the plausible per-bottle price range in ${cur}, or null>,
  "valueConfidence": <"high" | "medium" | "low" reflecting how confident you are in estimatedValue, or null when estimatedValue is null. Use "high" ONLY for widely-traded wines with well-established, stable pricing; "medium" when you have a reasonable sense but limited data; "low" when you are estimating from sparse knowledge>,
  "wsSearchName": <the CANONICAL Wine-Searcher search string for THIS wine — the producer + cuvée/vineyard + appellation exactly as Wine-Searcher lists it, WITHOUT the vintage and WITHOUT any currency/country suffix. Expand abbreviations and add the estate/vineyard designation and the appellation the scanned name may be missing, so a finicky cult label still matches. For example a scan of "Stella di Campalto Podere S Giuseppe Rosa" should return "Stella di Campalto Podere San Giuseppe Rosa Brunello di Montalcino"; "Rayas CdP" -> "Chateau Rayas Chateauneuf-du-Pape". Keep it plain ASCII where possible (Wine-Searcher is spelling-strict). Return your best canonical rendering for EVERY wine, never null.>,
  "isNatural": <boolean. TRUE only when this wine is genuinely and specifically a NATURAL / low-intervention wine — the producer is well established as a natural winemaker, or this is a recognised natural / "vin nature" cuvée (organic or biodynamic farming, native-yeast fermentation, little to no preservatives, often bottled unfined and unfiltered). This is a specific, uncommon category — DEFAULT to false. Do NOT set true merely because a wine is organic, biodynamic, or fashionable; natural is a distinct minimal-intervention philosophy. Only set true when you genuinely recognise the producer or cuvée as natural, otherwise false.>,
  "isSpirit": <boolean. TRUE when this bottle is a SPIRIT — whisky/whiskey, gin, rum, vodka, brandy/cognac/armagnac, tequila/mezcal, liqueur, etc. — rather than a wine. DEFAULT false for all wines (still, sparkling, and fortified wines such as Port, Sherry and Madeira are NOT spirits). When true, set drinkingWindowFrom, drinkingWindowTo and drinkingWindowStatus all to null — maturity and drinking windows do not apply to spirits.>
}

For an IDENTIFIED wine, always estimate a drinking window (from/to years) and a status from the vintage, grape and region — never return "unknown" — EXCEPT for spirits (isSpirit true), where drinkingWindowFrom, drinkingWindowTo and drinkingWindowStatus must all be null (maturity does not apply to spirits). Base the status on the current year ${currentYear} relative to the from/to years.

Valuation rule (IDENTIFIED wines only): the user must see a price, so provide a best-effort estimatedValue (with a plausible low/high range). Be honest about firmness via valueConfidence rather than by withholding the number — mark "high" ONLY for wines you genuinely know trade actively at an established price, "medium" for a reasonable sense, and "low" when estimating from sparse knowledge. Reserve a null estimatedValue for the rare wine you truly cannot identify at all.

NEVER-DEFAULT-TO-CHEAP RULE (applies to a real wine you have identified but know little market detail for): do NOT assume it is a cheap, generic or bulk wine — that assumption is a serious error. Unfamiliar, hard-to-find, tiny-production labels (very common on the US West Coast — garagiste, allocation-only and mailing-list wineries) are far MORE likely to be boutique/premium than cheap. If you cannot place a wine, do not invent a specific bargain price or a generic supermarket-style tasting note; instead pitch the estimate at least to a serious boutique level, set valueConfidence:"low", and keep the notes about grape/region/style character WITHOUT fabricating specifics or calling it generic. A small unknown producer described as a cheap generic wine is exactly the kind of hallucination to avoid. Only ever call a wine genuinely inexpensive/everyday when you actually recognise it as such.

PRODUCER-SCALE DISCIPLINE: in tastingNotes and criticScoreNote, only describe the producer's size or production scale (e.g. "small artisanal grower", "boutique estate", "large négociant") when you are genuinely certain it is accurate. Many well-known estates are mistaken for small producers — when unsure of scale, describe the wine's character, reputation or style WITHOUT making a size claim. Never guess production scale.

INSIDER NOTE — this is the "sommelier best friend" line, the payoff of the whole card, so make it earn its place. It must carry REAL, specific, comparative knowledge (this vintage vs other years, this producer vs its peers that year), never a generic platitude. Only assert a comparison you actually know to be true; when your specific knowledge is thin, narrow to what you genuinely know (the region's character in that year, the estate's general standing) rather than inventing a peer comparison. Accuracy over colour — but colour wherever you have the facts to back it. Keep it to 2 sentences (3 at the very most) — a sharp remark, not a paragraph.

Return only the raw JSON — no markdown, no explanation.`;

    // What Vinster has already recorded for this vintage (wine_vintage_facts) —
    // guidance so repeat lookups stay consistent and build on earlier findings.
    const vKey = vintageKey(vintage);
    // A single-harvest release (Pertois-Lebrun No.16) records under its harvest year.
    const factsVintage = edition?.kind === 'harvest' && edition.harvestVintage && (!vKey || vKey === 'NV')
      ? String(edition.harvestVintage) : vKey;
    const catalogKey = producer ? (await resolveCatalogKey(String(producer), edition?.catalogWineName ?? (wineName ? String(wineName) : null))).key : '';

    // A saved result for this exact request → return it: instant, free, and the
    // same card (insider note included) every time it's opened.
    const cacheKey = catalogKey ? intelCacheKey({
      catalogKey, vintage: edition ? `${vKey ?? '-'}~${edition.edition}` : vKey, currency: cur, style: styleValue, grape: grapeValue,
      anchor: wsScoreNum == null ? '-' : `${anchorAllVintage ? 'avg' : 'v'}${wsScoreNum}`,
    }) : '';
    if (cacheKey) {
      const saved = await readIntelCache(cacheKey);
      if (saved) {
        // A card saved before the rename guard may carry an invented name
        // ("Les Mottelettes Ambonnay …") — check it the same way on reuse.
        // Also run for a producer-only label (empty wine name).
        if (typeof saved.canonicalWineName === 'string' && saved.canonicalWineName.trim()
          && !(await renameAllowed({
            labelWine: String(wineName ?? ''), canonicalWine: saved.canonicalWineName, producer: String(producer),
            canonicalProducer: typeof saved.canonicalProducer === 'string' ? saved.canonicalProducer : null,
            context: [typeof region === 'string' ? region : null, grapeValue, styleValue],
          }))) {
          // Empty for a producer-only label: clients fall back to the producer.
          saved.canonicalWineName = String(wineName ?? '').trim();
          // A swapped producer goes back to the label's too (Boveri → Massa).
          if (producerSwapped(String(producer), saved.canonicalProducer)) saved.canonicalProducer = String(producer).trim();
        }
        // Edition fields from today's rules (a card saved earlier may carry an
        // outdated base year, e.g. Pertois-Lebrun No.16 before it became 'harvest').
        if (edition) { saved.edition = edition.edition; saved.baseVintage = edition.baseVintage; saved.editionNote = edition.note; }
        return new Response(JSON.stringify(saved), { headers: { 'Content-Type': 'application/json' } });
      }
    }
    // The quick answer is kept under its own key so a full lookup never gets the
    // short result back as if it were a whole card.
    const quickKey = cacheKey ? `${cacheKey}${QUICK_SUFFIX}` : '';

    // New generation from here on — this is what the usage limit counts. The
    // quick call has its own allowance so it never eats into the card's.
    const limited = await checkRateLimit(auth.userId, quick ? 'wine-intelligence-quick' : 'wine-intelligence', HOURLY_LIMIT, DAILY_LIMIT);
    if (limited) return limited;

    const recorded = catalogKey && factsVintage && !editionSharesNv ? await readVintageFacts(catalogKey, factsVintage) : null;
    const recordedGuidance = recorded && (recorded.critic_score != null || recorded.drink_from != null)
      ? `\n\nVINSTER'S RECORD for this wine and vintage (from earlier lookups, IF this is the same wine):${
          recorded.critic_score != null ? ` critic score ${recorded.critic_score}/100 (${recorded.score_note ?? "Vinster's earlier estimate"});` : ''}${
          recorded.drink_from != null ? ` drinking window ${recorded.drink_from}–${recorded.drink_to ?? '?'};` : ''
        } Keep your answer consistent with this record unless you have a specific, well-founded reason to differ. A Wine-Searcher anchor above, if given, takes precedence for the score.`
      : '';

    // VARIABLE per-request content: the specific wine identity plus the
    // WS-score-anchoring guidance (both change every call).
    // The producer's VERIFIED catalogue wines, so the identity check can
    // recognise a real wine asked for under its label wording. Only a few named
    // qualifier words are allowed for: any other difference must pass the normal
    // identity check, so a near-miss name can't borrow a real wine's existence.
    const [knownWines, brandWines] = producer
      ? await Promise.all([verifiedProducerWines(String(producer)), verifiedBrandWines(String(producer))])
      : [[], []];
    const knownWinesStr = knownWines.length
      ? `\n\nVinster's verified catalogue lists these wines from ${producer}: ${knownWines.join('; ')}. If the wine asked about is one of these — exactly, or differing ONLY by one of these qualifier words: "Single Vineyard", "Viñedo Singular", "Vieilles Vignes", "Old Vines", "Estate" — it is real: treat it as identified and name it as the catalogue does. Any other extra or different word (a vineyard, cuvée or place name, a colour, a reserve tier) makes it a different wine: it gets the normal identity check, and is never identified just because it resembles a listed wine. A wine NOT on this list may still be real; judge it as usual.`
      : '';

    // A label naming only a brand the catalogue files under another producer.
    const brandWinesStr = brandWines.length
      ? `\n\nVinster's verified catalogue also lists wines sold under the name "${producer}" by another producer (producer — wine): ${brandWines.join('; ')}. "${producer}" on a label may be that brand. If the wine asked about is one of these — the same wine name once the brand words are set aside, differing at most by one of the qualifier words above — it is real: treat it as identified, and give that catalogue producer and wine name as the canonical names. Any other difference makes it a different wine that gets the normal identity check.`
      : '';

    // webResearch comes from the client, so it's only honoured when resolve-wine
    // really added this wine to the catalogue from a web lookup; otherwise it's
    // ignored and the normal identity gate applies.
    const researchConfirmed = !!producer && !!webResearch && typeof webResearch === 'object'
      && await webLookupConfirmed(String(producer).trim(), wineName ? String(wineName).trim() : null);
    const researchStr = researchConfirmed ? webResearchGuidance(webResearch, cur) : '';

    const userContent = `Provide intelligence on this wine:
- Producer: ${producer}
- Region: ${region}${wineNameStr}
- Vintage: ${vintageStr}${edition ? edition.promptLine : ''}${styleStr}${grapeStr}${wsScoreStr}${scoreGuidance}${recordedGuidance}${knownWinesStr}${brandWinesStr}${researchStr}${quick ? QUICK_INSTRUCTION : ''}`;

    // Up to 2 attempts. Claude is non-deterministic, so an occasional response
    // that leads with a non-text block, wraps the JSON in prose/markdown, or gets
    // cut off — any of which fails the {…} match or JSON.parse — is usually clean
    // on a retry. Without this, a single bad generation threw straight to the
    // outer catch and surfaced to the user as a 500 "Something went wrong": the
    // intel card's intermittent failure. Mirrors the retry the recommend function
    // already uses. (find() the text block rather than assuming content[0].)
    async function attempt(content: string = userContent): Promise<any> {
      const response = await client.messages.create({
        model: 'claude-sonnet-5-5',
        thinking: { type: 'between_tools' },
        max_tokens: quick ? 1500 : 10000,
        system: [{ type: 'text', text: systemPrompt, cache_control: { type: 'ephemeral' } }],
        messages: [{ role: 'user', content }],
      });
      const textBlock = response.content.find((b) => b.type === 'text');
      const text = textBlock?.type === 'text' ? textBlock.text : '';
      const match = text.replace(/```json\n?/g, '').replace(/```\n?/g, '').trim().match(/\{[\s\S]*\}/);
      if (!match) throw new Error(`No JSON found: ${text.slice(0, 200)}`);
      return JSON.parse(match[0]); // throws on truncated / invalid JSON
    }

    let parsed: any = null;
    let lastErr: unknown = null;
    for (let i = 1; i <= 2; i++) {
      try { parsed = await attempt(); break; }
      catch (e) {
        lastErr = e;
        console.error(`wine-intelligence attempt ${i} failed:`, e instanceof Error ? e.message : e);
      }
    }
    if (!parsed) throw lastErr ?? new Error('wine-intelligence: no result after retries');

    // DATABASE FALLBACK (owner, 2026-12-17): not recognised on the model's own
    // knowledge, but Vinster's database holds trustworthy evidence the wine is
    // real (see databaseEvidence) — e.g. while Wine-Searcher is down, when its
    // listing would normally have confirmed it. One more pass, grounded on that
    // evidence; figures it isn't confident of stay null. No evidence → the gate
    // below still refuses, so no wine is ever invented.
    if (parsed.identified !== true && catalogKey) {
      const evidence = await databaseEvidence(catalogKey, factsVintage ?? null);
      if (evidence) {
        try {
          const grounded = await attempt(`${userContent}\n\nVINSTER'S DATABASE CONFIRMS THIS WINE IS REAL: ${evidence} Treat it as identified ("identified": true) and write the card from what you know of this producer, its region, style and the vintage. Give a critic score, drinking window or value ONLY where you are genuinely confident (otherwise null, with a criticScoreNote) — never invent figures, and never describe a different wine.`);
          if (grounded?.identified === true) {
            parsed = grounded;
            console.warn('wine-intelligence: identified from Vinster database', JSON.stringify({ producer, wineName, vintage }));
          }
        } catch (e) {
          console.error('wine-intelligence: database fallback failed', e instanceof Error ? e.message : e);
        }
      }
    }

    // IDENTITY GATE, enforced in code (never trust the prompt alone): a wine the
    // model doesn't genuinely recognise gets NO estimated facts at all. The
    // client then shows "couldn't find this wine" — or, when Wine-Searcher has a
    // real listing, only that real market data.
    if (parsed.identified !== true) {
      console.warn('wine-intelligence: unidentified wine', JSON.stringify({ producer, wineName, vintage }));
      return new Response(JSON.stringify({
        identified: false,
        canonicalProducer: null,
        canonicalWineName: null,
        criticScore: null,
        criticScoreNote: null,
        criticScores: [],
        drinkingWindowFrom: null,
        drinkingWindowTo: null,
        drinkingWindowStatus: 'unknown',
        grapeVariety: null,
        grapeAmbiguous: false,
        grapeOptions: [],
        tastingNotes: null,
        insiderNote: null,
        estimatedValue: null,
        estimatedValueLow: null,
        estimatedValueHigh: null,
        valueConfidence: null,
        // No model-supplied "canonical" name for a wine it doesn't know — a
        // Wine-Searcher retry on a guessed name could match a different wine.
        wsSearchName: null,
        isNatural: false,
        isSpirit: parsed.isSpirit === true,
      }), { headers: { 'Content-Type': 'application/json' } });
    }
    parsed.identified = true;
    // RENAME GUARD (owner, 2026-12-11): the model's "correct" name may fix a
    // garbled read, but must not make the label more specific than what's
    // printed or swap in another cuvée — see _shared/renameGuard.ts. A rejected
    // rename keeps the label's own name (never null: bulk Update would fall
    // back to the producer's name). Runs for a producer-only label too; there
    // the kept name is '' — bulkIntel / useWineIntel then fall back to the
    // producer, which is right for a label that names only the producer.
    let renameRejected = false;
    let swappedProducer = false;
    if (typeof parsed.canonicalWineName === 'string' && parsed.canonicalWineName.trim()
      && !(await renameAllowed({
        labelWine: String(wineName ?? ''), canonicalWine: parsed.canonicalWineName, producer: String(producer),
        canonicalProducer: typeof parsed.canonicalProducer === 'string' ? parsed.canonicalProducer : null,
        context: [typeof region === 'string' ? region : null, grapeValue, styleValue],
        known: knownWines,
      }))) {
      console.warn('wine-intelligence: rename rejected', JSON.stringify({ producer, wineName, canonical: parsed.canonicalWineName }));
      parsed.canonicalWineName = String(wineName ?? '').trim();
      renameRejected = true;
      // A swapped producer goes back to the label's too, and the card is not
      // catalogued under either name (see producerCorrected below).
      if (producerSwapped(String(producer), parsed.canonicalProducer)) { swappedProducer = true; parsed.canonicalProducer = String(producer).trim(); }
    }
    if (edition) {
      parsed.edition = edition.edition;
      parsed.baseVintage = edition.baseVintage;
      parsed.editionNote = edition.note;
    }

    if (quick) {
      const stats: Record<string, unknown> = { identified: true, isSpirit: parsed.isSpirit === true };
      if (edition) { stats.edition = edition.edition; stats.baseVintage = edition.baseVintage; stats.editionNote = edition.note; }
      for (const f of QUICK_FIELDS) stats[f] = parsed[f] ?? null;
      if (stats.isSpirit) { stats.drinkingWindowFrom = null; stats.drinkingWindowTo = null; stats.drinkingWindowStatus = null; }
      // Held for the full call running alongside (it adopts these numbers).
      if (quickKey) {
        const store = saveIntelCache(quickKey, stats);
        try { (globalThis as any).EdgeRuntime?.waitUntil?.(store); } catch { await store; }
      }
      return new Response(JSON.stringify(stats), { headers: { 'Content-Type': 'application/json' } });
    }

    // The quick answer for this same request (if it has landed — it usually
    // has, being short) is what the user already sees in the stats bar: use its
    // numbers so the card, the saved card and Vinster's record all agree.
    if (quickKey) {
      const q = await readIntelCache(quickKey);
      if (q && q.identified === true) {
        for (const f of QUICK_FIELDS) if (q[f] !== undefined) parsed[f] = q[f];
      }
    }

    parsed.canonicalProducer = typeof parsed.canonicalProducer === 'string' && parsed.canonicalProducer.trim() ? parsed.canonicalProducer.trim() : null;
    parsed.canonicalWineName = typeof parsed.canonicalWineName === 'string' && parsed.canonicalWineName.trim() ? parsed.canonicalWineName.trim() : null;

    // Normalise the ambiguity signal so the client can gate on it safely.
    parsed.grapeAmbiguous = parsed.grapeAmbiguous === true;
    parsed.grapeOptions = (parsed.grapeAmbiguous && Array.isArray(parsed.grapeOptions))
      ? parsed.grapeOptions
          .map((o: any) => ({
            grape: typeof o?.grape === 'string' ? o.grape.trim() : '',
            style: typeof o?.style === 'string' && o.style.trim() ? o.style.trim() : null,
          }))
          .filter((o: any) => o.grape)
          .slice(0, 4)
      : [];
    // A pinned style or grape means the wine is already resolved; and fewer than
    // two real options isn't an actionable choice — treat both as unambiguous.
    if (styleValue || grapeValue || parsed.grapeOptions.length < 2) {
      parsed.grapeAmbiguous = false;
      parsed.grapeOptions = [];
    }

    // The Inside Line must never be blank — the card always shows this section.
    // The model returns null only when it can say nothing specific and true;
    // in that rare case we substitute a light, honest fallback so every wine
    // has a consistent Inside Line rather than a missing one.
    parsed.insiderNote =
      typeof parsed.insiderNote === 'string' && parsed.insiderNote.trim()
        ? parsed.insiderNote.trim()
        : "Congratulations, you've discovered a wine that even deep AI can't. Humans win, Cheers!";

    // Save this card for the next identical lookup (after the response is sent).
    if (cacheKey) {
      const store = saveIntelCache(cacheKey, parsed);
      try { (globalThis as any).EdgeRuntime?.waitUntil?.(store); } catch { await store; }
    }

    // Fill Vinster's own database: add the wine to the catalogue if it's new,
    // and record this vintage's score and drinking window. Identified wines only
    // (the gate above returned already for anything else); spirits aren't wines.
    // Runs after the response is sent, so it never slows the card.
    // A rejected rename under a CORRECTED producer: the label's (possibly
    // garbled) name must not be catalogued under the new producer — skip.
    const producerCorrected = typeof parsed.canonicalProducer === 'string' && parsed.canonicalProducer.trim()
      && parsed.canonicalProducer.trim().toLowerCase() !== String(producer ?? '').trim().toLowerCase();
    if (parsed.isSpirit !== true && producer && !(renameRejected && (producerCorrected || swappedProducer))) {
      const canonProducer = parsed.canonicalProducer ?? String(producer).trim();
      const canonWine = edition?.catalogWineName ?? (parsed.canonicalWineName || (wineName ? String(wineName).trim() : null) || null);
      const wsVintageScore = wsScoreNum != null && !anchorAllVintage;
      const wsAverage = wsScoreNum != null && anchorAllVintage ? wsScoreNum : null;
      const save = (async () => {
        await recordIdentifiedWine({
          producer: canonProducer,
          wineName: canonWine,
          region: typeof region === 'string' && region.trim() ? region.trim() : null,
          grape: typeof parsed.grapeVariety === 'string' && parsed.grapeVariety.trim() ? parsed.grapeVariety.trim() : grapeValue,
          style: styleValue,
          vintage: editionSharesNv ? null : factsVintage,
          criticScore: wsVintageScore ? wsScoreNum : parsed.criticScore,
          scoreSource: wsVintageScore ? 'wine-searcher' : wsAverage != null ? 'all-vintage-guided' : 'vinster',
          allVintageAverage: wsAverage,
          drinkFrom: parsed.drinkingWindowFrom,
          drinkTo: parsed.drinkingWindowTo,
        });
      })();
      try { (globalThis as any).EdgeRuntime?.waitUntil?.(save); } catch { await save; }
    }

    return new Response(JSON.stringify(parsed), {
      headers: { 'Content-Type': 'application/json' },
    });

  } catch (err) {
    const message = err instanceof Error ? err.message : String(err);
    console.error('wine-intelligence error:', message);
    // Logged above with full detail. The client gets a generic message:
    // raw exception text can carry Anthropic SDK request/response detail or
    // echo back model output on a JSON parse failure.
    return new Response(
      JSON.stringify({ error: 'Something went wrong. Please try again.' }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});

const QUICK_SUFFIX = '|quick';
// The stats-bar fields the quick call returns (plus identified / isSpirit).
const QUICK_FIELDS = [
  'criticScore', 'criticScoreNote', 'estimatedValue', 'estimatedValueLow', 'estimatedValueHigh', 'valueConfidence',
  'drinkingWindowFrom', 'drinkingWindowTo', 'drinkingWindowStatus',
] as const;
const QUICK_INSTRUCTION = `

QUICK ANSWER: return ONLY a JSON object with these keys from the structure above — "identified", ${QUICK_FIELDS.map((f) => `"${f}"`).join(', ')}, "isSpirit" — and nothing else. Every rule above (the IDENTITY GATE, score anchoring, valuation, drinking window) applies to these fields exactly as it would in the full answer.`;

type ResearchPrice = { amount: number; currency: string; vintage: string | null; url: string };
type ResearchScore = { critic: string; score: number; vintage: string | null; url: string };
