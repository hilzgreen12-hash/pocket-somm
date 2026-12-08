import Anthropic from 'npm:@anthropic-ai/sdk';
import { requireSignedIn } from '../_shared/auth.ts';
import { checkRateLimit } from '../_shared/rateLimit.ts';
import { HOUSE_RULES } from '../_shared/houseRules.ts';
import { GLASSWARE_RULES, OLD_CORK_RULE } from '../_shared/glassware.ts';

const client = new Anthropic({ apiKey: Deno.env.get('ANTHROPIC_API_KEY')! });

const HOURLY_LIMIT = 90;
const DAILY_LIMIT = 400;

// Generate "how to serve THIS wine" on demand for a cellar wine card: serving
// temperature, decanting, glassware, plus a wine style to enjoy before (aperitif)
// and after (digestif). No dish context — this is about the wine itself.
function buildPrompt(w: { producer?: string; wineName?: string; region?: string; vintage?: string; grape?: string; style?: string; decantTime?: string }): string {
  const identity = [w.producer, w.wineName, w.vintage].filter(Boolean).join(' ')
    + [w.region ? `, ${w.region}` : '', w.grape ? ` (${w.grape})` : '', w.style ? ` — ${w.style}` : ''].join('');
  return `You are a world-class sommelier. Give concise, practical serving guidance for this specific wine.

Wine: ${identity}
${w.decantTime ? `\nTime available before serving (the user's words): "${w.decantTime}". Your decanting advice must fit within it; if the wine would ideally need longer, say so and give the best option within their time.\n` : ''}
Return ONLY valid JSON with this structure:
{
  "temperature": "ideal serving temperature as a short range only, e.g. '16–18°C'",
  "temperatureReason": "1 short sentence why that temperature suits THIS wine",
  "decant": "a short headline, max 4 words, e.g. 'Decant 45 min' or 'No decant'",
  "decantReason": "1 short sentence why (for a very old bottle, also how to draw the cork — see OLD BOTTLES)",
  "glassware": "the glass, from the GLASSWARE list below, e.g. 'Burgundy Glass'",
  "glasswareReason": "1 short sentence why that glass suits it",
  "aperitif": {
    "style": "a lighter wine STYLE to serve BEFORE this wine, e.g. 'Crémant de Loire'",
    "reason": "1 short sentence why — a palate-friendly opener, nothing too heavy",
    "description": "1–2 sentences describing the KIND of wine to drink before this one (body, freshness, sweetness, bubbles, character) and why it leads into it. Do NOT name any wine, style, region, appellation, grape or producer."
  },
  "digestif": {
    "style": "a wine STYLE to serve AFTER this wine, e.g. 'LBV Port'",
    "reason": "1 short sentence why it follows this wine well",
    "description": "1–2 sentences describing the KIND of wine to drink after this one (body, richness, sweetness, character) and why it follows it well. Do NOT name any wine, style, region, appellation, grape or producer."
  }
}

${GLASSWARE_RULES}

${OLD_CORK_RULE}

Tailor every field to THIS wine's colour, body, age and style. Return raw JSON only. No markdown. No explanation.`;
}

// "Wider market" (wine card Serve tab, when the cellar has nothing suitable):
// three wine STYLES to buy for before/after this wine, each justified and with
// a typical retail price range. Styles, not invented bottles.
function buildMarketPrompt(w: { producer?: string; wineName?: string; region?: string; vintage?: string; grape?: string }, slot: 'before' | 'after', suggested: string, currency: string): string {
  const identity = [w.producer, w.wineName, w.vintage].filter(Boolean).join(' ') + (w.region ? `, ${w.region}` : '');
  return `You are a world-class sommelier. The user is opening ${identity} and wants something to drink ${slot === 'before' ? 'BEFORE it (an aperitif / opener)' : 'AFTER it (to follow it or finish the evening)'}. Vinster suggested: "${suggested}". They have nothing suitable in their cellar, so suggest three wine STYLES they could buy.

Return ONLY valid JSON:
{
  "styles": [
    {
      "style": "a specific wine style / appellation, e.g. 'Crémant de Bourgogne Blanc de Blancs' or '10-Year-Old Tawny Port'",
      "reason": "2 short sentences: why this style works ${slot === 'before' ? 'before' : 'after'} THIS wine, and what to look for when buying",
      "priceRange": "typical retail price per bottle in ${currency}, e.g. '£18–£30'"
    }
  ]
}

Exactly three styles, best first, giving the user a real choice (different price points or characters). Styles only — do not name individual producers or bottles. Price ranges must be realistic for ${currency} retail today. Raw JSON only. No markdown.`;
}

// "Classic Pairing Ingredients" (Serve tab): three proteins, three herbs &
// spices and three vegetables that pair classically with this wine. FOOD ONLY.
function buildIngredientsPrompt(w: { producer?: string; wineName?: string; region?: string; vintage?: string; grape?: string; style?: string }): string {
  const identity = [w.producer, w.wineName, w.vintage].filter(Boolean).join(' ')
    + [w.region ? `, ${w.region}` : '', w.grape ? ` (${w.grape})` : '', w.style ? ` — ${w.style}` : ''].join('');
  return `You are a world-class sommelier and chef. List the classic FOOD ingredients that pair with this specific wine.

Wine: ${identity}

Return ONLY valid JSON:
{
  "ingredients": [
    { "name": "one food ingredient in lower case, e.g. 'lamb', 'rosemary', 'porcini mushrooms'", "type": "protein" | "herb" | "vegetable" }
  ]
}

Exactly nine ingredients: three proteins (meat, poultry, game, fish, shellfish, cheese, eggs, tofu), three herbs, spices or seasonings (butter, cream, olive oil and other dairy or fats belong HERE when they are a key part of the pairing — e.g. 'brown butter' with a rich Chardonnay), three vegetables (plants only — mushrooms count as vegetables; NEVER butter, cream, cheese, oil or any other dairy or fat), best first within each group. Food only: NEVER a wine, grape, spirit, beer or any other drink, and never this wine itself. Single ingredients, not dishes. All names in lower case. Tailor them to THIS wine's colour, body, age and style. Raw JSON only. No markdown.`;
}

// Drinks never belong in the ingredients list (the model once returned the
// wine's own grape as a "protein"). Vinegars are food, so they're allowed.
const DRINK_RE = /\b(wine|wines|champagne|cava|prosecco|cr[eé]mant|sherry|port|madeira|marsala|vermouth|cognac|brandy|armagnac|calvados|whisk(e)?y|gin|vodka|rum|tequila|liqueur|beer|ale|lager|cider|sake|pinot|noir|chardonnay|riesling|syrah|shiraz|grenache|merlot|cabernet|sauvignon|malbec|tempranillo|sangiovese|nebbiolo|barbera|zinfandel|gamay|viognier|chenin|semillon|s[eé]millon|gew[uü]rztraminer|muscat|moscato|gr[uü]ner|albari[nñ]o|verdejo|mourv[eè]dre|carignan|cinsault|aglianico|primitivo|montepulciano|tannat|carm[eé]n[eè]re|pinotage|furmint|vermentino|marsanne|roussanne|torront[eé]s|blanc|rouge|ros[eé])\b/i;
// The app shows three groups only (Proteins, Herbs & Spices, Vegetables).
// Dairy and fats aren't vegetables — the model once put "butter" there — so
// butter, cream, oils etc. go with the seasonings, and cheese with proteins,
// whatever type the model gave.
// Not butter beans / butter lettuce / butter squash, nor milk thistle — those
// are vegetables and herbs.
const DAIRY_FAT_RE = /\b(butter(?!\s+(?:beans?|lettuce|squash))|beurre|cream|cr[eè]me fra[iî]che|ghee|lard|duck fat|goose fat|oil|yog(h)?urt|mascarpone|milk(?!\s+thistle))\b/;
const CHEESE_RE = /\b(cheese|parmesan|parmigiano|pecorino|grana padano|gruy[eè]re|comt[eé]|ch[eè]vre|brie|camembert|roquefort|stilton|cheddar|feta|ricotta|mozzarella|burrata|manchego|gorgonzola|taleggio|[eé]poisses|halloumi|paneer)\b/;
function ingredientType(name: string, given: 'protein' | 'herb' | 'vegetable' | null) {
  if (CHEESE_RE.test(name)) return 'protein';
  if (DAIRY_FAT_RE.test(name)) return 'herb';
  return given;
}

function isDrink(name: string, grape?: string): boolean {
  const n = name.toLowerCase();
  if (/vinegar/.test(n)) return false;
  if (grape && grape.trim() && n.includes(grape.trim().toLowerCase())) return true;
  return DRINK_RE.test(n);
}

Deno.serve(async (req) => {
  try {
    const auth = await requireSignedIn(req);
    if (auth instanceof Response) return auth;
    const limited = await checkRateLimit(auth.userId, 'wine-serving-suggestion', HOURLY_LIMIT, DAILY_LIMIT);
    if (limited) return limited;

    const body = await req.json();
    const { producer, wineName, region, vintage, grape, style, decantTime } = body;
    if (typeof producer !== 'string' && typeof wineName !== 'string') {
      return new Response(JSON.stringify({ error: 'wine identity required' }), { status: 400, headers: { 'Content-Type': 'application/json' } });
    }

    if (body.mode === 'ingredients') {
      const r = await client.messages.create({
        system: HOUSE_RULES,
        model: 'claude-haiku-4-5-20251001',
        max_tokens: 800,
        messages: [{ role: 'user', content: buildIngredientsPrompt({ producer, wineName, region, vintage, grape, style }) }],
      });
      const t = r.content.find((b) => b.type === 'text')?.text ?? '';
      const m = t.match(/\{[\s\S]*\}/);
      const parsed = m ? JSON.parse(m[0]) : null;
      const ingredients = Array.isArray(parsed?.ingredients)
        ? parsed.ingredients
            .filter((x: any) => typeof x?.name === 'string' && x.name.trim())
            .map((x: any) => {
              // Normalise the type: 'Herb', 'spice', 'spices' → herb; drop anything unknown.
              const t = String(x.type ?? '').toLowerCase().trim();
              const given = /^(herb|spice|season)/.test(t) ? 'herb' : /^protein|^meat|^fish/.test(t) ? 'protein' : /^veg|^mushroom/.test(t) ? 'vegetable' : null;
              const name = String(x.name).trim().toLowerCase().slice(0, 40);
              const type = ingredientType(name, given);
              return type && !isDrink(name, grape) ? { name, type } : null;
            })
            .filter(Boolean)
            // Three per group at most.
            .filter((x: any, i: number, all: any[]) => all.slice(0, i).filter((y: any) => y.type === x.type).length < 3)
        : [];
      return new Response(JSON.stringify({ ingredients }), { headers: { 'Content-Type': 'application/json' } });
    }

    if (body.mode === 'market') {
      const slot = body.slot === 'after' ? 'after' : 'before';
      const suggested = String(body.suggested ?? '').slice(0, 200);
      const currency = String(body.currency ?? 'GBP').slice(0, 3).toUpperCase();
      const r = await client.messages.create({
        system: HOUSE_RULES,
        model: 'claude-sonnet-5-5',
        max_tokens: 1500,
        messages: [{ role: 'user', content: buildMarketPrompt({ producer, wineName, region, vintage, grape }, slot, suggested, currency) }],
      });
      const t = r.content.find((b) => b.type === 'text')?.text ?? '';
      const m = t.match(/\{[\s\S]*\}/);
      const parsed = m ? JSON.parse(m[0]) : null;
      const styles = Array.isArray(parsed?.styles) ? parsed.styles.filter((x: any) => x?.style && !/prosecco/i.test(JSON.stringify(x))).slice(0, 3) : [];
      return new Response(JSON.stringify({ styles }), { headers: { 'Content-Type': 'application/json' } });
    }

    const response = await client.messages.create({
      system: HOUSE_RULES,
      model: 'claude-haiku-4-5-20251001',
      max_tokens: 4000,
      messages: [{ role: 'user', content: buildPrompt({ producer, wineName, region, vintage, grape, style, decantTime: typeof decantTime === "string" ? decantTime.slice(0, 200) : undefined }) }],
    });

    const text = response.content.find((b) => b.type === 'text')?.text ?? '';
    const match = text.match(/\{[\s\S]*\}/);
    if (!match) throw new Error(`No JSON found: ${text.slice(0, 200)}`);
    const parsed = JSON.parse(match[0]);
    return new Response(JSON.stringify(parsed), { headers: { 'Content-Type': 'application/json' } });
  } catch (_err) {
    return new Response(JSON.stringify({ error: 'Something went wrong. Please try again.' }), { status: 500, headers: { 'Content-Type': 'application/json' } });
  }
});
