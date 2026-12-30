export interface ExtractedWine {
  name: string;
  producer: string;
  region: string;
  appellation?: string;
  grape?: string;
  // Colour/type classified at OCR time (red/white/rose/sparkling/orange/
  // fortified), so colour filters have real data to work on. Null when unknown.
  colour?: string | null;
  vintage: number | null;
  menuPrice: number | null;
  currency: string;
  // The size menuPrice is for, when the reader could tell: 'bottle' (75cl),
  // 'half', '500ml', 'litre', 'magnum', '3L' … '15L' or 'glass'. Lets a wine listed twice (by the glass and by
  // the bottle) still get its bottle price.
  format?: string | null;
}

export interface VintageAssessment {
  label: string;        // e.g. "Exceptional", "Challenging", "Good"
  notes: string;        // e.g. "2014 was an outstanding year for white Burgundy"
}

interface DrinkingWindow {
  from: number | null;  // earliest year to drink
  to: number | null;    // latest year to drink
  status: 'Too Young' | 'Approaching' | 'Peak' | 'Fading' | 'Past Peak';
  notes: string;        // e.g. "Just entering its peak drinking window"
}

export interface RarityAssessment {
  label: 'Very Rare' | 'Rare' | 'Uncommon' | 'Widely Available';
  notes: string;        // e.g. "Tiny domaine producing under 1,000 cases annually"
}

export interface WineRecommendation {
  name: string;
  producer: string;
  region: string;
  appellation?: string;
  grape?: string;
  vintage: number | null;
  menuPrice: number | null;
  currency: string;
  // The size menuPrice is for, from the matched list row (see ExtractedWine.format).
  format?: string | null;
  // "Vinster's Review" — fetched on demand (chevron), so absent on fresh scans
  // until requested; still present on older cached scans.
  rationale?: string | null;
  criticScore: number;
  // Vinster's holistic 0–100 ranking score (critic score + value + drinkability
  // + rarity + preference fit). The headline number on the results card, distinct
  // from criticScore — the #1 pick always has the highest vinsterScore. Optional
  // so older saved sessions (pre-Vinster-Score) fall back to the critic score.
  vinsterScore?: number | null;
  vintageAssessment: VintageAssessment;
  drinkingWindow: DrinkingWindow;
  rarityAssessment: RarityAssessment;
  outsidePreferences?: string | null; // set when wine breaks a stated preference, explains why it's still worth it
  topPickReasons?: string[] | null;  // legacy — superseded by the labelled notes below; kept for fallback on older saved sessions
  // Labelled parameter notes shown on the results card: Critic Score, Value,
  // Vintage/Drinkability, Producer. The recommend edge function generates
  // criticScoreNote; vintage/producer reuse vintageAssessment.notes +
  // rarityAssessment.notes. Value prefers real Wine-Searcher market data on the
  // results screen and uses valueNote (an estimate the edge function generates)
  // only as a fallback when Wine-Searcher has no match. Optional so sessions
  // saved before the prompt upgrade still parse.
  criticScoreNote?: string | null;
  valueNote?: string | null;
  // Top pick (#1) only — one brief synthesis sentence on why it leads.
  standoutNote?: string | null;
  // Set only on an alternative-list generation when Vinster deliberately
  // re-recommends an already-seen wine — the explicit "Vinster is recommending
  // this wine again because of its outstanding …" endorsement. Null otherwise.
  repeatNote?: string | null;
  // One brief tasting-only sentence — what the wine actually tastes
  // like, not why it was picked. No vintage notes, no producer info,
  // no scores. Surfaces on the compact card and on the share card so
  // a friend skim-reading the share knows what they're being shown.
  flavourProfile?: string | null;
}

export interface RecommendationResponse {
  wines: WineRecommendation[];
  summary: string;
  topScoringMode?: boolean;
  listCurrency?: string;
  convertedTo?: string;
}

// Label scanner types
export interface WineDetails {
  // What the scanned image shows: a bottle 'label' (the usual case), a wine
  // 'list' (shared screenshots are routed to the list scan), or 'other'.
  imageType?: 'label' | 'list' | 'other';
  producer: string | null;
  region: string | null;
  wineName: string | null;
  vintage: string | null;
  style: string | null;
  // Primary grape variety read off the label (or inferred from a single-grape
  // appellation). null when not determinable. Shown on the confirm screen as
  // confident label info, so the cuvée can stay in the disambiguation options.
  grape?: string | null;
  // Bottle volume in millilitres if the scanner can read it off the label
  // (most labels print "750ml" / "75cl" / "1.5L" near the ABV). null when
  // not detected — the user picks a size manually in that case.
  bottleSizeMl: number | null;
  // Pre-seeded quantity when this wine arrives from a batched lineup entry
  // (N identical bottles). Optional — single-bottle flows omit it (=> 1).
  quantity?: number;
  // Scanner self-assessment of how sure it is about the exact bottling. 'low'
  // (blurry read, or a producer with a range of similar bottlings) makes the
  // Confirm screen auto-offer a bottling picker. Undefined on older responses /
  // non-scan flows — treated as confident.
  confidence?: 'high' | 'low' | null;
}

export interface WineDetailsComplete {
  producer: string;
  region: string;
  wineName: string | null;
  vintage: string;
  style?: string | null;
  // Primary grape read off the label (confident label info) — carried to the
  // confirm screen title so the cuvée can live in the options instead.
  grape?: string | null;
  bottleSizeMl?: number | null;
  // Carried through from a batched lineup entry to seed the cellar quantity.
  quantity?: number;
}

// A single named critic's published score. `critic` is a short
// abbreviation (JS = James Suckling, JR = Jancis Robinson, NM = Neal
// Martin, WK = William Kelly, etc.). Most critics score out of 100;
// `scale` carries the denominator since Jancis Robinson uses /20.
interface CriticScore {
  critic: string;
  score: number;
  scale: string;
}

// One distinct wine among several a producer sells under the SAME name — the
// choices offered when a grape is genuinely ambiguous (see grapeAmbiguous).
export interface GrapeVariant {
  grape: string;
  style: string | null; // Red / White / Rosé / Sparkling / Fortified, when known
}

export interface WineIntelligence {
  // The Market tab's finished Vintage & Market Comparison, saved with a library
  // scan so reopening it doesn't repeat every lookup (owner, 2026-12-30).
  vintageTable?: {
    rows: { vintage: number; score: number | null; price: number | null }[];
    note: { vintage?: string; market?: string } | null;
    unknown: boolean;
    currency: string;
    vintage: string | null;
    at: string;
  };
  // Neither the catalogue, Wine-Searcher, Vinster's own knowledge nor a web
  // check recognised the wine (scanned, typed or spoken alike): the card shows
  // the details given, with no invented score, value or window.
  labelOnly?: boolean;
  // Where criticScore comes from: 'vintage' = critics' scores for this vintage
  // (Wine-Searcher); 'all-vintage' = Vinster's score guided by the average of
  // critics' scores across the wine's vintages; 'vinster' = Vinster's own
  // estimate. Absent on older saved results.
  criticScoreBasis?: 'vintage' | 'all-vintage' | 'vinster';
  // Identity gate (wine-intelligence): false when Vinster does NOT genuinely
  // recognise this as a real, specific wine (misheard / misread / fictional).
  // An unidentified wine carries no estimated facts; generateWineIntel throws
  // WineNotFoundError unless Wine-Searcher has a real listing for it.
  identified?: boolean;
  // Correct spelling of the wine when identified from a garbled name.
  canonicalProducer?: string | null;
  canonicalWineName?: string | null;
  // Set when the name had to be resolved by a live web lookup (resolve-wine):
  // the real wine Vinster found for a garbled name. Shown on the card instead.
  resolvedIdentity?: { producer: string; wineName: string | null; region: string | null } | null;
  // Average / consensus critic score (out of 100). Shown as "Avg Critic
  // Score" on the Wine Intel card, with the per-critic breakdown below.
  criticScore: number | null;
  // Short explanation surfaced when criticScore is null — e.g. "small
  // producer, no published reviews." Lets Vinster say WHY rather than
  // showing a blank score with no context.
  criticScoreNote?: string | null;
  // Individual published scores Vinster is confident are real for this
  // exact wine + vintage. Empty / absent when none are recalled.
  criticScores?: CriticScore[] | null;
  drinkingWindowFrom: number | null;
  drinkingWindowTo: number | null;
  drinkingWindowStatus: 'too_young' | 'approaching' | 'peak' | 'declining' | 'unknown';
  // Best-resolved region for this wine (Bordeaux appellation fill / Wine-Searcher
  // facts) — surfaced so bulk "Update all" can backfill a region-less cellar wine.
  region?: string | null;
  grapeVariety: string | null;
  // True when the wine is specifically a NATURAL / low-intervention wine — drives
  // the "Natural Wine" badge on the intel card. Conservative (default false).
  isNatural?: boolean | null;
  // True when the bottle is a SPIRIT (whisky, gin, rum, brandy…), not a wine —
  // drives the "Spirit" badge, an NA drinking window, and no maturity rating.
  isSpirit?: boolean | null;
  // Genuine grape ambiguity: this exact producer + wine name is released as more
  // than one wine under the identical name (e.g. a single-vineyard sold as both a
  // Syrah and a Chenin Blanc, or a Hermitage name existing as both red and white),
  // so the grape can't be known from the name alone. When true, the card can't be
  // accurate until the user picks a variant — the intel screens gate on this.
  // False for the overwhelming majority of wines, and whenever a Style/grape was
  // supplied to pin it.
  grapeAmbiguous?: boolean;
  // The distinct wines sharing this name, offered to the user when grapeAmbiguous.
  grapeOptions?: GrapeVariant[] | null;
  tastingNotes: string;
  // "In the know" sommelier commentary — how this vintage fared for the wine's
  // region/style and how this producer stacked up against its peers that year.
  // Distinct from tastingNotes (character in the glass); this is context/verdict.
  // Null when Vinster has no specific vintage/producer knowledge to share.
  insiderNote?: string | null;
  // Numbered release (server _shared/nvEdition.ts): "XIV", "169ème Édition", "P2"…,
  // its base year when the house's rule gives one, and a one-line explanation.
  edition?: string | null;
  baseVintage?: number | null;
  editionNote?: string | null;
  // Single best per-bottle estimate. Returned null readily — only set when
  // Vinster is reasonably confident — since a wrong number is worse than
  // none. The low/high bracket a plausible range; valueConfidence flags how
  // much to trust it. Range + confidence are display-only (not persisted).
  estimatedValue: number | null;
  estimatedValueLow?: number | null;
  estimatedValueHigh?: number | null;
  valueConfidence?: 'high' | 'medium' | 'low' | null;
  // Where the headline estimatedValue came from once Wine-Searcher is consulted:
  // 'wine-searcher' = real market average (in the user's currency), 'vinster' =
  // Claude estimate. Set by generateWineIntel; persisted to estimated_value_source.
  valueSource?: 'wine-searcher' | 'vinster' | null;
  // True when Wine-Searcher found a real record for this wine. When false the
  // critic score / value are Vinster (Claude) estimates, not verified against a
  // real listing — the card labels them "Estimated by Vinster" and the weak-
  // intel disambiguation ("which wine is this?") is offered.
  verified?: boolean;
  // True when Wine-Searcher couldn't be asked at all (outage, or the lookup
  // allowance used up) — distinct from "no listing". The card says so instead
  // of asking the user to re-confirm the wine.
  wsUnavailable?: boolean;
  // Wine-Searcher's stable wine id (+ canonical name) when it matched this wine.
  // The canonical identity anchor — persisted onto the saved record so every
  // record of the same wine shares one real, registry-backed id.
  wsWineId?: string | null;
  wsWineName?: string | null;
  // Claude's best canonical Wine-Searcher search string for this wine (producer +
  // cuvée/vineyard + appellation, no vintage). Used as a retry query when the raw
  // scanned name fails to match on Wine-Searcher — closes the "cult producer with a
  // finicky canonical name" gap (e.g. "S Giuseppe" -> "Podere San Giuseppe … Brunello
  // di Montalcino"). Not persisted; a transient lookup aid.
  wsSearchName?: string | null;
  // When the headline value is a real Wine-Searcher price: 'vintage' if it's the
  // exact vintage, 'all-vintage' if the exact vintage had no listing and this is
  // WS's average across all vintages. Null when the value is a Vinster estimate
  // or absent. Drives the "no {vintage}-specific price" label on the intel card.
  priceScope?: 'vintage' | 'all-vintage' | null;
  // "Where this wine sits in the producer's range" — a separate generation that
  // is folded into this snapshot so it's saved with the label and reused on
  // re-view instead of regenerating every time. Optional / absent on labels
  // saved before this was persisted (they generate + persist it on first view).
  // Type-only import (erased at compile) so there is no runtime import cycle.
  producerRange?: import('../api/label').ProducerRange | null;
}

interface Recipe {
  servings: number;
  prepTime: string;
  cookTime: string;
  ingredients: string[];
  instructions: string[];
}

export interface Pairing {
  dishName: string;
  chefInspiration: string;
  // Country of the chef's culinary tradition (not their birthplace). Optional —
  // absent on pairings generated before this field was added.
  chefCountry?: string;
  pairingNotes: string;
  introduction: string;
  recipe: Recipe;
}

type DietaryPreference = 'vegetarian' | 'pescatarian' | 'carnivore' | 'vegan';
type AllergenFilter = 'dairy-free' | 'nut-free' | 'gluten-free';

export interface DietaryFilters {
  dietary: DietaryPreference | null;
  allergens: AllergenFilter[];
  customAllergen: string;
  dietaryNote?: string | null;
  difficulty?: string | null;
  timeConsideration?: string | null;
  specificConcerns?: string | null;
  regionalPreferences?: string[];
  nutritionalPreferences?: string[];
  servings?: number | null;
}

// On-demand wine-card sections (generated only when opened, then cached on the
// wine; never part of the auto wine-card generation or "update intel").
export interface WineServingSuggestion {
  temperature?: string;
  temperatureReason?: string;
  decant?: string;
  decantReason?: string;
  glassware?: string;
  glasswareReason?: string;
  // style = a named style (used to match a cellar pick, not shown);
  // description = the kind of wine, described without naming one.
  aperitif?: { style?: string; reason?: string; description?: string };
  digestif?: { style?: string; reason?: string; description?: string };
  // Serve tab → Classic Pairing Ingredients (fetched separately, saved here).
  pairingIngredients?: { name: string; type: 'protein' | 'herb' | 'vegetable' }[];
  // 2 = three per group, food only (older lists are refreshed once).
  pairingIngredientsV?: number;
}
export interface WineMarketVintageNote {
  vintage?: string;
  market?: string;
  // Saved Market tab (wine card): the per-vintage Wine-Searcher table, whether
  // Vinster knew the wine, the currency and when it was fetched.
  rows?: { vintage: number; score: number | null; price: number | null }[];
  // Vinster's rarity assessment (null level = it doesn't know the wine well enough).
  rarity?: { level: number | null; label: string; text: string } | null;
  unknown?: boolean;
  currency?: string;
  at?: string;
  // Vinster's Verdict prose for the saved table (regenerated with a refresh).
  verdictText?: string | null;
  // …plus Best for Drinking Now / Best to Lay Down vintage picks.
  verdictData?: { verdict: string | null; drinkNow: { vintages: number[]; reason: string } | null; layDown: { vintages: number[]; reason: string } | null } | null;
}

// Cellar types
export interface CellarWine {
  id: string;
  user_id: string;
  wine_name: string;
  producer: string | null;
  region: string | null;
  vintage: string | null;
  quantity: number;
  storage_location: string | null;
  date_received: string | null;
  critic_score: number | null;
  // One-sentence explanation surfaced when critic_score is null — saved at
  // wine-intelligence generation time. Migration 033 adds this column.
  critic_score_note: string | null;
  drinking_window_from: number | null;
  drinking_window_to: number | null;
  drinking_window_status: string;
  tasting_notes: string | null;
  // "The Inside Line" — Vinster's sommelier-best-friend verdict (migration 089).
  // Filled from the wine-intelligence insiderNote when intel is generated.
  insider_note?: string | null;
  // On-demand, cached card sections (migration 114).
  serving_suggestion?: WineServingSuggestion | null;
  market_vintage_note?: WineMarketVintageNote | null;
  grape_variety: string | null;
  // Wine colour / style (red, white, rosé…), migration 026. Nullable.
  style: string | null;
  label_image_path: string | null;
  // Migration 076. True when label_image_path was pulled from the open web via
  // "Find label online" rather than the user's own photo — kept private
  // (excluded from shareable/community cards) as it's third-party imagery.
  label_image_fetched?: boolean;
  // Migration 064. Retired by migration 139 — where bottles are stored lives in
  // cellar_placements. The column is kept (always null) until it's dropped.
  storage_location_id?: string | null;
  // How the wine arrived (migration 136): 'import' for Import Cellar, null when
  // added in the app. Imported wines get no automatic Wine Intel.
  added_via?: string | null;
  // Migration 069's case link, retired by migration 139: a case holds
  // placements now. Only set here on an alt cellar's rows (LocationWineRow),
  // where it carries the case of that row's placement.
  case_id?: string | null;
  // Migration 072's bin cell link, unused since migration 116 (bin membership
  // is a 'bin' placement). The column is kept until it's dropped.
  bin_cell_id?: string | null;
  // Transient (NOT DB columns): set by the bin read helpers so a cell row knows
  // which 'bin' placement it came from (for per-cell remove/archive/decrement)
  // and how many of its bottles sit IN THAT CELL. `quantity` stays the wine's
  // TRUE whole-cellar total; `bin_cell_quantity` is the per-cell count.
  bin_placement_id?: string | null;
  bin_cell_quantity?: number | null;
  // Migration 100. True when the bottle was moved here (e.g. by Voice Command)
  // but not yet filed into its real slot/cell/case — shown distinctly until
  // placed. awaiting_placement_unit_id is the target rack/fridge/bin (a
  // wine_racks row) when the destination is one, else the alt cellar it's
  // waiting in (or null: anywhere), where it can simply be left loose.
  awaiting_placement?: boolean;
  awaiting_placement_unit_id?: string | null;
  user_notes: string | null;
  // Migration 084. The Cellar Note — a short (≤50 char) private note shown ONLY
  // on the wine card, never in Your Wine Reviews or the review card. Distinct
  // from a review; edited via a small dictate/type popup on the card.
  cellar_note?: string | null;
  // Archive Note — the archive-context sibling of cellar_note (migration 117).
  // Editable like cellar_note (card-only, <=100 chars); intended for notes added
  // once a wine is archived.
  archive_note?: string | null;
  // Spirit flag (migration 118): true for whisky/gin/rum/brandy etc. Drives the
  // "Spirit" badge, an NA drinking window, and suppresses maturity ratings.
  is_spirit?: boolean | null;
  // Migration 043. The user's WRITTEN REVIEW — sharable to community
  // and outside the app. Distinct from user_notes (Personal Notes,
  // private). Null on legacy rows; the wine card prefers review_note
  // when populated and falls back to user_notes for the community
  // post body so pre-existing posts aren't lost.
  review_note: string | null;
  archived_at: string | null;
  // Migration 173. Set when the wine was ✕'d off the archived-without-a-review
  // pop-up; it is never offered for review there again.
  review_prompt_dismissed_at?: string | null;
  purchase_price: number | null;
  purchase_price_currency: string | null;
  // Migration 074. True when purchase_price is an auto-estimate (Wine-Searcher /
  // Vinster, filled on add) rather than a figure the user actually entered.
  purchase_price_estimated?: boolean;
  // Migration 124. When the purchase price was set (null = when the wine was added).
  purchase_price_at?: string | null;
  estimated_value: number | null;
  estimated_value_currency: string | null;
  estimated_value_at: string | null;
  // Low/high of the Wine-Searcher offer spread the headline value averages
  // (migration 083). Null when unknown or a Vinster estimate.
  estimated_value_low?: number | null;
  estimated_value_high?: number | null;
  // Where Estimated Value came from (migration 053): 'wine-searcher' = real
  // market data, 'vinster' = Claude estimate. Null on legacy/untouched rows.
  estimated_value_source: string | null;
  // Whether a Wine-Searcher value is exact-vintage or an all-vintage fallback
  // (migration 082): 'vintage' | 'all-vintage'. Null on legacy/untouched rows;
  // the card treats null as 'vintage'.
  estimated_value_scope?: string | null;
  // Mig 181: a Vinster estimate saved while Wine-Searcher couldn't be asked.
  estimated_value_ws_down?: boolean | null;
  // Wine-Searcher canonical identity anchor (migration 081), null when unverified.
  ws_wine_id?: string | null;
  ws_wine_name?: string | null;
  // "Dive Deeper" editorial profiles (migration 054), generated lazily and
  // cached. Shape: { producerProfile, regionProfile, vintageProfile, grapeProfile }.
  wine_knowledge: WineKnowledgeData | null;
  wine_knowledge_at: string | null;
  review_score: number | null;
  review_location: string | null;
  review_date: string | null;
  // The user's own drinking-window opinion (migration 048) — free text,
  // distinct from the Vinster drinking_window_* estimate above.
  user_drinking_window: string | null;
  // Review history (migration 080): the bottle's reviews as dated entries, in
  // the order written; the flat review_* fields above mirror the LATEST entry
  // for back-compat. [] when unreviewed.
  review_entries: ReviewEntry[];
  is_favourite: boolean;
  // Favourite LABEL flag (migration 049) — Label Library only, distinct
  // from is_favourite (favourite wine).
  label_favourite: boolean;
  // Bottle volume in millilitres. 750 = standard, 1500 = magnum, 375 =
  // half, etc. Defaults to 750 on legacy rows via migration 040.
  bottle_size_ml: number;
  // The cases this line arrived in (migration 172), e.g. [6, 6] = two cases
  // of 6. Null = loose bottles. Shown only while quantity equals their total.
  case_sizes?: number[] | null;
  created_at: string;
  updated_at: string;
  // Stamped by the database on every write (migration 150); the app syncs on it.
  changed_at?: string;
}

// One dated entry in a cellar bottle's append-only review history (migration
// 080). `savedAt` (ISO) is when the entry was first written; `date` is the
// user's drinking date (yyyy-mm-dd).
export interface ReviewEntry {
  id: string;
  savedAt: string;
  date: string | null;
  location: string | null;
  score: number | null;
  note: string | null;
  personalNotes: string | null;
  drinkingWindow: string | null;
}

// An alt cellar (migration 064) — a non-grid space the user photographs and
// fills with wines ('location' placements).
export interface StorageLocation {
  id: string;
  user_id: string;
  name: string;
  photo_path: string | null;
  created_at: string;
  // Migration 097 — an Alt Cellar marked as external (offsite / bonded /
  // merchant) rather than at home. Racks, fridges and bins are always home.
  is_external: boolean;
  // Migration 158 — where an external cellar is ("Octavian, Corsham").
  stored_at?: string | null;
}

// A case of bottles boxed together inside a storage location (migration 069).
// kind='single' → many bottles of one wine; kind='mixed' → different wines.
export interface StorageCase {
  id: string;
  user_id: string;
  storage_location_id: string | null;
  name: string;
  // 'single' is legacy (a single-wine case). Migration 073 splits single-wine
  // cases into 'owc' (original wooden case) and 'non_owc' (self-boxed complete
  // case); 'mixed' is different wines boxed together.
  kind: 'single' | 'mixed' | 'owc' | 'non_owc';
  note: string | null;
  created_at: string;
}

// Rack types
export interface WineRack {
  id: string;
  user_id: string;
  name: string;
  // On bins (migration 072) these are NULL in the DB — bins are count-based,
  // not a slot grid — but bins never go through the rack rows/cols code paths,
  // so the type stays `number` to keep the rack call sites clean.
  rows: number;
  cols: number;
  storage_type: 'rack' | 'fridge' | 'bin';
  created_at: string;
  // Optional large-format row that sits above the standard grid. Both
  // null = no special row. Slots in this row use row_index = -1 in
  // rack_slots; columns 0..large_format_cols-1.
  large_format_cols: number | null;
  large_format_bottle_size_ml: number | null;
  // Bin fields (migration 072, storage_type='bin' only). The diamond grid
  // arrangement and per-full-diamond bottle capacity. NULL on racks/fridges.
  diamonds_across?: number | null;
  diamonds_down?: number | null;
  diamond_capacity?: number | null;
}

// A single cell of a wine bin (migration 072). Interior cells are full
// diamonds; cells on the edge of the unit are triangles holding half.
export interface BinCell {
  id: string;
  bin_id: string;
  idx: number;
  kind: 'diamond' | 'triangle';
  capacity: number;
  // Joined in when listing a bin's cells: the wines filed into this cell and
  // the summed bottle count, for the fill meter.
  wines?: CellarWine[];
  bottleCount?: number;
}

export interface RackSlot {
  id: string;
  rack_id: string;
  row_index: number;
  col_index: number;
  cellar_wine_id: string | null;
  wine?: CellarWine | null;
}

export interface ChosenWine {
  id: string;
  user_id: string;
  chosen_at: string;
  // Links a chosen wine back to the scan session it was picked from,
  // so a restaurant visit can carry multiple chosen wines without
  // relying on name+city heuristics. Nullable for wines added manually
  // and for legacy rows pre-migration 032.
  scan_session_id: string | null;
  wine_name: string;
  producer: string | null;
  region: string | null;
  appellation: string | null;
  grape: string | null;
  // Wine colour / style (red, white, rosé…), migration 070. Nullable.
  style: string | null;
  vintage: number | null;
  menu_price: number | null;
  currency: string;
  critic_score: number | null;
  rationale: string | null;
  vintage_assessment: VintageAssessment | null;
  drinking_window: DrinkingWindow | null;
  rarity_assessment: RarityAssessment | null;
  restaurant_name: string | null;
  city: string | null;
  tasting_note: string | null;
  other_observations: string | null;
  user_score: number | null;
  is_favourite: boolean;
  // Dismissed from the "Awaiting Review" list on Your Wine Reviews (migration
  // 087). The row is NOT deleted — it still appears on the restaurant's card in
  // Your Restaurants; this just hides it from the awaiting-review nag. Optional
  // so cached rows written before the column existed read as undefined (falsy).
  review_dismissed?: boolean;
  // Set by the database on every change (migration 149); the app syncs on it.
  updated_at?: string;
  // Purchase price + AI estimated value (migration 044) — mirror the
  // equivalent cellar_wines columns so the review card can show them.
  purchase_price: number | null;
  purchase_price_currency: string | null;
  estimated_value: number | null;
  estimated_value_currency: string | null;
  estimated_value_at: string | null;
  estimated_value_source: string | null;
  // Wine-Searcher canonical identity anchor (migration 081), null when unverified.
  ws_wine_id?: string | null;
  ws_wine_name?: string | null;
  // Source discriminator (migration 042). 'restaurant' = came from a
  // List scan or manual entry on Your Wine Reviews. 'other' = reviewed
  // via the "Review without adding" path on /label/results (Cellar
  // add-wine flow). Legacy rows default to 'restaurant'.
  source: 'restaurant' | 'other';
  // When the pick first gained review content (migration 047). Stamped by
  // a DB trigger; null for bare, unreviewed bottle picks. Drives the
  // "Reviewed <date>" marker on Your Restaurants · Your Bottle Picks.
  reviewed_at: string | null;
  // The user's own drinking-window opinion (migration 048) — free text.
  user_drinking_window: string | null;
  // Groups the entries of one append-only review (migration 079). Rows sharing
  // a review_group_id are the original review + its later "Add to this review"
  // entries, shown together as one card. NULL = a standalone single-entry
  // review.
  review_group_id: string | null;
  // Label photo for the review (migration 067). Stored in the wine-labels
  // bucket (<user>/<chosenId>.jpg) and displayed via LabelThumb, exactly
  // like cellar_wines.label_image_path. Captured when a review is created
  // via Scan / Upload on Your Wine Reviews. Null for manual / legacy rows.
  label_image_path: string | null;
}

// A Your Label Library entry (migration 066). A standalone photo record that
// can exist without a cellar or review row — see 066_labels.sql. `intel` is a
// captured WineIntelligence snapshot (null when unknown at capture time).
export interface LibraryLabel {
  id: string;
  user_id: string;
  label_image_path: string | null;
  producer: string | null;
  wine_name: string | null;
  vintage: number | null;
  region: string | null;
  intel: WineIntelligence | null;
  captured_city: string | null;
  captured_place: string | null;
  is_favourite: boolean;
  ws_wine_id?: string | null;
  ws_wine_name?: string | null;
  created_at: string;
}

// Cached "Dive Deeper" editorial profiles stored on cellar_wines.wine_knowledge.
export interface WineKnowledgeData {
  producerProfile: string;
  regionProfile: string;
  vintageProfile: string;
  grapeProfile: string;
  // Structured "stats bar" facts per section (added later — optional so cached
  // prose-only rows stay valid until regenerated). Each field is a short string
  // or null when genuinely unknown (never fabricated).
  producerStats?: { founded: string | null; annualBottles: string | null; hectares: string | null } | null;
  regionStats?: { climate: string | null; soil: string | null; altitude: string | null } | null;
  vintageStats?: { comparableVintages: string | null; describedAs: string | null } | null;
  grapeStats?: { characteristics: string | null; grownIn: string | null } | null;
}

export interface PricingData {
  // True only when Wine-Searcher actually matched the wine (return-code 0).
  // false on an explicit miss or any proxy error — callers should fall back
  // to the Claude estimate in that case.
  matched?: boolean;
  averageMarketPrice: number | null;
  minPrice: number | null;
  maxPrice: number | null;
  currency: string;
  // Wine-Searcher's score for THIS vintage (null when it only has an average).
  criticScore: number | null;
  // Its average across the wine's vintages — guidance only, never shown as
  // this vintage's score.
  allVintageScore?: number | null;
  region?: string | null;
  grape?: string | null;
  wsWineId?: string | null;
  wsWineName?: string | null;
  // 'vintage' = price is for the exact vintage queried; 'all-vintage' = the
  // exact vintage had no listing so this is Wine-Searcher's average across all
  // vintages of the wine (the fallback the proxy retries). Absent on a miss.
  priceScope?: 'vintage' | 'all-vintage' | null;
  source: 'wine-searcher' | 'unavailable';
}
