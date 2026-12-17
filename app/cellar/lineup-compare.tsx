import { FindInMarketRow } from '../../src/components/FindInMarketRow';
import { useEffect, useMemo, useState } from 'react';
import { View, Text, TouchableOpacity, ScrollView, StyleSheet } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useQuery } from '@tanstack/react-query';
import { useKeepAwake } from 'expo-keep-awake';
import { getLineupArchive, type LineupWine } from '../../src/api/lineups';
import { getCellarWineById } from '../../src/api/cellar';
import { runLineupComparison, LINEUP_COMPARE_MAX, type LineupComparison, type LineupCompareInput } from '../../src/api/compareWines';
import { usePreferences } from '../../src/hooks/usePreferences';
import { SearchProgress } from '../../src/components/SearchProgress';
import { wineHeaderLine } from '../../src/utils/wineHeader';
import { wineNameKey } from '../../src/utils/wineIdentity';
import { stageFrom, STAGE_LABEL } from '../../src/utils/maturity';
import { formatCurrency } from '../../src/constants/currency';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';

// Saved lineup → Compare Wines (owner, 2026-12-16): a lighter comparison than
// Home's Compare Wines, for up to 8 different bottles — a table of score,
// value and drinking stage, Vinster's three picks, a line per wine and a short
// verdict. Lineup photos are taken after the bottles are drunk, so there's no
// opening order. Figures Vinster already holds are reused (see runLineupComparison).
export default function LineupCompareScreen() {
  useKeepAwake();
  const { id } = useLocalSearchParams<{ id: string }>();
  const { preferences } = usePreferences();
  const currency = (preferences?.defaultCurrency ?? 'GBP').toUpperCase();
  const { data: lineup } = useQuery({ queryKey: ['lineup', id], queryFn: () => getLineupArchive(id!), enabled: !!id });
  const [result, setResult] = useState<LineupComparison | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [extra, setExtra] = useState(0);

  // One row per different wine (repeated bottles count once), lineup order.
  const unique = useMemo(() => {
    const seen = new Set<string>();
    const out: LineupWine[] = [];
    for (const w of lineup?.wines ?? []) {
      const key = `${wineNameKey(w.producer, w.wine_name)}|${String(w.vintage ?? '').trim()}`;
      if (seen.has(key)) continue;
      seen.add(key);
      out.push(w);
    }
    return out;
  }, [lineup]);

  useEffect(() => {
    if (!lineup || result || error) return;
    if (unique.length < 2) { setError('This lineup needs at least two different wines to compare.'); return; }
    setExtra(Math.max(0, unique.length - LINEUP_COMPARE_MAX));
    let cancelled = false;
    (async () => {
      const inputs: LineupCompareInput[] = await Promise.all(unique.slice(0, LINEUP_COMPARE_MAX).map(async (w) => {
        const cw = w.cellar_wine_id ? await getCellarWineById(w.cellar_wine_id).catch(() => null) : null;
        return {
          producer: w.producer,
          wineName: w.wine_name,
          vintage: w.vintage != null ? String(w.vintage) : null,
          region: w.region ?? cw?.region ?? null,
          grape: w.grape ?? cw?.grape_variety ?? null,
          known: cw ? {
            score: cw.critic_score ?? null,
            value: cw.estimated_value ?? null,
            valueCurrency: cw.estimated_value_currency ?? null,
            from: cw.drinking_window_from ?? null,
            to: cw.drinking_window_to ?? null,
          } : null,
        };
      }));
      try {
        const r = await runLineupComparison(inputs, currency);
        if (!cancelled) setResult(r);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : "Vinster couldn't compare these wines just now. Please try again.");
      }
    })();
    return () => { cancelled = true; };
  }, [lineup, unique, currency, result, error]);

  const title = lineup?.name?.trim() || lineup?.venue || 'Your Lineup';
  const header = (
    <View style={s.header}>
      <TouchableOpacity onPress={() => router.back()} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }} style={s.side}>
        <Text style={s.back} accessibilityLabel="Back">←</Text>
      </TouchableOpacity>
      <Text style={s.title}>Compare Wines</Text>
      <View style={s.side} />
    </View>
  );

  if (error) {
    return (
      <View style={s.container}>
        {header}
        <Text style={s.message}>{error}</Text>
        <TouchableOpacity style={s.retry} onPress={() => { setError(null); setResult(null); }}>
          <Text style={s.retryText}>Try again</Text>
        </TouchableOpacity>
      </View>
    );
  }
  if (!result) {
    return (
      <View style={s.container}>
        <SearchProgress
          title="Comparing your lineup…"
          subtitle={title}
          body="Vinster is weighing critic scores, market values and drinking windows across the bottles."
          durationMs={20000}
        />
      </View>
    );
  }

  const fmt = (n: number) => formatCurrency(n, result.currency, { decimals: 0 });
  const nameOf = (i: number) => {
    const w = result.wines[i - 1]?.input;
    return w ? wineHeaderLine(w.producer, w.wineName, w.vintage) || w.wineName : '';
  };
  const picks = [
    { label: 'Best to Drink Now', p: result.drinkNow },
    { label: 'Best to Lay Down', p: result.layDown },
    { label: 'Best Value', p: result.bestValue },
  ].filter((x) => x.p);

  return (
    <View style={s.container}>
      {header}
      <ScrollView contentContainerStyle={s.content}>
        <Text style={s.sub}>{title} · {result.wines.length} wines</Text>
        {extra > 0 ? <Text style={s.small}>Comparing the first {LINEUP_COMPARE_MAX} different wines; {extra} more left out.</Text> : null}

        {/* The table: score, value and drinking stage per wine. */}
        <View style={s.tHead}>
          <Text style={[s.tCell, s.tWine, s.tLabel]}>Wine</Text>
          <Text style={[s.tCell, s.tLabel]}>Score</Text>
          <Text style={[s.tCell, s.tLabel]}>Value</Text>
          <Text style={[s.tCell, s.tStage, s.tLabel]}>Window</Text>
        </View>
        {result.wines.map((w, i) => {
          const stage = stageFrom(w.drinkingWindowFrom, w.drinkingWindowTo);
          return (
            <View key={i} style={s.tRow}>
              <Text style={[s.tCell, s.tWine, s.tName]} numberOfLines={3}>{wineHeaderLine(w.input.producer, w.input.wineName, w.input.vintage) || w.input.wineName}</Text>
              <Text style={s.tCell}>{w.criticScore ?? '—'}</Text>
              <Text style={s.tCell}>{w.estimatedValue != null ? fmt(w.estimatedValue) : '—'}</Text>
              <Text style={[s.tCell, s.tStage, stage !== 'unknown' && s.gold]} numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.8}>{stage === 'unknown' ? '—' : STAGE_LABEL[stage]}</Text>
            </View>
          );
        })}

        {picks.length ? (
          <View style={s.card}>
            {picks.map(({ label, p }) => (
              <View key={label} style={s.pick}>
                <Text style={s.pickLabel}>{label}</Text>
                <Text style={s.pickWine}>{nameOf(p!.wine)}</Text>
                {p!.reason ? <Text style={s.body}>{p!.reason}</Text> : null}
              </View>
            ))}
          </View>
        ) : null}

        {/* Every wine is listed now, each with Find In The Market (owner,
            2026-12-17); Vinster's note shows where there is one. */}
        {result.wines.length ? (
          <View style={s.card}>
            <Text style={s.cardTitle}>Wine by Wine</Text>
            {result.wines.map((w, i) => (
              <View key={i} style={s.noteRow}>
                <Text style={s.pickWine}>{wineHeaderLine(w.input.producer, w.input.wineName, w.input.vintage) || w.input.wineName}</Text>
                {w.note ? <Text style={s.body}>{w.note}</Text> : null}
                <FindInMarketRow producer={w.input.producer} wineName={w.input.wineName} vintage={w.input.vintage} region={w.input.region} style={{ marginTop: 8 }} />
              </View>
            ))}
          </View>
        ) : null}

        {result.verdict ? (
          <View style={s.card}>
            <Text style={s.cardTitle}>Vinster's Verdict</Text>
            <Text style={s.body}>{result.verdict}</Text>
          </View>
        ) : null}
        {result.wines.some((w) => !w.identified) ? (
          <Text style={s.small}>A dash means Vinster doesn't know that wine well enough to say.</Text>
        ) : null}
      </ScrollView>
    </View>
  );
}

const s = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  header: { paddingTop: 70, paddingHorizontal: spacing.xl, paddingBottom: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border, flexDirection: 'row', alignItems: 'center' },
  side: { width: 40 },
  back: { fontSize: 22, fontFamily: fonts.bodyRegular, color: colors.gold },
  title: { flex: 1, textAlign: 'center', fontSize: 20, fontFamily: fonts.headingSemibold, color: colors.text, letterSpacing: 1 },
  content: { padding: spacing.xl, paddingBottom: 60 },
  sub: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.gold, textAlign: 'center', marginBottom: spacing.md },
  small: { fontFamily: fonts.bodyItalic, fontSize: 13, color: 'rgba(255,255,255,0.75)', textAlign: 'center', marginVertical: spacing.sm },
  message: { fontFamily: fonts.bodyRegular, fontSize: 16, color: colors.text, textAlign: 'center', margin: spacing.xl },
  retry: { alignSelf: 'center', borderWidth: 1, borderColor: colors.gold, borderRadius: 14, paddingVertical: spacing.sm, paddingHorizontal: spacing.lg },
  retryText: { fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.gold },
  tHead: { flexDirection: 'row', borderBottomWidth: 1, borderBottomColor: colors.divider, paddingBottom: 6 },
  tRow: { flexDirection: 'row', alignItems: 'center', borderBottomWidth: 1, borderBottomColor: colors.border, paddingVertical: 10 },
  tCell: { flex: 1, fontFamily: fonts.bodySemibold, fontSize: 13, color: colors.text, textAlign: 'center' },
  tWine: { flex: 2.2, textAlign: 'left', paddingRight: 6 },
  // Wide enough for 'Approachable' on one line.
  tStage: { flex: 1.9, fontSize: 12 },
  tLabel: { fontSize: 10, letterSpacing: 0.8, textTransform: 'uppercase', color: colors.gold },
  tName: { fontFamily: fonts.headingSemibold, fontSize: 14 },
  gold: { color: colors.gold },
  card: { marginTop: spacing.lg, borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.16)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)', padding: spacing.md, gap: spacing.md },
  cardTitle: { fontFamily: fonts.headingBold, fontSize: 18, color: colors.gold },
  pick: { gap: 2 },
  pickLabel: { fontFamily: fonts.bodySemibold, fontSize: 11, letterSpacing: 1.2, textTransform: 'uppercase', color: colors.gold },
  pickWine: { fontFamily: fonts.headingBold, fontSize: 17, color: colors.text },
  noteRow: { gap: 2 },
  body: { fontFamily: fonts.bodyRegular, fontSize: 15, color: colors.text, lineHeight: 21 },
});
