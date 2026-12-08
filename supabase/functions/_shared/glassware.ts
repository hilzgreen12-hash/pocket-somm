// Glass names and opening advice for serving suggestions (owner, 2026-12-08).
// One fixed list so the same glass is always called the same thing, based on
// Zalto's Denk'Art range but named generically (most users don't own Zalto).
// "Balance" left out: few people know it. Never a Champagne flute.
export const GLASS_NAMES = [
  'Burgundy Glass', 'Bordeaux Glass', 'Universal Glass', 'White Wine Glass',
  'Champagne Glass', 'Sweet Wine Glass', 'Spirits Glass',
] as const;

export const GLASSWARE_RULES = `GLASSWARE: name the glass using EXACTLY one of these: ${GLASS_NAMES.map((g) => `'${g}'`).join(', ')}. Nothing else, no extra words.
- Burgundy Glass: Pinot Noir, Nebbiolo (Barolo, Barbaresco), Syrah from the northern Rhône, Blaufränkisch; also concentrated or oaked Chardonnay, Chenin Blanc and other rich, complex whites.
- Bordeaux Glass: Bordeaux and Cabernet/Merlot blends, Rioja, Brunello and powerful Sangiovese, Shiraz, other tannic, full-bodied reds.
- Universal Glass: Riesling, Grüner Veltliner, mineral Chardonnay, Chianti, medium-bodied reds, and complex sparkling wines.
- White Wine Glass: crisp, fruit-driven whites (Sauvignon Blanc, Kabinett, Muscat), light young reds, Sherry, and fresher sparkling wines.
- Champagne Glass: Champagne and sparkling wine that is young and straightforward (non-vintage, Prosecco, Cava, Crémant).
- Sweet Wine Glass: Sauternes, Tokaji, Auslese and sweeter, Ice Wine, Port, Madeira, sweet Sherry.
- Spirits Glass: spirits only.
CHAMPAGNE AND SPARKLING: NEVER suggest a flute. Choose by complexity, counting age: young, simple fizz → 'Champagne Glass'; grower Champagne, fuller non-vintage or a fresher vintage → 'White Wine Glass'; prestige cuvées, mature vintage Champagne (roughly 10+ years old) or long lees-aged sparkling → 'Universal Glass'.`;

export const OLD_CORK_RULE = `OLD BOTTLES: if the wine is very old (roughly 25+ years from the vintage, or older still for any bottle with a fragile cork), say in the decanting advice that the cork should be drawn with a two-pronged cork puller rather than a corkscrew, as an old cork can crumble.`;
