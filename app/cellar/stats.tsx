import type { ComponentProps } from 'react';
import { Ionicons } from '@expo/vector-icons';
import { useState, useEffect, useMemo } from 'react';
import { View, Text, FlatList, TouchableOpacity, StyleSheet, ActivityIndicator, RefreshControl, Platform, type StyleProp, type ViewStyle } from 'react-native';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { router } from 'expo-router';
import { useCellar, invalidateCellarViews } from '../../src/hooks/useCellar';
import { useAuth } from '../../src/hooks/useAuth';
import { usePreferences } from '../../src/hooks/usePreferences';
import { useCellarContext } from '../../src/hooks/useCellarContext';
import { useBulkIntel } from '../../src/hooks/useBulkIntel';
import { DrinkingWindowEditorModal } from '../../src/components/DrinkingWindowEditorModal';
import { RegionEditorModal } from '../../src/components/RegionEditorModal';
import { repairRackedWines } from '../../src/api/cellar';
import { isMissingIntel, isValueStale } from '../../src/services/bulkIntel';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { UpdateIntelSheet } from '../../src/components/cellarList/UpdateIntelSheet';
import { IconBadge } from '../../src/components/OptionCards';
import { showAlert } from '../../src/components/AppAlert';
import { colors, spacing } from '../../src/constants/theme';
import { fontsSpectral as fonts } from '../../src/constants/fonts';
import { formatCurrency } from '../../src/constants/currency';
import { inferWineStyle } from '../../src/utils/wineStyle';
import { wineDrinkingStage, DRINKING_STAGES, STAGE_LABEL } from '../../src/utils/maturity';
import { mostRepresentedRegions, classifiedRegionBottles, baseRegionGroup } from '../../src/utils/wineRegionGroup';
import { bottleSizeLabel } from '../../src/components/BottleSizePicker';
import { WineValueEditorModal } from '../../src/components/WineValueEditorModal';
import { BulkIntelProgress } from '../../src/components/BulkIntelProgress';
import { holdingValue } from '../../src/utils/bottleValue';
import type { CellarWine } from '../../src/types/wine';
import { CellarPassRequestModal } from '../../src/components/cellarList/CellarPassModals';
import { fetchMyCellarPass, CELLAR_PASS_MIN_WINES } from '../../src/api/cellarPass';
import { wineNameParts } from '../../src/utils/wineHeader';
import { fetchPlacementsForWines } from '../../src/api/placements';
import { fetchStorageLocations } from '../../src/api/storageLocations';
import { idsKey } from '../../src/api/paging';

// Cellar Statistics: bottle and region summary, purchase vs current value (with
// the bulk valuation and the sheets for filling in missing values), the
// drinking-window mix and the style mix.

const qty = (w: CellarWine) => w.quantity ?? 0;
const winesLabel = (n: number) => `${n} ${n === 1 ? 'wine' : 'wines'}`;
const currencyOf = (code: string | null | undefined) => (code ?? 'GBP').toUpperCase();

function fmtMultiCurrency(totals: Record<string, number>): string {
  return Object.entries(totals)
    .map(([code, amt]) => formatCurrency(amt, code, { decimals: 0 }))
    .join(' · ');
}

const fmt0 = (amount: number, code: string) => formatCurrency(Math.round(amount), code, { decimals: 0 });

function pct(n: number, total: number): string {
  if (total === 0) return '0%';
  return `${Math.round((n / total) * 100)}%`;
}

// "23/11/26" — the day a wine was added.
function dayLabel(iso: string): string {
  return new Date(iso).toLocaleDateString('en-GB', { day: '2-digit', month: '2-digit', year: '2-digit' });
}
// How a wine came into the cellar (added_via, mig 136).
function sourceLabel(w: CellarWine): string {
  return w.added_via === 'import' ? 'Import Document' : w.added_via === 'receipt' ? 'Receipt' : 'Manually Added';
}

// Region of Origin rows: the most-represented regions, then the rest as
// "Other Regions", so the rows add up to every bottle with a known region.
function regionRows(top: [string, number][], total: number): { label: string; bottles: number }[] {
  const rows = top.map(([label, bottles]) => ({ label, bottles }));
  const other = total - rows.reduce((n, r) => n + r.bottles, 0);
  if (other > 0) rows.push({ label: 'Other Regions', bottles: other });
  return rows;
}


// The drinking-window stages (utils/maturity), youngest first.
type WindowStatus = typeof DRINKING_STAGES[number];
const WINDOW_BUCKETS: { status: WindowStatus; label: string }[] =
  DRINKING_STAGES.map((st) => ({ status: st, label: STAGE_LABEL[st] }));
const isWindowStatus = (s: string): s is WindowStatus => WINDOW_BUCKETS.some((b) => b.status === s);

const STYLE_BUCKETS = ['Red', 'White', 'Rosé', 'Sparkling', 'Fortified', 'Other'] as const;
type StyleBucket = typeof STYLE_BUCKETS[number];

// ---- The value-editor sheets ----

// Which wines a sheet lists.
type EditorWines = 'noPurchase' | 'estimatedPurchase' | 'unvaluable' | 'notYetValued';
type EditorMode =
  | 'addPurchasePrices'          // wines with no purchase price
  | 'purchaseFromCurrentValues'  // the same wines, pre-filled from their current value
  | 'reviewEstimatedPurchases'   // purchase prices Vinster estimated
  | 'addCurrentValues'           // wines Vinster couldn't value
  | 'addValuesNotYetValued'      // wines Vinster hasn't valued yet
  | 'addPurchaseForUnvalued';    // the same wines, entering what was paid instead
type EditorSpec = {
  field: 'purchase_price' | 'estimated_value';
  seedField?: 'estimated_value';
  saveUntouched?: boolean;
  wines: EditorWines;
  title: string;
  subtitle: string;
  // A gold prompt to switch to entering the OTHER value for the same wines.
  alt?: { label: string; mode: EditorMode };
};
const EDITORS: Record<EditorMode, EditorSpec> = {
  addPurchasePrices: {
    field: 'purchase_price', wines: 'noPurchase', title: 'Add Purchase Prices',
    subtitle: 'Enter what you paid per bottle — this adds to your Total Purchase Value.',
    alt: { label: 'Input Current Values', mode: 'purchaseFromCurrentValues' },
  },
  purchaseFromCurrentValues: {
    field: 'purchase_price', seedField: 'estimated_value', saveUntouched: true, wines: 'noPurchase', title: 'Input Current Values',
    subtitle: "Each input is pre-filled with the wine's current value — adjust to what you actually paid where you know it, then Save. This adds to your Total Purchase Value.",
    alt: { label: 'Enter purchase prices from scratch', mode: 'addPurchasePrices' },
  },
  reviewEstimatedPurchases: {
    field: 'purchase_price', wines: 'estimatedPurchase', title: 'Review Estimated Prices',
    subtitle: 'These purchase prices are Vinster estimates. Check them and enter what you actually paid per bottle where you know it.',
  },
  addCurrentValues: {
    field: 'estimated_value', wines: 'unvaluable', title: 'Add Current Values',
    subtitle: "Enter your estimate per bottle, at its size — this adds to your Total Current Value.",
    alt: { label: 'Input Purchase Values', mode: 'addPurchaseForUnvalued' },
  },
  addValuesNotYetValued: {
    field: 'estimated_value', wines: 'notYetValued', title: 'Add Current Values',
    subtitle: "Enter your estimate per bottle, at its size — this adds to your Total Current Value.",
  },
  addPurchaseForUnvalued: {
    field: 'purchase_price', wines: 'unvaluable', title: 'Input Purchase Values',
    subtitle: 'Enter what you paid per bottle for these wines — this adds to your Total Purchase Value.',
    alt: { label: 'Input Current Values', mode: 'addCurrentValues' },
  },
};

// ---- The figures ----

// Everything the page shows that depends only on the wines, worked out in one
// pass per measure (and each wine's maturity once).
function cellarStats(wines: CellarWine[]) {
  const purchaseByCurrency: Record<string, number> = {};
  const valueByCurrency: Record<string, number> = {};
  // Change Since Purchase compares like with like: only wines with BOTH a
  // purchase price and a current value, in the same currency.
  const paired: Record<string, { paid: number; worth: number }> = {};
  let pairedWines = 0;
  let lastEstimateAt: string | null = null;
  const styleBottles = Object.fromEntries(STYLE_BUCKETS.map((b) => [b, 0])) as Record<StyleBucket, number>;
  const byWindow = Object.fromEntries(WINDOW_BUCKETS.map((b) => [b.status, [] as CellarWine[]])) as Record<WindowStatus, CellarWine[]>;
  const awaitingWindow: CellarWine[] = [];

  for (const w of wines) {
    const worth = holdingValue(w);
    if (w.purchase_price != null) {
      const code = currencyOf(w.purchase_price_currency);
      purchaseByCurrency[code] = (purchaseByCurrency[code] ?? 0) + Number(w.purchase_price) * qty(w);
    }
    if (worth != null) {
      const code = currencyOf(w.estimated_value_currency);
      valueByCurrency[code] = (valueByCurrency[code] ?? 0) + worth;
    }
    if (w.purchase_price != null && worth != null && currencyOf(w.purchase_price_currency) === currencyOf(w.estimated_value_currency)) {
      const code = currencyOf(w.purchase_price_currency);
      const p = paired[code] ?? (paired[code] = { paid: 0, worth: 0 });
      p.paid += Number(w.purchase_price) * qty(w);
      p.worth += worth;
      pairedWines++;
    }
    if (w.estimated_value_at && (!lastEstimateAt || w.estimated_value_at > lastEstimateAt)) lastEstimateAt = w.estimated_value_at;

    const style = inferWineStyle(w);
    styleBottles[style ?? 'Other'] += qty(w);

    // Counted per wine, not bottle. Spirits have no drinking window to await.
    const maturity = wineDrinkingStage(w);
    if (isWindowStatus(maturity)) byWindow[maturity].push(w);
    else if (!w.is_spirit) awaitingWindow.push(w);
  }

  // Compared on whole-unit totals, as the app shows currency to zero decimals.
  const pctChange = (paid: number, worth: number) => ((Math.round(worth) - Math.round(paid)) / Math.round(paid)) * 100;
  // Like for like: only wines with both a purchase price and a current value.
  const change = Object.entries(paired)
    .filter(([, p]) => Math.round(p.paid) > 0)
    .map(([code, p]) => ({ code, pct: pctChange(p.paid, p.worth), paid: p.paid, worth: p.worth }));
  // The simple sum: Total Current Value against Total Purchase Value.
  const totalChange = Object.entries(purchaseByCurrency)
    .filter(([code, paid]) => Math.round(paid) > 0 && valueByCurrency[code] != null)
    .map(([code, paid]) => ({ code, pct: pctChange(paid, valueByCurrency[code]), paid, worth: valueByCurrency[code] }));

  const unvalued = wines.filter((w) => w.estimated_value == null);
  // "Not yet valued" (never attempted) vs "unvaluable" (Vinster tried — the
  // attempt is stamped — but found no value), so wines Vinster can't value
  // don't read as if the last update did nothing.
  const notYetValued = unvalued.filter((w) => !w.estimated_value_at);

  return {
    totalWines: wines.length,
    totalBottles: wines.reduce((n, w) => n + qty(w), 0),
    purchaseTotal: fmtMultiCurrency(purchaseByCurrency),
    valueTotal: fmtMultiCurrency(valueByCurrency),
    change,
    totalChange,
    pairedWines,
    lastEstimateAt,
    notYetValued,
    importedNotYetValued: notYetValued.filter((w) => w.added_via === 'import').length,
    editorWines: {
      unvaluable: unvalued.filter((w) => !!w.estimated_value_at),
      noPurchase: wines.filter((w) => w.purchase_price == null),
      estimatedPurchase: wines.filter((w) => w.purchase_price != null && w.purchase_price_estimated),
      notYetValued,
    } satisfies Record<EditorWines, CellarWine[]>,
    // Regional shares are of bottles with a KNOWN region, so region-less wines
    // don't dilute every share.
    topRegions: mostRepresentedRegions(wines, 6),
    classifiedBottles: classifiedRegionBottles(wines),
    // Wines Vinster can't place in a region (Region of Origin's "View Wines to Update").
    unclassifiedWines: wines.filter((w) => !w.archived_at && !baseRegionGroup(w.region)),
    styleBottles,
    byWindow,
    awaitingWindow,
  };
}

const NO_WINES: CellarWine[] = [];

// The rack heal reads every rack slot, so it runs once per cellar per session.
const repairedThisSession = new Set<string>();

// ---- Small pieces ----

type MetaLink = { label: string; onPress: () => void };

// A muted note line, with gold links after it. A line with one link is
// tappable as a whole.
// Idea B (owner, 2026-12-17): a line's note in italics, its actions as small
// icon rows in a card (they used to be gold text links strung together).
function metaIcon(label: string): ComponentProps<typeof Ionicons>['name'] {
  const l = label.toLowerCase();
  if (l.includes('document')) return 'document-text-outline';
  if (l.includes('recalculate') || l.includes('calculate') || l.includes('refresh')) return 'refresh-outline';
  if (l.includes('auto update')) return 'flash-outline';
  if (l.includes('pass')) return 'ticket-outline';
  if (l.includes('precise')) return 'create-outline';
  return 'list-outline';
}
// `heading`: a title inside the bubble, above its actions, styled like the
// Total Purchase / Current Value labels (owner, 2026-12-17).
function MetaLine({ text, heading, links = [], style }: { text?: string; heading?: string; links?: MetaLink[]; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[styles.metaRow, style]}>
      {text ? <Text style={styles.metaText}>{text}</Text> : null}
      {heading && !links.length ? <Text style={styles.metaText}>{heading}</Text> : null}
      {links.length ? (
        <View style={styles.metaCard}>
          {heading ? <Text style={[styles.headLabel, styles.metaHeading]}>{heading}</Text> : null}
          {links.map((l, i) => (
            <TouchableOpacity key={l.label} style={[styles.metaAction, (i > 0 || !!heading) && styles.metaActionRule]} onPress={l.onPress} activeOpacity={0.7} accessibilityRole="button">
              <IconBadge name={metaIcon(l.label)} size={28} />
              <Text style={styles.metaActionText}>{l.label}</Text>
              <Text style={styles.metaChev}>›</Text>
            </TouchableOpacity>
          ))}
        </View>
      ) : null}
    </View>
  );
}

// A thin gold bar for a row's share (owner, 2026-12-17).
function ShareBar({ n, total }: { n: number; total: number }) {
  const w = total > 0 ? Math.max(0, Math.min(100, (n / total) * 100)) : 0;
  return <View style={styles.bar}><View style={[styles.barFill, { width: `${w}%` }]} /></View>;
}

function WineLine({ wine: w, last }: { wine: CellarWine; last: boolean }) {
  return (
    <TouchableOpacity style={[styles.wineRow, last && styles.wineRowLast]} onPress={() => router.push(`/cellar/${w.id}`)} activeOpacity={0.7}>
      <Text style={styles.wineName} numberOfLines={1}>{[...wineNameParts(w.producer, w.wine_name), w.vintage].filter(Boolean).join(' ')}</Text>
      <Text style={styles.wineMeta} numberOfLines={1}>
        {[w.region, `${qty(w)} × ${bottleSizeLabel(w.bottle_size_ml ?? 750)}`].filter(Boolean).join(' · ')}
      </Text>
    </TouchableOpacity>
  );
}

// The Drinking Window section is the page's list: its bucket rows, and the
// wines of whichever bucket is open, are virtualised (a large cellar can open
// thousands of them).
type WindowRow =
  | { kind: 'bucket'; key: string; status: WindowStatus; label: string; count: number }
  | { kind: 'awaiting'; key: string; count: number }
  | { kind: 'wine'; key: string; wine: CellarWine; last: boolean };

function wineRows(group: string, wines: CellarWine[]): WindowRow[] {
  return wines.map((wine, i) => ({ kind: 'wine', key: `${group}:${wine.id}`, wine, last: i === wines.length - 1 }));
}

export default function CellarStatsScreen() {
  const { session } = useAuth();
  const userId = session?.user.id;
  const { wines, isLoading, isError } = useCellar();
  const { preferences } = usePreferences();
  const { role, ownerId } = useCellarContext();
  const canEdit = role !== 'view';
  const qc = useQueryClient();
  const refreshCellar = () => invalidateCellarViews(qc);
  const bulk = useBulkIntel(refreshCellar);
  // What the last bulk run started from here updates, for its progress screen:
  // values ("Valuing your cellar…") or drinking windows.
  const [bulkWhat, setBulkWhat] = useState<'values' | 'intel'>('values');
  const startBulk = (targets: CellarWine[], what: 'values' | 'intel', action: string) => {
    setBulkWhat(what);
    bulk.start(targets, what, action);
  };

  const [editor, setEditor] = useState<EditorMode | null>(null);
  const [expanded, setExpanded] = useState<WindowStatus | 'awaiting' | null>(null);
  const [windowEditorOpen, setWindowEditorOpen] = useState(false);
  const [regionEditorOpen, setRegionEditorOpen] = useState(false);
  const [refreshing, setRefreshing] = useState(false);

  useEffect(() => {
    const cellarId = ownerId ?? userId;
    if (!userId || !cellarId || !canEdit || repairedThisSession.has(cellarId)) return;
    repairedThisSession.add(cellarId);
    void repairRackedWines(userId).then((fixed) => { if (fixed > 0) invalidateCellarViews(qc); });
  }, [userId, ownerId, canEdit, qc]);

  const stats = useMemo(() => cellarStats(wines), [wines]);

  // What each bulk valuation would update: only wines that need it, never
  // imported ones, nor those a recent run couldn't value (useBulkIntel.eligible;
  // empty for view-only members, which hides the links).
  //
  // A value is in the wrong currency when it isn't in the default currency —
  // the user's own, which is only known for their own cellar. In a shared cellar
  // the owner's currency isn't known here, so a member's run never re-values a
  // wine just for its currency (it would flip back and forth between the two).
  const defaultCurrency = currencyOf(preferences?.defaultCurrency);
  const ownCellar = role === 'owner';
  const { eligible } = bulk;
  const targets = useMemo(() => {
    const wrongCurrency = (w: CellarWine) => ownCellar && w.estimated_value != null && currencyOf(w.estimated_value_currency) !== defaultCurrency;
    const now = Date.now();
    const staleCurrency = eligible(wines.filter(wrongCurrency));
    return {
      recalculate: eligible(wines.filter((w) => !w.estimated_value_at || isValueStale(w, now) || wrongCurrency(w))),
      unvaluable: eligible(stats.editorWines.unvaluable),
      staleCurrency,
      staleCurrencyCodes: Array.from(new Set(staleCurrency.map((w) => currencyOf(w.estimated_value_currency)))),
    };
  }, [wines, stats, eligible, ownCellar, defaultCurrency]);

  // "Request a Cellar Pass" beside the not-yet-valued note: the user's own
  // cellar, big enough for a Pass (as on Your Full Cellar List), and no Pass
  // already requested or running.
  const passQuery = useQuery({
    queryKey: ['cellar-pass', userId],
    queryFn: () => fetchMyCellarPass(userId!),
    enabled: !!userId && ownCellar,
  });
  const passOpen = passQuery.data?.status === 'requested' || passQuery.data?.status === 'approved';
  const importedWines = useMemo(() => wines.filter((w) => w.added_via === 'import' && !w.archived_at), [wines]);
  const canRequestPass = canEdit && ownCellar && passQuery.isSuccess && !passOpen && importedWines.length > CELLAR_PASS_MIN_WINES;
  // ---- Wine Intelligence (moved here from Your Full Cellar List, owner 2026-12-17) ----
  // Home-storage wines still missing intel (never imports, nor ones a recent
  // run couldn't value), the imported wines still missing it, and the
  // Import Purchase Price Document prompt.
  const intelWines = useMemo(() => eligible(wines.filter((w) => !w.archived_at && isMissingIntel(w))), [wines, eligible]);
  const importsMissing = useMemo(() => (ownCellar ? importedWines.filter(isMissingIntel) : []), [ownCellar, importedWines]);
  const [intelSheet, setIntelSheet] = useState<{ wines: CellarWine[]; includeImports: boolean } | null>(null);

  // Wines needing intel, broken down by when and how they were added and where
  // they're kept (owner, 2026-12-17): "23/11/26 · 652 bottles · Import Document
  // · External Cellar" with "4 wines require intelligence" beneath.
  const intelNeeded = useMemo(() => {
    const seen = new Set<string>();
    return [...intelWines, ...importsMissing].filter((w) => (seen.has(w.id) ? false : (seen.add(w.id), true)));
  }, [intelWines, importsMissing]);
  const batchKey = (w: CellarWine) => `${dayLabel(w.created_at)}|${sourceLabel(w)}`;
  // Every live wine added in the same go as a wine needing intel (for the
  // batch's bottle count and where it's kept).
  const batchWines = useMemo(() => {
    const keys = new Set(intelNeeded.map(batchKey));
    return keys.size ? wines.filter((w) => !w.archived_at && keys.has(batchKey(w))) : [];
  }, [intelNeeded, wines]);
  const placesQuery = useQuery({
    queryKey: ['intel-batch-places', userId, idsKey(batchWines.map((w) => w.id))],
    queryFn: async () => {
      const [placements, locations] = await Promise.all([
        fetchPlacementsForWines(batchWines.map((w) => w.id)),
        fetchStorageLocations(userId!),
      ]);
      const external = new Set(locations.filter((l) => l.is_external).map((l) => l.id));
      const where = new Map<string, string>();
      for (const p of placements) {
        const label = p.storage_location_id && external.has(p.storage_location_id) ? 'External Cellar' : 'Home Storage';
        if (where.get(p.cellar_wine_id) !== 'External Cellar') where.set(p.cellar_wine_id, label);
      }
      return where;
    },
    enabled: !!userId && batchWines.length > 0,
    staleTime: 60_000,
  });
  const intelBatches = useMemo(() => {
    const where = placesQuery.data;
    const placeOf = (w: CellarWine) => (where ? (where.get(w.id) ?? 'Full Cellar List') : null);
    const needIds = new Set(intelNeeded.map((w) => w.id));
    const groups = new Map<string, { key: string; at: string; date: string; source: string; place: string | null; bottles: number; need: CellarWine[]; imports: boolean }>();
    for (const w of batchWines) {
      const place = placeOf(w);
      const key = `${batchKey(w)}|${place ?? ''}`;
      const g = groups.get(key) ?? { key, at: w.created_at, date: dayLabel(w.created_at), source: sourceLabel(w), place, bottles: 0, need: [], imports: false };
      g.bottles += w.quantity ?? 0;
      if (needIds.has(w.id)) { g.need.push(w); if (w.added_via === 'import') g.imports = true; }
      groups.set(key, g);
    }
    return [...groups.values()].filter((g) => g.need.length > 0).sort((a, b) => (a.at < b.at ? 1 : -1));
  }, [batchWines, intelNeeded, placesQuery.data]);
  // Started once the list sheet has closed: iOS can't present the progress
  // pop-up while another modal is still dismissing (bug check, 2026-12-17).
  const runIntel = (ws: CellarWine[], includeImports = false) => {
    setBulkWhat('intel');
    setTimeout(() => { void bulk.runNow(ws, { includeImports }); }, Platform.OS === 'ios' ? 400 : 0);
  };
  const newestUnpricedAt = useMemo(() => wines.reduce<string>((latest, w) => (
    (w.purchase_price == null || w.purchase_price_estimated) && w.created_at > latest ? w.created_at : latest
  ), ''), [wines]);
  const priceDocKey = userId ? `vinster_price_doc_prompt_${userId}` : null;
  const [priceDocDismissedAt, setPriceDocDismissedAt] = useState<string | null | undefined>(undefined);
  useEffect(() => {
    if (!priceDocKey) return;
    AsyncStorage.getItem(priceDocKey).then((v) => setPriceDocDismissedAt(v), () => setPriceDocDismissedAt(null));
  }, [priceDocKey]);
  const showPriceDoc = canEdit && !!newestUnpricedAt && priceDocDismissedAt !== undefined && (!priceDocDismissedAt || newestUnpricedAt > priceDocDismissedAt);
  function dismissPriceDoc() {
    setPriceDocDismissedAt(newestUnpricedAt);
    if (priceDocKey) AsyncStorage.setItem(priceDocKey, newestUnpricedAt).catch(() => {});
  }

  // A Cellar Pass that has started: imported wines still waiting for it.
  const passRunning = ownCellar && passQuery.data?.status === 'approved' && !!passQuery.data.terms_accepted_at;
  const passToGo = useMemo(() => (passRunning ? importedWines.filter(isMissingIntel).length : 0), [passRunning, importedWines]);
  const [passFormOpen, setPassFormOpen] = useState(false);

  const windowRows = useMemo(() => {
    const rows: WindowRow[] = [];
    for (const b of WINDOW_BUCKETS) {
      const inBucket = stats.byWindow[b.status];
      rows.push({ kind: 'bucket', key: b.status, status: b.status, label: b.label, count: inBucket.length });
      if (expanded === b.status) rows.push(...wineRows(b.status, inBucket));
    }
    if (stats.awaitingWindow.length > 0) {
      rows.push({ kind: 'awaiting', key: 'awaiting', count: stats.awaitingWindow.length });
      if (expanded === 'awaiting') rows.push(...wineRows('awaiting', stats.awaitingWindow));
    }
    return rows;
  }, [stats, expanded]);

  async function onRefresh() {
    setRefreshing(true);
    try { await qc.invalidateQueries({ queryKey: ['cellar', userId] }); }
    finally { setRefreshing(false); }
  }

  function onEditorSaved() {
    refreshCellar();
    setEditor(null);
  }

  if (isLoading) {
    return (
      <View style={styles.center}>
        <ActivityIndicator color={colors.gold} />
      </View>
    );
  }

  const { totalWines, totalBottles, topRegions, classifiedBottles, notYetValued, editorWines } = stats;
  // Wines in a drinking-window bucket — the buckets are a share of these, so
  // they read as a maturity mix rather than diluted by wines with no window yet.
  const winesWithWindow = WINDOW_BUCKETS.reduce((n, b) => n + stats.byWindow[b.status].length, 0);
  const lastEstimateDate = stats.lastEstimateAt
    ? new Date(stats.lastEstimateAt).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' })
    : null;
  const openEditor = (mode: EditorMode) => () => setEditor(mode);
  const pctText = (pct: number) => `${pct >= 0 ? '▲' : '▼'} ${Math.abs(pct).toFixed(1)}%`;
  const changeCircles = [
    ...stats.totalChange.map((e) => ({
      key: `total-${e.code}`,
      label: `Change Since Purchase${stats.totalChange.length > 1 ? ` ${e.code}` : ''}`,
      figure: pctText(e.pct),
      body: `Total Current Value ${fmt0(e.worth, e.code)} against Total Purchase Value ${fmt0(e.paid, e.code)}. Wines not yet valued count as nothing here, so this changes as they are valued.`,
    })),
    ...stats.change.map((e) => ({
      key: `pair-${e.code}`,
      label: `Like for Like${stats.change.length > 1 ? ` ${e.code}` : ''}`,
      figure: pctText(e.pct),
      body: `${fmt0(e.paid, e.code)} paid, now worth ${fmt0(e.worth, e.code)}, across the ${winesLabel(stats.pairedWines)} with both a purchase price and a current value.`,
    })),
  ];
  // Wines missing a purchase price and/or a current value — each wine counted
  // once, however many it's missing (owner, 2026-12-17).
  const missingValueCount = new Set([...editorWines.noPurchase, ...notYetValued, ...editorWines.unvaluable].map((w) => w.id)).size;
  const editorSpec = editor ? EDITORS[editor] : null;

  const header = (
    <>
      {isError ? (
        // Without this the tiles below read 0 bottles / £0 on a failed fetch,
        // which looks like the cellar was wiped rather than a network problem.
        <View style={styles.emptyBanner}>
          <Text style={styles.emptyBannerTitle}>Couldn&apos;t load your cellar</Text>
          <Text style={styles.emptyBannerBody}>
            These figures are incomplete. Check your connection and pull down to refresh — your wines are safe.
          </Text>
        </View>
      ) : totalWines === 0 ? (
        <View style={styles.emptyBanner}>
          <Text style={styles.emptyBannerTitle}>Your cellar is empty</Text>
          <Text style={styles.emptyBannerBody}>
            Add wines to your cellar and these stats will fill in automatically. The fields below show you what&apos;s tracked.
          </Text>
        </View>
      ) : null}

      {/* Top summary — the app's gold stat bar: wines · bottles (regions are
          in Region of Origin, above Style). */}
      <View style={styles.summaryBar}>
        <Text style={styles.summaryLine}>
          {totalWines} {totalWines === 1 ? 'Wine' : 'Wines'} · {totalBottles} {totalBottles === 1 ? 'Bottle' : 'Bottles'}
        </Text>
      </View>

      {canEdit && (intelWines.length > 0 || importsMissing.length > 0 || showPriceDoc) ? (
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>
            Wine Intelligence{intelNeeded.length > 0 ? ` · ${intelNeeded.length} ${intelNeeded.length === 1 ? 'Wine' : 'Wines'} Missing Intel` : ''}
          </Text>
          <Text style={styles.sectionLine}>Producer & regional information, maturity, and critic scores</Text>
          <View style={styles.intelCard}>
            {/* Titled like Total Purchase Value (owner, 2026-12-17). */}
            {intelBatches.length > 0 ? <Text style={[styles.headLabel, styles.intelHeading]}>Cellar Imports</Text> : null}
            {intelBatches.map((g) => (
              <TouchableOpacity
                key={g.key}
                style={[styles.intelRow, styles.intelRule]}
                // More than 10 imported wines: the Cellar Pass pop-up on Your
                // Full Cellar List; otherwise update them here.
                onPress={() => (g.imports && g.need.length > 10
                  ? router.push('/cellar/list?imports=1' as any)
                  : setIntelSheet({ wines: g.need, includeImports: g.imports }))}
                activeOpacity={0.7}
                accessibilityRole="button"
              >
                <IconBadge name={g.source === 'Import Document' ? 'download-outline' : g.source === 'Receipt' ? 'receipt-outline' : 'create-outline'} size={32} />
                <View style={{ flex: 1 }}>
                  {/* The date on its own line, then the stats, then what needs intel. */}
                  <Text style={styles.intelBatch}>{g.date}</Text>
                  <Text style={styles.intelStats}>
                    {[`${g.bottles} ${g.bottles === 1 ? 'bottle' : 'bottles'}`, g.source, g.place].filter(Boolean).join(' · ')}
                  </Text>
                  <Text style={styles.intelSub}>
                    {g.need.length === 1 ? '1 wine requires intelligence' : `${g.need.length} wines require intelligence`}
                    {g.imports && g.need.length > 10 ? ' · Cellar Pass' : ''}
                  </Text>
                </View>
                <Text style={styles.intelChev}>›</Text>
              </TouchableOpacity>
            ))}
            {showPriceDoc ? (
              <View style={[styles.intelRow, intelBatches.length > 0 && styles.intelRule]}>
                <TouchableOpacity style={{ flexDirection: 'row', alignItems: 'center', gap: 12, flex: 1 }} onPress={() => router.push('/cellar/import-cellar?source=prices' as any)} activeOpacity={0.7} accessibilityRole="button">
                  <IconBadge name="receipt-outline" size={32} />
                  <View style={{ flex: 1 }}>
                    <Text style={styles.intelTitle}>Import Purchase Price Document</Text>
                    <Text style={styles.intelSub}>From a receipt or invoice</Text>
                  </View>
                </TouchableOpacity>
                <TouchableOpacity onPress={dismissPriceDoc} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }} accessibilityLabel="Dismiss">
                  <Text style={styles.intelX}>✕</Text>
                </TouchableOpacity>
              </View>
            ) : null}
          </View>
        </View>
      ) : null}

      <View style={styles.section}>
        <Text style={styles.sectionTitle}>
          Cellar Value{missingValueCount > 0 ? ` · ${missingValueCount} ${missingValueCount === 1 ? 'Wine' : 'Wines'} Missing Intel` : ''}
        </Text>
        <Text style={styles.sectionLine}>Purchase vs. Estimated Value</Text>
        {/* Change Since Purchase and Like for Like as circles, like the
            Review tab's (owner, 2026-12-17); tap one for how it's worked out. */}
        {changeCircles.length > 0 ? (
          <View style={styles.circleRow}>
            {changeCircles.map((c) => (
              <TouchableOpacity key={c.key} style={styles.circleItem} onPress={() => showAlert({ title: c.label, body: c.body })} activeOpacity={0.75} accessibilityRole="button" accessibilityLabel={`${c.label} ${c.figure}`}>
                <View style={styles.circle}>
                  <Text style={styles.circleFigure} numberOfLines={1} adjustsFontSizeToFit>{c.figure}</Text>
                </View>
                <Text style={styles.circleLabel}>{c.label}</Text>
              </TouchableOpacity>
            ))}
          </View>
        ) : null}

        <View style={styles.headCard}>
          <Text style={styles.headLabel}>Total Purchase Value</Text>
          <Text style={[styles.headAmount, !stats.purchaseTotal && styles.valueAmountMuted]}>{stats.purchaseTotal || '—'}</Text>
        </View>
        {editorWines.noPurchase.length > 0 ? (
          <MetaLine
            heading={editorWines.noPurchase.length === 1 ? '1 Wine Missing Purchase Value' : `${editorWines.noPurchase.length} Wines Missing Purchase Values`}
            links={canEdit ? [
              { label: 'View Wines to Update', onPress: openEditor('addPurchasePrices') },
            ] : []}
          />
        ) : null}
        {editorWines.estimatedPurchase.length > 0 ? (
          <MetaLine
            heading={editorWines.estimatedPurchase.length === 1 ? '1 Estimated Purchase Value' : `${editorWines.estimatedPurchase.length} Estimated Purchase Values`}
            links={canEdit ? [{ label: 'View Wines to Add Precise Purchase Value', onPress: openEditor('reviewEstimatedPurchases') }] : []}
          />
        ) : null}
        {/* Its own button, below the purchase bubbles (owner, 2026-12-17). */}
        {canEdit ? (
          <MetaLine links={[{ label: 'Add purchase prices from a document', onPress: () => router.push('/cellar/import-cellar?source=prices' as any) }]} />
        ) : null}

        <View style={styles.headCard}>
          <Text style={styles.headLabel}>Total Current Value</Text>
          <Text style={[styles.headAmount, !stats.valueTotal && styles.valueAmountMuted]}>{stats.valueTotal || '—'}</Text>
          {/* Last valuation + Recalculate, under a rule (owner, 2026-12-17). */}
          {totalWines > 0 && (lastEstimateDate || targets.recalculate.length > 0) ? (
            <View style={styles.headFoot}>
              {lastEstimateDate ? <Text style={styles.headFootText}>Last valuation: {lastEstimateDate}</Text> : null}
              {targets.recalculate.length > 0 ? (
                <TouchableOpacity
                  style={styles.headFootAction}
                  onPress={() => startBulk(targets.recalculate, 'values', lastEstimateDate ? 'Recalculate' : 'Calculate cellar value')}
                  activeOpacity={0.7}
                  accessibilityRole="button"
                >
                  <IconBadge name="refresh-outline" size={28} />
                  <Text style={styles.metaActionText}>{lastEstimateDate ? 'Recalculate' : 'Calculate cellar value'}</Text>
                  <Text style={styles.metaChev}>›</Text>
                </TouchableOpacity>
              ) : null}
            </View>
          ) : null}
        </View>
        {totalWines > 0 ? (
          <View style={styles.estimateMetaStack}>
            {canEdit || notYetValued.length > 0 ? (
              <MetaLine
                heading={notYetValued.length > 0 ? (notYetValued.length === 1 ? '1 Missing Current Value' : `${notYetValued.length} Missing Current Values`) : undefined}
                links={!canEdit ? [] : [
                  ...(notYetValued.length > 0 ? [{ label: 'View Wines to Update', onPress: openEditor('addValuesNotYetValued') }] : []),
                  { label: 'Add Prices from a Document', onPress: () => router.push('/cellar/import-cellar?source=values' as any) },
                ]}
              />
            ) : null}
            {/* Wines Vinster tried but couldn't value. */}
            {editorWines.unvaluable.length > 0 ? (
              <MetaLine
                heading={editorWines.unvaluable.length === 1 ? "1 Wine Vinster Couldn't Value" : `${editorWines.unvaluable.length} Wines Vinster Couldn't Value`}
                links={canEdit ? [
                  // No Auto Update: Vinster already tried — these are filled by hand (owner, 2026-12-17).
                  { label: 'View Wines to Update', onPress: openEditor('addCurrentValues') },
                ] : []}
              />
            ) : null}
            {/* Values stored in another currency (the default was changed after
                valuing): re-value them so Total Current Value isn't mixed. */}
            {targets.staleCurrency.length > 0 ? (
              <MetaLine
                text={`${targets.staleCurrency.length} valued in ${targets.staleCurrencyCodes.length === 1 ? targets.staleCurrencyCodes[0] : 'another currency'}`}
                links={[{ label: `Refresh in ${defaultCurrency}`, onPress: () => startBulk(targets.staleCurrency, 'values', `Refresh in ${defaultCurrency}`) }]}
              />
            ) : null}
          </View>
        ) : null}

        {passRunning && passToGo > 0 ? (
              <MetaLine text={`Cellar Pass underway, ${passToGo} ${passToGo === 1 ? 'wine' : 'wines'} to go`} />
            ) : null}
      </View>

      <View style={styles.windowHead}>
        <Text style={styles.sectionTitle}>Drinking Window</Text>
      </View>
    </>
  );

  const footer = (
    <>
      <View style={styles.windowEnd} />
      {topRegions.length > 0 ? (
        // Region of Origin (owner, 2026-12-17): moved from the summary bar,
        // laid out like Style. Shares are of bottles with a known region.
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Region of Origin</Text>
          {regionRows(topRegions, classifiedBottles).map((r) => (
            <View key={r.label} style={styles.breakdownRow}>
              <Text style={styles.breakdownLabel}>{r.label}</Text>
              <ShareBar n={r.bottles} total={classifiedBottles} />
              <Text style={styles.breakdownCount}>{r.bottles}</Text>
              <Text style={styles.breakdownPct}>{pct(r.bottles, classifiedBottles)}</Text>
            </View>
          ))}
          {totalBottles - classifiedBottles > 0 ? (
            // As Drinking Window's "awaiting" row: the note, then the bubble.
            <MetaLine
              style={{ marginTop: 4 }}
              text={`Of ${classifiedBottles} ${classifiedBottles === 1 ? 'bottle' : 'bottles'} with a known region · ${totalBottles - classifiedBottles} still unclassified`}
              links={canEdit && stats.unclassifiedWines.length > 0
                ? [{ label: 'View Wines to Update', onPress: () => setRegionEditorOpen(true) }]
                : []}
            />
          ) : null}
        </View>
      ) : null}
      <View style={styles.section}>
        <Text style={styles.sectionTitle}>Style</Text>
        {STYLE_BUCKETS.map((bucket) => (
          <View key={bucket} style={styles.breakdownRow}>
            <Text style={styles.breakdownLabel}>{bucket}</Text>
            <ShareBar n={stats.styleBottles[bucket]} total={totalBottles} />
            <Text style={styles.breakdownCount}>{stats.styleBottles[bucket]}</Text>
            <Text style={styles.breakdownPct}>{pct(stats.styleBottles[bucket], totalBottles)}</Text>
          </View>
        ))}
      </View>
    </>
  );

  function renderWindowRow({ item }: { item: WindowRow }) {
    if (item.kind === 'wine') {
      return <View style={styles.windowWines}><WineLine wine={item.wine} last={item.last} /></View>;
    }
    if (item.kind === 'awaiting') {
      // Opening a wine generates its intel, window included.
      return (
        <View style={styles.windowItem}>
          <MetaLine
            style={styles.awaitingRow}
            text={`${winesLabel(item.count)} awaiting a drinking window`}
            // Editors get the same "View Wines to Update" sheet as the values
            // above; view-only members still see the list here.
            links={[{ label: canEdit ? 'View Wines to Update' : 'View Wines', onPress: canEdit ? () => setWindowEditorOpen(true) : () => setExpanded((e) => (e === 'awaiting' ? null : 'awaiting')) }]}
          />
        </View>
      );
    }
    const open = expanded === item.status;
    return (
      <TouchableOpacity
        style={[styles.windowItem, styles.breakdownRow]}
        onPress={() => setExpanded(open ? null : item.status)}
        disabled={item.count === 0}
        activeOpacity={0.7}
      >
        <View style={styles.conditionLabelWrap}>
          <Text style={styles.conditionLabelText}>{item.label}</Text>
          <Text style={[styles.conditionChevron, item.count === 0 && { opacity: 0.25 }]}>{open ? '⌃' : '⌄'}</Text>
        </View>
        <ShareBar n={item.count} total={winesWithWindow} />
        <Text style={styles.breakdownCount}>{item.count}</Text>
        <Text style={styles.breakdownPct}>{pct(item.count, winesWithWindow)}</Text>
      </TouchableOpacity>
    );
  }

  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <TouchableOpacity onPress={() => router.back()}>
          <Text accessibilityLabel="Back" style={styles.backText}>←</Text>
        </TouchableOpacity>
        <Text style={styles.title}>Cellar Statistics</Text>
        <View style={{ width: 40 }} />
      </View>

      <FlatList
        data={windowRows}
        keyExtractor={(r) => r.key}
        renderItem={renderWindowRow}
        ListHeaderComponent={header}
        ListFooterComponent={footer}
        contentContainerStyle={{ paddingBottom: 80 }}
        refreshControl={<RefreshControl refreshing={refreshing} onRefresh={onRefresh} tintColor={colors.gold} />}
      />

      {canEdit ? (
        <WineValueEditorModal
          visible={editorSpec != null}
          field={editorSpec?.field ?? 'purchase_price'}
          seedField={editorSpec?.seedField}
          saveUntouched={editorSpec?.saveUntouched}
          title={editorSpec?.title ?? ''}
          subtitle={editorSpec?.subtitle ?? ''}
          wines={editorSpec ? editorWines[editorSpec.wines] : NO_WINES}
          altAction={editorSpec?.alt ? { label: editorSpec.alt.label, onPress: openEditor(editorSpec.alt.mode) } : undefined}
          currency={defaultCurrency}
          onClose={() => setEditor(null)}
          onSaved={onEditorSaved}
        />
      ) : null}

      {canEdit ? (
        <DrinkingWindowEditorModal
          visible={windowEditorOpen}
          wines={stats.awaitingWindow}
          altAction={bulk.eligible(stats.awaitingWindow).length > 0
            ? { label: 'Auto Update All', onPress: () => { setWindowEditorOpen(false); startBulk(bulk.eligible(stats.awaitingWindow), 'intel', 'Auto Update All'); } }
            : undefined}
          onClose={() => setWindowEditorOpen(false)}
          onSaved={() => { setWindowEditorOpen(false); onEditorSaved(); }}
        />
      ) : null}

      {regionEditorOpen ? (
        <RegionEditorModal
          visible={regionEditorOpen}
          wines={stats.unclassifiedWines}
          onClose={() => setRegionEditorOpen(false)}
          onSaved={() => { setRegionEditorOpen(false); onEditorSaved(); }}
        />
      ) : null}
      <UpdateIntelSheet visible={!!intelSheet} wines={intelSheet?.wines ?? []} onClose={() => setIntelSheet(null)} onUpdate={(ws) => runIntel(ws, !!intelSheet?.includeImports)} />
      <BulkIntelProgress
        progress={bulk.progress}
        title={bulkWhat === 'intel' ? 'Updating drinking windows…' : 'Valuing your cellar…'}
        body={bulkWhat === 'intel' ? 'Vinster is fetching drinking windows, critic scores and market values for your wines.' : undefined}
        onStop={bulk.stop}
      />
      <CellarPassRequestModal
        visible={passFormOpen}
        defaults={{ cellarName: null, wines: importedWines.length, bottles: importedWines.reduce((n, w) => n + (w.quantity ?? 0), 0) }}
        onClose={() => setPassFormOpen(false)}
        onSent={() => void qc.invalidateQueries({ queryKey: ['cellar-pass', userId] })}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  center: { flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: colors.background, padding: spacing.xl },
  header: { paddingTop: 70, paddingHorizontal: spacing.xl, paddingBottom: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  backText: { fontSize: 22, fontFamily: fonts.bodyRegular, color: colors.gold, width: 40 },
  title: { fontSize: 22, fontFamily: fonts.headingSemibold, color: colors.text, letterSpacing: 1 },

  emptyBanner: { paddingHorizontal: spacing.xl, paddingVertical: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border, gap: 4 },
  emptyBannerTitle: { fontSize: 18, fontFamily: fonts.headingBold, color: colors.text },
  emptyBannerBody: { fontSize: 15, fontFamily: fonts.bodyItalic, color: colors.textMuted, lineHeight: 20 },

  // Left-aligned, borderless note lines under the value rows.
  metaRow: { paddingTop: 2, paddingBottom: spacing.xs, alignItems: 'flex-start' },
  metaText: { fontFamily: fonts.bodyItalic, fontSize: 13, color: colors.textMuted },
  metaHeading: { paddingTop: 9, paddingBottom: 7, paddingHorizontal: 12 },
  metaCard: { alignSelf: 'stretch', borderRadius: 12, backgroundColor: 'rgba(0,0,0,0.16)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)', overflow: 'hidden', marginTop: 6, marginBottom: 4 },
  metaAction: { flexDirection: 'row', alignItems: 'center', gap: 10, paddingVertical: 7, paddingHorizontal: 10 },
  metaActionRule: { borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.1)' },
  metaActionText: { flex: 1, fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.text },
  metaChev: { fontSize: 20, color: colors.gold },
  headCard: { borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.16)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)', paddingVertical: spacing.sm, paddingHorizontal: spacing.md, marginTop: spacing.sm, marginBottom: 4 },
  headLabel: { fontFamily: fonts.bodySemibold, fontSize: 11, letterSpacing: 1.2, color: 'rgba(255,255,255,0.75)', textTransform: 'uppercase' },
  headFoot: { borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.14)', marginTop: spacing.sm, paddingTop: spacing.sm },
  headFootText: { fontFamily: fonts.bodyItalic, fontSize: 13, color: colors.textMuted },
  headFootAction: { flexDirection: 'row', alignItems: 'center', gap: 10, paddingTop: 8 },
  headAmount: { fontFamily: fonts.headingBold, fontSize: 30, color: colors.text, marginTop: 2 },
  metaLink: { fontFamily: fonts.headingSemibold, color: colors.gold },
  summaryBar: { alignItems: 'center', paddingVertical: spacing.lg, gap: 6, borderBottomWidth: 1, borderBottomColor: colors.border },
  summaryLine: { fontFamily: fonts.bodySemibold, fontSize: 15, color: colors.gold, letterSpacing: 0.3, textAlign: 'center' },
  summarySub: { fontFamily: fonts.bodySemibold, fontSize: 13, color: colors.text, letterSpacing: 0.3, textAlign: 'center' },
  summaryNote: { fontFamily: fonts.bodyRegular, fontSize: 11, color: colors.textMuted, letterSpacing: 0.2, textAlign: 'center', marginTop: 3 },
  summaryDivider: { alignSelf: 'stretch', height: 1, backgroundColor: colors.border, marginHorizontal: spacing.xl, marginVertical: 2 },
  section: { paddingHorizontal: spacing.xl, paddingVertical: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border },
  intelCard: { borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.16)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)', overflow: 'hidden' },
  intelRow: { flexDirection: 'row', alignItems: 'center', gap: 12, paddingVertical: 10, paddingHorizontal: 12 },
  intelRule: { borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.1)' },
  intelHeading: { paddingTop: 10, paddingBottom: 8, paddingHorizontal: 14 },
  intelStats: { fontFamily: fonts.bodyRegular, fontSize: 13, color: colors.text, marginTop: 1 },
  intelBatch: { fontFamily: fonts.headingSemibold, fontSize: 17, color: colors.text, lineHeight: 21 },
  intelTitle: { fontFamily: fonts.headingSemibold, fontSize: 17, color: colors.text },
  intelSub: { fontFamily: fonts.bodyRegular, fontSize: 12, color: 'rgba(255,255,255,0.75)', marginTop: 1 },
  intelChev: { fontSize: 22, color: colors.gold },
  intelX: { fontSize: 16, color: 'rgba(255,255,255,0.6)', paddingHorizontal: 4 },
  // A line under a section title saying what it covers (owner, 2026-12-17).
  sectionLine: { fontFamily: fonts.bodyItalic, fontSize: 13, color: 'rgba(255,255,255,0.75)', marginTop: -6, marginBottom: spacing.sm },
  sectionTitle: { fontSize: 13, fontFamily: fonts.headingSemibold, color: colors.gold, textTransform: 'uppercase', letterSpacing: 1, marginBottom: spacing.md },
  circleRow: { flexDirection: 'row', justifyContent: 'center', gap: spacing.xl, marginTop: spacing.xs, marginBottom: spacing.sm },
  circleItem: { width: 110, alignItems: 'center', gap: 6 },
  circle: { width: 78, height: 78, borderRadius: 39, borderWidth: 1, borderColor: 'rgba(224,184,74,0.6)', backgroundColor: 'rgba(224,184,74,0.16)', alignItems: 'center', justifyContent: 'center', paddingHorizontal: 6 },
  circleFigure: { fontFamily: fonts.headingBold, fontSize: 18, color: colors.gold },
  circleLabel: { fontFamily: fonts.bodySemibold, fontSize: 12, color: colors.text, textAlign: 'center' },
  valueRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', paddingVertical: 4 },
  valueLabel: { fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, flexShrink: 1 },
  valueLabelUnderlined: { textDecorationLine: 'underline' },
  valueAmount: { fontSize: 17, fontFamily: fonts.bodyBold, color: colors.text, marginLeft: spacing.md },
  valueAmountMuted: { color: colors.textMuted, fontFamily: fonts.bodyItalic },
  estimateMetaStack: { marginTop: spacing.sm, gap: 4 },
  changeStack: { flexDirection: 'row', gap: spacing.sm, flexWrap: 'wrap', justifyContent: 'flex-end' },
  likeForLikeRow: { marginTop: spacing.sm },
  changePct: { fontSize: 15, fontFamily: fonts.bodySemibold, color: colors.gold },

  // The Drinking Window section is split across the list's header, rows and
  // footer, so its padding and closing border are set per piece.
  windowHead: { paddingHorizontal: spacing.xl, paddingTop: spacing.lg },
  windowItem: { paddingHorizontal: spacing.xl },
  windowWines: { paddingLeft: spacing.xl + 18, paddingRight: spacing.xl },
  windowEnd: { paddingBottom: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border },
  awaitingRow: { marginTop: spacing.sm },

  breakdownRow: { flexDirection: 'row', alignItems: 'center', paddingVertical: 6 },
  breakdownLabel: { width: 132, fontFamily: fonts.bodySemibold, fontSize: 15, color: colors.text },
  breakdownCount: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.textMuted, width: 36, textAlign: 'right' },
  bar: { flex: 1, height: 6, borderRadius: 3, backgroundColor: 'rgba(255,255,255,0.12)', overflow: 'hidden', marginHorizontal: spacing.sm },
  barFill: { height: '100%', backgroundColor: colors.gold },
  breakdownPct: { fontFamily: fonts.bodyBold, fontSize: 15, color: colors.gold, width: 60, textAlign: 'right' },
  // Label + chevron grouped on the left, so the chevron reads as "Too Young ⌄"
  // rather than sitting at the far right next to the percentage.
  conditionLabelWrap: { width: 132, flexDirection: 'row', alignItems: 'center' },
  conditionLabelText: { fontFamily: fonts.bodySemibold, fontSize: 15, color: colors.text },
  conditionChevron: { fontSize: 15, color: colors.gold, marginLeft: spacing.xs },
  wineRow: { paddingVertical: spacing.xs, borderBottomWidth: 1, borderBottomColor: colors.border },
  wineRowLast: { marginBottom: spacing.sm },
  wineName: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.text },
  wineMeta: { fontFamily: fonts.bodyRegular, fontSize: 12, color: colors.textMuted, marginTop: 2 },
});
