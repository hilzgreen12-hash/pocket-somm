// Words too general to identify a wine style (colour, body, country…), set
// aside when matching a suggested style to partner stock or the user's cellar.
export const STYLE_GENERIC = new Set([
  'red', 'white', 'rose', 'sparkling', 'dry', 'sweet', 'off', 'style', 'aged', 'young', 'old', 'new', 'world',
  'blend', 'cuvee', 'reserve', 'reserva', 'riserva', 'classic', 'premium', 'fine', 'quality', 'good', 'crisp', 'rich',
  'light', 'full', 'bodied', 'medium', 'oaked', 'unoaked', 'region', 'valley', 'coast', 'hills',
  'france', 'italy', 'spain', 'germany', 'austria', 'portugal', 'usa', 'us', 'united', 'states', 'australia',
  'zealand', 'south', 'africa', 'chile', 'argentina', 'england', 'uk', 'greece', 'lebanon', 'canada',
]);
