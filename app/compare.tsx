import { FindInMarketRow } from '../src/components/FindInMarketRow';
import { useEffect, useMemo, useState } from 'react';
import { View, Text, TouchableOpacity, ScrollView, StyleSheet } from 'react-native';
import { router } from 'expo-router';
import { useKeepAwake } from 'expo-keep-awake';
import { useCompareStore } from '../src/stores/compareStore';
import { runComparison, compareMode, type Comparison, type CompareWineInput } from '../src/api/compareWines';
import { usePreferences } from '../src/hooks/usePreferences';
import { useChosenWines } from '../src/hooks/useChosenWines';
import { chosenByWineKey } from '../src/utils/reviewIndex';
import { SearchProgress } from '../src/components/SearchProgress';
import { MessageScreen } from '../src/components/MessageScreen';
import { isNetworkError } from '../src/api/invokeResilient';
import { wineHeaderLine } from '../src/utils/wineHeader';
import { stageFrom, STAGE_LABEL } from '../src/utils/maturity';
import { wineNameKey } from '../src/utils/wineIdentity';
import { tidyWineRegion } from '../src/utils/regionFormat';
import { formatCurrency, currencySymbol } from '../src/constants/currency';
import { colors, spacing } from '../src/constants/theme';
import { fonts } from '../src/constants/fonts';
import { bordeauxInfoFor } from '../src/constants/bordeauxClassification';
import { showAlert } from '../src/components/AppAlert';
import { DrinkingWindowSheet } from '../src/components/winecard/DrinkingWindowSheet';
import { useLabelStore } from '../src/stores/labelStore';
import { fetchAutoLabelUri } from '../src/api/label';
import { withBordeauxInfo } from '../src/constants/bordeauxClassification';

// Compare Wines or Vintages — results. The wines come from Home's Compare
// Wines pop-up (compareStore). Shows the Vintage & Market Comparison table,
// drink now / lay down / best value, the market (and, for different wines,
// region & grape) comparison, the Inside Line, then a detailed card per wine.

// "Château Lafite Rothschild, Pauillac, 1er Cru Classé 2010 & 2020": the full
// wine name (producer, cuvée, appellation, classification where known) and the
// vintages being compared.
function vintageHeading(wines: CompareWineInput[]): string {
  const w = wines[0];
  const bdx = bordeauxInfoFor(w.producer);
  const name = (w.wineName ?? '').trim();
  const cuvee = name && name.toLowerCase() !== (w.producer ?? '').trim().toLowerCase() ? name : null;
  const region = (tidyWineRegion(w.region || bdx?.appellation || null) ?? '').split(',')[0].trim() || null;
  const already = `${cuvee ?? ''} ${region ?? ''}`.toLowerCase();
  const cru = bdx?.classification && !already.includes(bdx.classification.toLowerCase()) ? bdx.classification : null;
  const title = [w.producer, cuvee, region, cru].filter(Boolean).join(', ');
  const years = [...new Set(wines.map((x) => x.vintage))].sort();
  const yearText = years.length > 1 ? `${years.slice(0, -1).join(', ')} & ${years[years.length - 1]}` : years[0] ?? '';
  return `${title} ${yearText}`.trim();
}

// The window's stage, from its years (utils/maturity), as on every card.
const stageText = (from: number | null | undefined, to: number | null | undefined, status: string | null | undefined): string => {
  const st = stageFrom(from ?? null, to ?? null, status);
  return st === 'unknown' ? '' : STAGE_LABEL[st];
};

export default function CompareScreen() {
  useKeepAwake();
  const wines = useCompareStore((s) => s.wines);
  // "Compare producers without a specific vintage" (owner, 2026-12-14).
  const producers = useCompareStore((s) => s.producers);
  const { preferences } = usePreferences();
  const { chosenWines } = useChosenWines();
  const currency = (preferences?.defaultCurrency ?? 'GBP').toUpperCase();
  const mode = producers ? 'producers' : compareMode(wines);
  const [data, setData] = useState<Comparison | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [attempt, setAttempt] = useState(0);
  // Which wine's Drinking Window slider is open (index), if any.
  const [windowFor, setWindowFor] = useState<number | null>(null);

  useEffect(() => {
    if (wines.length < 2) { router.back(); return; }
    let active = true;
    setData(null);
    setError(null);
    runComparison(wines, currency, producers)
      .then((d) => { if (active) setData(d); })
      .catch((e) => {
        if (!active) return;
        setError(isNetworkError(e)
          ? "Vinster couldn't reach the internet. Find better reception and try again."
          : e instanceof Error ? e.message : "Vinster couldn't compare these wines just now. Please try again.");
      });
    return () => { active = false; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [attempt]);

  // The user's own most recent review of each wine + vintage, if any.
  const myReviews = useMemo(() => wines.map((w) => {
    const key = wineNameKey(w.producer, w.wineName);
    const mine = (chosenByWineKey(chosenWines).get(key) ?? []).filter((c) => (producers || String(c.vintage ?? 'NV').trim().toUpperCase() === w.vintage.toUpperCase())
      && (!!(c.tasting_note && c.tasting_note.trim()) || c.user_score != null));
    if (!mine.length) return null;
    return [...mine].sort((a, b) => new Date(b.reviewed_at ?? b.chosen_at).getTime() - new Date(a.reviewed_at ?? a.chosen_at).getTime())[0];
  }), [wines, chosenWines]);

  // Producers mode has no vintage to show.
  const nameOf = (w: CompareWineInput) => wineHeaderLine(w.producer, w.wineName, producers ? null : w.vintage);
  const shortName = (w: CompareWineInput) => mode === 'vintages' ? w.vintage : nameOf(w);

  if (error) {
    return (
      <MessageScreen
        title="Please try again"
        body={error}
        action={{ label: 'Try Again', onPress: () => setAttempt((n) => n + 1) }}
        onBack={() => router.back()}
      />
    );
  }

  if (!data) {
    return (
      <SearchProgress
        title={mode === 'vintages' ? 'Comparing your vintages…' : mode === 'producers' ? 'Comparing your producers…' : 'Comparing your wines…'}
        subtitle="Vinster needs up to a minute for your comparison"
        body="Vinster is weighing critic scores, market prices, drinking windows and the character of each vintage side by side."
        durationMs={60000}
      />
    );
  }

  const sym = currencySymbol(data.currency);
  const price = (i: number) => data.market[i]?.price ?? data.wines[i]?.estimatedValue ?? null;
  const score = (i: number) => data.wines[i]?.criticScore ?? data.market[i]?.score ?? null;
  const ppt = (i: number) => { const p = price(i); const s = score(i); return p != null && s ? p / s : null; };
  const topScore = Math.max(...wines.map((_, i) => score(i) ?? -1));
  const pptVals = wines.map((_, i) => ppt(i)).filter((v): v is number => v != null);
  const bestPpt = pptVals.length > 1 ? Math.min(...pptVals) : null;
  const anyEstimate = wines.some((_, i) => data.market[i]?.price == null && data.wines[i]?.estimatedValue != null);
  const label = (n: number | undefined) => (n ? shortName(wines[n - 1]) : '');
  // Different wines are numbered in a key above the table; vintages aren't.
  const numbered = mode !== 'vintages';
  // Market Price (wine card) → where the value comes from, as on the intel card.
  function openValueInfo(i: number) {
    const m = data!.market[i];
    const fmt = (n: number) => formatCurrency(n, data!.currency, { decimals: 0 });
    let body: string;
    if (m?.price != null) {
      body = m.min != null && m.max != null && m.min !== m.max
        ? `Wine-Searcher values range from ${fmt(m.min)}–${fmt(m.max)}.`
        : "Wine-Searcher's live market value for this wine.";
    } else if (data!.wines[i]?.estimatedValue != null) {
      body = "This value is Vinster's own estimate — there's no Wine-Searcher price for this exact wine.";
    } else {
      body = "There's no Wine-Searcher price for this wine.";
    }
    showAlert({ title: 'Where this value comes from', body });
  }

  // Price tap → the Wine-Searcher range behind the average (or why there isn't one).
  function showPriceRange(i: number) {
    const m = data!.market[i];
    const w = wines[i];
    const fmt = (n: number) => formatCurrency(n, data!.currency, { decimals: 0 });
    const body = m?.price != null
      ? [
          `Average market price: ${fmt(m.price)}`,
          m.min != null && m.max != null ? `Range: ${fmt(m.min)} – ${fmt(m.max)}` : (producers ? 'Wine-Searcher gave no price range for this wine.' : 'Wine-Searcher gave no price range for this vintage.'),
          producers ? 'Source: Wine-Searcher listings across all vintages.' : 'Source: Wine-Searcher listings for this exact vintage.',
        ].join('\n')
      : (producers ? "Wine-Searcher had no listing for this wine, so the price shown is Vinster's estimate." : "Wine-Searcher had no listing for this vintage, so the price shown is Vinster's estimate.");
    showAlert({ title: nameOf(w), body });
  }

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={{ paddingTop: 56, paddingBottom: 60 }}>
        <View style={styles.topBar}>
          <TouchableOpacity onPress={() => router.back()} hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }}>
            <Text accessibilityLabel="Back" style={styles.backArrow}>←</Text>
          </TouchableOpacity>
        </View>

        <View style={styles.header}>
          <Text style={styles.title}>{mode === 'vintages' ? 'Compare Vintages' : mode === 'producers' ? 'Compare Producers' : 'Compare Wines'}</Text>
          {mode === 'vintages' ? (
            <>
              <Text style={styles.subtitle}>{vintageHeading(wines)}</Text>
              {(wines[0].grape || data.market.find((m) => m.grape)?.grape) ? (
                <Text style={styles.grapeLine}>{wines[0].grape || data.market.find((m) => m.grape)?.grape}</Text>
              ) : null}
            </>
          ) : null}
        </View>

        <View style={styles.body}>
          {/* Vintage & Market Comparison */}
          {/* Sits right under the header, with space before the wine list (owner, 2026-12-14). */}
          <Text style={[styles.section, styles.firstSection]}>{producers ? 'Producer & Wine Comparison' : 'Vintage & Market Comparison'}</Text>
          {/* Whole wine names don't fit a table column, so each wine gets a
              number here and the table lists the numbers. (Vintages are short
              enough to sit in the table themselves.) */}
          {numbered ? (
            <View style={styles.key}>
              {wines.map((w, i) => (
                <View key={i} style={styles.keyRow}>
                  <Num n={i + 1} />
                  <View style={{ flex: 1 }}>
                    <Text style={styles.keyName}>{nameOf(w)}</Text>
                    {tidyWineRegion(w.region) || w.grape ? <Text style={styles.keyMeta} numberOfLines={1}>{[tidyWineRegion(w.region), w.grape].filter(Boolean).join(' · ')}</Text> : null}
                  </View>
                </View>
              ))}
            </View>
          ) : null}
          {/* No vintages → no market comparison (owner, 2026-12-17): no score /
              price / value table, no picks — reputation, style and terroir instead. */}
          {producers ? (
            <>
              {data.producerComparison || data.marketComparison ? (
                <View style={styles.box}>
                  <Text style={styles.boxTitle}>Reputation, Style & Quality</Text>
                  <Text style={styles.text}>{data.producerComparison ?? data.marketComparison}</Text>
                </View>
              ) : null}
              {data.appellationComparison ? (
                <>
                  <Text style={styles.section}>Appellation & Terroir</Text>
                  <Text style={styles.text}>{data.appellationComparison}</Text>
                </>
              ) : null}
            </>
          ) : (<>
          <View style={styles.table}>
            <View style={[styles.tr, styles.trHead]}>
              <Text style={[styles.td, numbered ? styles.tdNum : styles.tdWine, styles.th]}>{numbered ? '#' : 'Vintage'}</Text>
              <Text style={[styles.td, styles.th]}>Score</Text>
              <Text style={[styles.td, styles.th]}>Price</Text>
              <Text style={[styles.td, styles.th]}>{sym} / pt</Text>
              {producers ? null : <Text style={[styles.td, styles.tdWindow, styles.th]}>Window</Text>}
            </View>
            {wines.map((w, i) => {
              const r = data.wines[i];
              const s = score(i);
              const p = price(i);
              const v = ppt(i);
              return (
                <View key={i} style={styles.tr}>
                  {numbered
                    ? <View style={styles.tdNum}><Num n={i + 1} /></View>
                    : <Text style={[styles.td, styles.tdWine]} numberOfLines={3}>{shortName(w)}</Text>}
                  <Text style={[styles.td, s != null && s === topScore && styles.gold]}>{s ?? '—'}</Text>
                  {/* Tap the price for the Wine-Searcher range. */}
                  <TouchableOpacity style={{ flex: 1 }} onPress={() => showPriceRange(i)} disabled={p == null} activeOpacity={0.6} hitSlop={{ top: 8, bottom: 8 }}>
                    <Text style={[styles.td, p != null && styles.priceLink]}>{p != null ? `${formatCurrency(p, data.currency, { decimals: 0 })}${data.market[i]?.price == null ? '*' : ''}` : '—'}</Text>
                  </TouchableOpacity>
                  <Text style={[styles.td, v != null && v === bestPpt && styles.gold]}>{v != null ? `${sym}${v.toFixed(2)}` : '—'}</Text>
                  {producers ? null : <Text style={[styles.td, styles.tdWindow]}>{r?.drinkingWindowFrom && r?.drinkingWindowTo ? `${r.drinkingWindowFrom}–${r.drinkingWindowTo}` : '—'}{(() => { const t = stageText(r?.drinkingWindowFrom, r?.drinkingWindowTo, r?.drinkingWindowStatus); return t ? `\n${t}` : ''; })()}</Text>}
                </View>
              );
            })}
          </View>
          <Text style={styles.note}>Score: Vinster's consensus critic score{producers ? ' across recent vintages' : ''}. Price: Wine-Searcher average market price{producers ? ' across vintages' : ''}{anyEstimate ? '; * marks Vinster’s estimate where Wine-Searcher had no price' : ''}. Tap a price to see its Wine-Searcher range.</Text>

          {/* The calls */}
          <View style={styles.box}>
            {data.drinkNow && !producers ? <Pick title="Best to Drink Now" name={label(data.drinkNow.wine)} reason={data.drinkNow.reason} /> : null}
            {data.layDown && !producers ? <Pick title="Best to Lay Down" name={label(data.layDown.wine)} reason={data.layDown.reason} /> : null}
            {data.bestValue ? <Pick title="Best Value" name={label(data.bestValue.wine)} reason={data.bestValue.reason} /> : null}
            {data.marketComparison ? (
              <>
                <Text style={styles.boxTitle}>Market Comparison</Text>
                <Text style={styles.text}>{data.marketComparison}</Text>
              </>
            ) : null}
          </View>
          </>)}

          {data.regionGrapeComparison ? (
            <>
              <Text style={styles.section}>Regions & Grapes</Text>
              <Text style={styles.text}>{data.regionGrapeComparison}</Text>
            </>
          ) : null}

          {data.insideLine ? (
            <View style={styles.box}>
              <Text style={styles.boxTitle}>Vinster's Inside Line</Text>
              <Text style={styles.text}>{data.insideLine}</Text>
            </View>
          ) : null}

          {/* One card per wine */}
          {wines.map((w, i) => {
            const r = data.wines[i];
            const mine = myReviews[i];
            return (
              <View key={i} style={styles.card}>
                <View style={styles.cardTitleRow}>
                  {numbered ? <Num n={i + 1} /> : null}
                  <Text style={[styles.cardTitle, { flex: 1 }]}>{nameOf(w)}</Text>
                </View>
                {tidyWineRegion(w.region) || w.grape ? <Text style={styles.cardMeta}>{[tidyWineRegion(w.region), w.grape].filter(Boolean).join(' · ')}</Text> : null}
                {!r?.identified ? (
                  <Text style={[styles.text, { marginTop: spacing.sm }]}>Vinster couldn't confidently identify this wine, so it has left it out of the comparison rather than guess.</Text>
                ) : (
                  <>
                    {/* Tappable, as on the wine intel card: Critic Score and Market
                        Price explain themselves, Drinking Window opens the slider. */}
                    {producers ? (
                      <>
                        {r.reputation || r.reviews ? <Para title="Reputation" text={(r.reputation ?? r.reviews)!} /> : null}
                        {r.houseStyle ? <Para title="House Style" text={r.houseStyle} /> : null}
                        {r.quality ? <Para title="Quality" text={r.quality} /> : null}
                        {r.terroirNote ? <Para title="Appellation & Terroir" text={r.terroirNote} /> : null}
                        {r.rarityNote ? <Para title="Rarity & Market Trends" text={r.rarityNote} /> : null}
                      </>
                    ) : (<>
                    <View style={styles.stats}>
                      <Stat label="Critic Score" value={score(i) != null ? String(score(i)) : '—'} onPress={score(i) != null ? openScoreInfo : undefined} />
                      {producers ? null : <Stat label="Drinking Window" value={r.drinkingWindowFrom && r.drinkingWindowTo ? `${r.drinkingWindowFrom}–${r.drinkingWindowTo}` : '—'} sub={stageText(r.drinkingWindowFrom, r.drinkingWindowTo, r.drinkingWindowStatus) || undefined}
                        onPress={r.drinkingWindowFrom || r.drinkingWindowStatus ? () => setWindowFor(i) : undefined} />}
                      <Stat label="Market Price" value={price(i) != null ? formatCurrency(price(i)!, data.currency, { decimals: 0 }) : '—'} sub={data.market[i]?.price == null && price(i) != null ? 'Vinster estimate' : undefined}
                        onPress={() => openValueInfo(i)} />
                    </View>
                    {r.reviews ? <Para title={producers ? 'Reputation' : 'Reviews'} text={r.reviews} /> : null}
                    {r.producerNote ? <Para title="The Producer" text={r.producerNote} /> : null}
                    {r.productionNote ? <Para title="Production" text={r.productionNote} /> : null}
                    {r.rarityNote ? <Para title="Rarity & Market" text={r.rarityNote} /> : null}
                    {r.vintageReport ? <Para title={`The ${w.vintage} Vintage`} text={r.vintageReport} /> : null}
                    {r.styleImpact ? <Para title="Impact on Style" text={r.styleImpact} /> : null}
                    {r.regionNote ? <Para title="Region" text={r.regionNote} /> : null}
                    {r.grapeNote ? <Para title="Grape" text={r.grapeNote} /> : null}
                    </>)}
                  </>
                )}
                {r?.identified ? (
                  <>
                    {/* Choosing between them → where to buy (owner, 2026-12-17). */}
                    <FindInMarketRow producer={w.producer} wineName={w.wineName} vintage={producers ? null : w.vintage} region={w.region} style={{ marginTop: spacing.md }} />
                    <TouchableOpacity onPress={() => openFullIntel(w)} activeOpacity={0.7} style={{ marginTop: spacing.md }}>
                      <Text style={styles.fullIntel}>Generate Full Wine Intel ›</Text>
                    </TouchableOpacity>
                  </>
                ) : null}
                {mine ? (
                  <TouchableOpacity onPress={() => router.push(`/wines/chosen?openReview=${mine.id}` as any)} activeOpacity={0.7}>
                    <Text style={styles.mine}>
                      Your review{mine.user_score != null ? ` · ${mine.user_score} pts` : ''} · <Text style={styles.link}>View</Text>
                    </Text>
                  </TouchableOpacity>
                ) : null}
              </View>
            );
          })}

          {data.verdict ? (
            <View style={styles.box}>
              <Text style={styles.boxTitle}>Vinster's Verdict</Text>
              <Text style={styles.text}>{data.verdict}</Text>
            </View>
          ) : null}
        </View>
      </ScrollView>
      {windowFor != null ? (
        <DrinkingWindowSheet
          visible
          onClose={() => setWindowFor(null)}
          wineName={wineHeaderLine(wines[windowFor].producer, wines[windowFor].wineName, wines[windowFor].vintage)}
          from={data.wines[windowFor]?.drinkingWindowFrom ?? null}
          to={data.wines[windowFor]?.drinkingWindowTo ?? null}
          fallbackStatus={data.wines[windowFor]?.drinkingWindowStatus ?? undefined}
        />
      ) : null}
    </View>
  );
}

function Pick({ title, name, reason }: { title: string; name: string; reason: string }) {
  return (
    <View style={{ marginBottom: spacing.sm }}>
      <Text style={styles.boxTitle}>{title}</Text>
      <Text style={styles.pickName}>{name}</Text>
      {reason ? <Text style={styles.text}>{reason}</Text> : null}
    </View>
  );
}

function Stat({ label, value, sub, onPress }: { label: string; value: string; sub?: string; onPress?: () => void }) {
  return (
    <TouchableOpacity style={styles.stat} onPress={onPress} disabled={!onPress} activeOpacity={0.7}>
      <Text style={styles.statLabel}>{label}</Text>
      <Text style={styles.statValue}>{value}</Text>
      {sub ? <Text style={styles.statSub}>{sub}</Text> : null}
    </TouchableOpacity>
  );
}

// The wine intel card's own explanations (app/label/results.tsx).
function openScoreInfo() {
  showAlert({ title: 'How Vinster scored this', body: "Vinster's score distils critic consensus and Wine-Searcher's aggregate rating for this wine into a single 100-point mark." });
}

// Full Wine Intel for one wine in the comparison — the same hand-off other
// screens use: known wine, built on the results screen; Back returns here.
function openFullIntel(w: CompareWineInput) {
  const ls = useLabelStore.getState();
  ls.reset();
  ls.setWineDetailsConfirmed(withBordeauxInfo({
    producer: w.producer, region: w.region ?? '', wineName: w.wineName, vintage: w.vintage || 'NV',
    style: null, grape: w.grape, bottleSizeMl: null, quantity: 1,
  }));
  ls.setIntelligence(null);
  ls.setImageUri(null);
  void (async () => {
    try {
      const img = await fetchAutoLabelUri(w.producer, w.wineName);
      if (img) useLabelStore.getState().setImageUri(img);
    } catch { /* title only */ }
  })();
  router.push('/label/results?context=intel&confirmed=1&gen=1&noRecent=1' as any);
}

// A wine's number in the comparison: the key, the table and its card.
function Num({ n }: { n: number }) {
  return (
    <View style={styles.num}>
      <Text style={styles.numText}>{n}</Text>
    </View>
  );
}

function Para({ title, text }: { title: string; text: string }) {
  return (
    <View style={{ marginTop: spacing.md }}>
      <Text style={styles.paraTitle}>{title}</Text>
      <Text style={styles.text}>{text}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  topBar: { paddingHorizontal: spacing.xl, paddingBottom: spacing.sm },
  backArrow: { fontSize: 22, fontFamily: fonts.bodyRegular, color: colors.gold },
  header: { paddingHorizontal: spacing.xl, paddingBottom: spacing.md, alignItems: 'center' },
  title: { fontFamily: fonts.headingSemibold, fontSize: 38, color: '#FFFFFF', textAlign: 'center' },
  subtitle: { fontFamily: fonts.headingSemibold, fontSize: 18, color: colors.gold, textAlign: 'center', marginTop: spacing.xs },
  grapeLine: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted, textAlign: 'center', marginTop: 2 },
  body: { paddingHorizontal: spacing.xl },
  section: { fontFamily: fonts.headingSemibold, fontSize: 20, color: colors.text, marginTop: spacing.lg, marginBottom: spacing.sm, textAlign: 'center' },
  firstSection: { marginTop: 0, marginBottom: spacing.lg },
  table: { borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.15)' },
  tr: { flexDirection: 'row', alignItems: 'center', minHeight: 46, paddingVertical: 6, borderBottomWidth: 1, borderBottomColor: 'rgba(255,255,255,0.08)', gap: 4 },
  trHead: { minHeight: 30, borderBottomColor: 'rgba(255,255,255,0.15)' },
  td: { flex: 1, fontFamily: fonts.bodyRegular, fontSize: 13.5, color: colors.text },
  tdWine: { flex: 1.4, fontFamily: fonts.bodySemibold },
  // Just the wine's number, so the other columns get the room.
  tdNum: { flex: 0.55, alignItems: 'flex-start' },
  key: { marginBottom: spacing.md, gap: spacing.sm },
  keyRow: { flexDirection: 'row', alignItems: 'flex-start', gap: spacing.sm },
  keyName: { fontFamily: fonts.bodySemibold, fontSize: 15, lineHeight: 20, color: colors.text },
  keyMeta: { fontFamily: fonts.bodySemibold, fontSize: 12, color: colors.gold, marginTop: 1 },
  num: { width: 24, height: 24, borderRadius: 12, backgroundColor: colors.gold, alignItems: 'center', justifyContent: 'center' },
  numText: { fontFamily: fonts.bodyBold, fontSize: 13, color: colors.background },
  cardTitleRow: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  // Widest column, slightly smaller text, so "2023–2042" and "Approaching" each
  // fit on one line.
  tdWindow: { flex: 2, fontSize: 12.5 },
  th: { fontFamily: fonts.bodySemibold, fontSize: 10.5, letterSpacing: 1, textTransform: 'uppercase', color: 'rgba(255,255,255,0.8)' },
  gold: { color: colors.gold, fontFamily: fonts.bodySemibold },
  // Tappable price — underlined to show it opens the Wine-Searcher range.
  priceLink: { textDecorationLine: 'underline' },
  note: { fontFamily: fonts.bodyItalic, fontSize: 12.5, lineHeight: 18, color: colors.textMuted, marginTop: spacing.sm },
  box: { marginTop: spacing.lg, padding: spacing.md, borderRadius: 12, backgroundColor: 'rgba(224,184,74,0.08)', borderWidth: 1, borderColor: 'rgba(224,184,74,0.35)' },
  boxTitle: { fontFamily: fonts.bodySemibold, fontSize: 12.5, letterSpacing: 1.2, textTransform: 'uppercase', color: colors.gold, marginBottom: 4 },
  pickName: { fontFamily: fonts.headingSemibold, fontSize: 17, color: colors.text, marginBottom: 2 },
  text: { fontFamily: fonts.bodyRegular, fontSize: 15, lineHeight: 22, color: colors.text },
  card: { marginTop: spacing.lg, padding: spacing.md, borderRadius: 12, borderWidth: 1, borderColor: colors.borderWhite, backgroundColor: colors.surface },
  cardTitle: { fontFamily: fonts.headingSemibold, fontSize: 19, color: colors.text },
  cardMeta: { fontFamily: fonts.bodySemibold, fontSize: 12.5, color: colors.gold, marginTop: 2 },
  stats: { flexDirection: 'row', gap: spacing.sm, marginTop: spacing.md },
  stat: { flex: 1, alignItems: 'center', paddingVertical: spacing.sm, borderRadius: 10, borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)' },
  statLabel: { fontFamily: fonts.bodySemibold, fontSize: 10, letterSpacing: 0.8, textTransform: 'uppercase', color: 'rgba(255,255,255,0.75)', textAlign: 'center' },
  statValue: { fontFamily: fonts.headingSemibold, fontSize: 18, color: colors.text, marginTop: 2 },
  statSub: { fontFamily: fonts.bodySemibold, fontSize: 11, color: colors.gold, marginTop: 1 },
  paraTitle: { fontFamily: fonts.bodySemibold, fontSize: 12, letterSpacing: 1, textTransform: 'uppercase', color: colors.gold, marginBottom: 3 },
  fullIntel: { fontFamily: fonts.headingItalic, fontSize: 16, color: colors.gold },
  mine: { fontFamily: fonts.bodyItalic, fontSize: 13.5, color: colors.text, marginTop: spacing.md },
  link: { fontFamily: fonts.bodySemibold, color: colors.gold, textDecorationLine: 'underline' },
});
