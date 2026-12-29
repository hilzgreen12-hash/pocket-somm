import { useMemo, useState } from 'react';
import { View, Text, TouchableOpacity, ScrollView, StyleSheet, ActivityIndicator, Switch } from 'react-native';
import { router } from 'expo-router';
import { useQuery } from '@tanstack/react-query';
import { useAuth } from '../../src/hooks/useAuth';
import { usePreferences } from '../../src/hooks/usePreferences';
import { LabelThumb } from '../../src/components/LabelThumb';
import { OptionSheet, type SheetOption } from '../../src/components/OptionCards';
import { showAlert } from '../../src/components/AppAlert';
import { fetchDiaryEntries, diaryStats, periodRange, readGoals, saveGoals, type DiaryEntry, type DiaryPeriod, type DrinkingGoals } from '../../src/api/drinkingDiary';
import { formatCurrency } from '../../src/constants/currency';
import { wineNameParts } from '../../src/utils/wineHeader';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';

// Your Drinking Diary (owner-approved mock-up, 2026-12-29): insight into the
// user's drinking, drawn from bottles already logged elsewhere in Vinster
// (cellar archive, restaurant reviews, lineups). Nothing is entered here.

const PERIODS: { id: DiaryPeriod; label: string }[] = [
  { id: 'week', label: 'Week' },
  { id: 'month', label: 'Month' },
  { id: 'year', label: 'Year' },
];
const SHOWN = 8;

function bottleWord(e: DiaryEntry): string {
  const n = e.bottles;
  const ml = e.bottleSizeMl ?? 750;
  const word = ml >= 1500 && ml < 3000 ? 'magnum' : ml >= 3000 ? 'large format' : ml <= 500 ? 'half bottle' : 'bottle';
  return `${n} ${word}${n === 1 ? '' : 's'}`;
}

function shortDay(iso: string): string {
  return new Date(iso).toLocaleDateString('en-GB', { day: 'numeric', month: 'short' });
}

export default function DrinkingDiaryScreen() {
  const { session } = useAuth();
  const userId = session?.user.id;
  const { preferences } = usePreferences();
  const currency = preferences?.defaultCurrency ?? 'GBP';
  const [period, setPeriod] = useState<DiaryPeriod>('month');
  const [showAll, setShowAll] = useState(false);
  const [picker, setPicker] = useState<null | 'weekly' | 'af'>(null);
  const [goals, setGoals] = useState<DrinkingGoals>(() => readGoals(session?.user.user_metadata));
  const range = useMemo(() => periodRange(period), [period]);

  const { data: entries = [], isLoading, error } = useQuery({
    queryKey: ['drinking-diary-v2', userId, period, range.from.toISOString()],
    enabled: !!userId,
    queryFn: () => fetchDiaryEntries(userId!, range.from, range.to),
  });
  const stats = useMemo(() => diaryStats(entries), [entries]);
  const money = (n: number) => formatCurrency(n, currency, { decimals: 0 });

  async function updateGoals(next: DrinkingGoals) {
    const prev = goals;
    setGoals(next);
    try { await saveGoals(next); } catch (e) {
      setGoals(prev);
      showAlert({ title: "Couldn't save that", body: e instanceof Error ? e.message : 'Please try again.' });
    }
  }

  const options = (kind: 'weekly' | 'af'): SheetOption[][] => {
    const max = 7;
    const current = kind === 'weekly' ? goals.weeklyBottles : goals.afDays;
    const off: SheetOption = { icon: current == null ? 'checkmark-circle-outline' : 'ellipse-outline', title: 'Off', onPress: () => void updateGoals(kind === 'weekly' ? { ...goals, weeklyBottles: null } : { ...goals, afDays: null }) };
    const nums: SheetOption[] = Array.from({ length: max }, (_, i) => i + 1).map((n) => ({
      icon: current === n ? 'checkmark-circle-outline' : 'ellipse-outline',
      title: kind === 'weekly' ? `${n} ${n === 1 ? 'bottle' : 'bottles'} a week` : `${n} ${n === 1 ? 'day' : 'days'} a week`,
      onPress: () => void updateGoals(kind === 'weekly' ? { ...goals, weeklyBottles: n } : { ...goals, afDays: n }),
    }));
    return [[off], nums];
  };

  const visible = showAll ? entries : entries.slice(0, SHOWN);

  return (
    <View style={styles.wrapper}>
      <ScrollView contentContainerStyle={styles.container}>
        <View style={styles.headerBar}>
          <TouchableOpacity onPress={() => router.back()} hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }}>
            <Text accessibilityLabel="Back" style={styles.back}>←</Text>
          </TouchableOpacity>
          <Text style={styles.headerTitle}>Your Drinking Diary</Text>
          <View style={{ width: 44 }} />
        </View>
        <Text style={styles.intro}>Your drinking habits insights</Text>

        <View style={styles.segment} accessibilityRole="tablist">
          {PERIODS.map((p) => {
            const on = p.id === period;
            return (
              <TouchableOpacity key={p.id} style={[styles.segTab, on && styles.segTabOn]} onPress={() => { setPeriod(p.id); setShowAll(false); }} accessibilityRole="tab" accessibilityState={{ selected: on }} activeOpacity={0.7}>
                <Text style={[styles.segText, on && styles.segTextOn]}>{p.label}</Text>
              </TouchableOpacity>
            );
          })}
        </View>
        <Text style={styles.periodLabel}>{range.label}</Text>

        {isLoading ? (
          <ActivityIndicator color={colors.gold} style={{ marginTop: spacing.xl }} />
        ) : error ? (
          <Text style={styles.empty}>Couldn't load your diary just now. Please try again.</Text>
        ) : (
          <>
            <View style={styles.circles}>
              <Circle value={String(stats.bottles)} label={'Bottles\nOpened'} />
              <Circle value={stats.avgCritic != null ? String(stats.avgCritic) : '—'} label={'Average\nCritic Score'} />
              <Circle value={stats.avgCost != null ? money(stats.avgCost) : '—'} label={'Average\nBottle Cost'} small />
            </View>

            {entries.length === 0 ? (
              <Text style={styles.empty}>No bottles logged for this {period} yet. Your diary fills itself as you archive bottles from your cellar, review a wine at a restaurant or save a lineup.</Text>
            ) : (
              <>
                {stats.best ? (
                  <>
                    <View style={styles.sectionHead}>
                      <Text style={styles.sectionTitle}>Best Bottle</Text>
                      <Text style={styles.sectionNote}>· by your own score</Text>
                    </View>
                    <View style={[styles.card, styles.bestCard]}>
                      <LabelThumb path={stats.best.labelPath} fallbackText={stats.best.wineName ?? stats.best.producer ?? ''} style={styles.bestThumb} size="thumb" />
                      <View style={{ flex: 1 }}>
                        <EntryText e={stats.best} money={money} />
                      </View>
                    </View>
                  </>
                ) : null}

                <Text style={[styles.sectionTitle, styles.sectionGap]}>What You Drank</Text>
                <View style={styles.card}>
                  {stats.styles.map((s) => (
                    <View key={s.label} style={styles.barRow}>
                      <View style={styles.barHead}><Text style={styles.barLabel}>{s.label}</Text><Text style={styles.barLabel}>{s.bottles} {s.bottles === 1 ? 'bottle' : 'bottles'}</Text></View>
                      <View style={styles.barTrack}><View style={[styles.barFill, { width: `${Math.round((s.bottles / Math.max(1, stats.bottles)) * 100)}%` }]} /></View>
                    </View>
                  ))}
                  {stats.regions.length ? (
                    <>
                      <View style={styles.rule} />
                      <Text style={styles.regions}>{regionLine(stats.regions)}</Text>
                    </>
                  ) : null}
                </View>

                <View style={[styles.sectionHead, styles.sectionGap]}>
                  <Text style={styles.sectionTitle}>{period === 'week' ? 'This Week' : period === 'month' ? range.label.split(' ')[0] : range.label}</Text>
                </View>
                <Text style={styles.sourceNote}>From your cellar, reviews and lineups</Text>
                {visible.map((e) => (
                  <View key={e.key} style={[styles.card, styles.entry]}>
                    <EntryText e={e} money={money} />
                  </View>
                ))}
                {!showAll && entries.length > SHOWN ? (
                  <TouchableOpacity onPress={() => setShowAll(true)} activeOpacity={0.7} style={styles.showAll}>
                    <Text style={styles.showAllText}>Show all {stats.bottles} bottles ›</Text>
                  </TouchableOpacity>
                ) : null}
              </>
            )}

            <Text style={[styles.sectionTitle, styles.sectionGap]}>Your Diary Settings</Text>
            <View style={[styles.card, { paddingVertical: 4 }]}>
              <TouchableOpacity style={[styles.setRow, styles.setRowLine]} onPress={() => setPicker('weekly')} activeOpacity={0.7}>
                <View style={{ flex: 1 }}><Text style={styles.setTitle}>Weekly goal</Text><Text style={styles.setSub}>Bottles a week</Text></View>
                <Text style={[styles.setValue, goals.weeklyBottles != null && { color: colors.gold }]}>{goals.weeklyBottles != null ? `${goals.weeklyBottles}` : 'Off'} ›</Text>
              </TouchableOpacity>
              <TouchableOpacity style={[styles.setRow, styles.setRowLine]} onPress={() => setPicker('af')} activeOpacity={0.7}>
                <View style={{ flex: 1 }}><Text style={styles.setTitle}>Alcohol-free days</Text><Text style={styles.setSub}>Days a week you'd like off</Text></View>
                <Text style={[styles.setValue, goals.afDays != null && { color: colors.gold }]}>{goals.afDays != null ? `${goals.afDays}` : 'Off'} ›</Text>
              </TouchableOpacity>
              <View style={styles.setRow}>
                <View style={{ flex: 1 }}><Text style={styles.setTitle}>Goal reminders</Text><Text style={styles.setSub}>A gentle reminder when you open Vinster</Text></View>
                <Switch
                  value={goals.reminders}
                  onValueChange={(v) => void updateGoals({ ...goals, reminders: v })}
                  disabled={goals.weeklyBottles == null && goals.afDays == null}
                  trackColor={{ true: colors.gold, false: 'rgba(255,255,255,0.25)' }}
                  thumbColor={colors.text}
                />
              </View>
            </View>
            <Text style={styles.footnote}>Only you see your diary. It fills itself from the bottles you log across Vinster.</Text>
          </>
        )}
      </ScrollView>

      <OptionSheet
        visible={picker != null}
        title={picker === 'weekly' ? 'Weekly Goal' : 'Alcohol-Free Days'}
        groups={picker ? options(picker) : []}
        onClose={() => setPicker(null)}
      />
    </View>
  );
}

function regionLine(regions: { label: string; bottles: number }[]): string {
  const top = regions.slice(0, 5).map((r) => `${r.label} ${r.bottles}`);
  const rest = regions.slice(5);
  if (rest.length) top.push(`${rest.length} more ${rest.length === 1 ? 'region' : 'regions'}`);
  return top.join(' · ');
}

function Circle({ value, label, small }: { value: string; label: string; small?: boolean }) {
  return (
    <View style={styles.circleItem}>
      <View style={styles.circle}><Text style={[styles.circleValue, small && { fontSize: 26 }]} numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.6}>{value}</Text></View>
      <Text style={styles.circleLabel}>{label}</Text>
    </View>
  );
}

// Date and place in gold, the wine in larger white type, then bottles, cost
// and score (Your Score, else Vinster Score).
function EntryText({ e, money }: { e: DiaryEntry; money: (n: number) => string }) {
  const name = [...wineNameParts(e.producer, e.wineName), e.vintage].filter(Boolean).join(' ') || 'A wine';
  const score = e.yourScore != null ? `Your Score ${e.yourScore}` : e.vinsterScore != null ? `Vinster Score ${e.vinsterScore}` : null;
  const cost = e.cost != null ? `${e.costIsEstimate ? 'est. ' : ''}${money(e.cost)}` : null;
  return (
    <>
      <Text style={styles.entryWhen} numberOfLines={1}>{`${shortDay(e.date)} · ${e.place}`}</Text>
      <Text style={styles.entryName}>{name}</Text>
      <Text style={styles.entryMeta}>{[bottleWord(e), cost, score].filter(Boolean).join(' · ')}</Text>
    </>
  );
}

const styles = StyleSheet.create({
  wrapper: { flex: 1, backgroundColor: colors.background },
  container: { paddingHorizontal: spacing.md, paddingBottom: 60 },
  headerBar: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingTop: 80, marginBottom: spacing.xs },
  back: { fontSize: 22, fontFamily: fonts.bodyRegular, color: colors.gold },
  headerTitle: { flex: 1, textAlign: 'center', fontSize: 20, fontFamily: fonts.headingSemibold, color: colors.text, letterSpacing: 1 },
  intro: { fontFamily: fonts.headingItalic, fontSize: 17, color: colors.text, textAlign: 'center', marginBottom: spacing.md },
  segment: { flexDirection: 'row', gap: 4, padding: 4, borderRadius: 12, backgroundColor: '#4A2522' },
  segTab: { flex: 1, height: 36, alignItems: 'center', justifyContent: 'center', borderRadius: 9, borderWidth: 1, borderColor: 'transparent' },
  segTabOn: { backgroundColor: '#572F2B', borderColor: colors.gold },
  segText: { fontFamily: fonts.headingBold, fontSize: 15, color: 'rgba(255,255,255,0.7)' },
  segTextOn: { color: colors.gold },
  periodLabel: { fontFamily: fonts.bodyRegular, fontSize: 13, color: 'rgba(255,255,255,0.7)', textAlign: 'center', marginTop: spacing.sm },
  circles: { flexDirection: 'row', justifyContent: 'space-evenly', marginTop: spacing.md },
  circleItem: { alignItems: 'center', gap: 8, width: 104 },
  circle: { width: 88, height: 88, borderRadius: 44, borderWidth: 2, borderColor: colors.gold, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 6 },
  circleValue: { fontFamily: fonts.headingBold, fontSize: 32, color: colors.text },
  circleLabel: { fontFamily: fonts.bodyRegular, fontSize: 13, color: colors.text, textAlign: 'center', lineHeight: 17 },
  empty: { fontFamily: fonts.bodyItalic, fontSize: 15, lineHeight: 22, color: colors.text, opacity: 0.85, textAlign: 'center', marginTop: spacing.lg },
  sectionHead: { flexDirection: 'row', alignItems: 'baseline', gap: 6, marginTop: spacing.lg },
  sectionGap: { marginTop: spacing.lg },
  sectionTitle: { fontFamily: fonts.headingSemibold, fontSize: 23, color: colors.text, marginBottom: spacing.sm },
  sectionNote: { fontFamily: fonts.bodyRegular, fontSize: 13, color: 'rgba(255,255,255,0.65)' },
  sourceNote: { fontFamily: fonts.bodyRegular, fontSize: 13, color: 'rgba(255,255,255,0.65)', marginTop: -4, marginBottom: spacing.sm },
  card: { backgroundColor: colors.surface, borderRadius: 14, borderWidth: 1, borderColor: colors.border, padding: spacing.md },
  bestCard: { flexDirection: 'row', alignItems: 'center', gap: spacing.md },
  bestThumb: { width: 58, height: 78 },
  entry: { marginBottom: 10, gap: 3, paddingVertical: 12 },
  entryWhen: { fontFamily: fonts.bodySemibold, fontSize: 12, letterSpacing: 1, textTransform: 'uppercase', color: colors.gold },
  entryName: { fontFamily: fonts.headingSemibold, fontSize: 20, lineHeight: 24, color: colors.text },
  entryMeta: { fontFamily: fonts.bodyRegular, fontSize: 13.5, color: 'rgba(255,255,255,0.8)' },
  barRow: { gap: 5, marginBottom: 12 },
  barHead: { flexDirection: 'row', justifyContent: 'space-between' },
  barLabel: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.text },
  barTrack: { height: 4, borderRadius: 2, backgroundColor: 'rgba(255,255,255,0.1)' },
  barFill: { height: 4, borderRadius: 2, backgroundColor: colors.gold },
  rule: { height: 1, backgroundColor: colors.divider, marginBottom: 10 },
  regions: { fontFamily: fonts.bodyRegular, fontSize: 14, lineHeight: 21, color: 'rgba(255,255,255,0.85)' },
  showAll: { alignItems: 'center', paddingVertical: 8 },
  showAllText: { fontFamily: fonts.bodyRegular, fontSize: 15, color: colors.gold },
  setRow: { flexDirection: 'row', alignItems: 'center', gap: 12, paddingVertical: 12 },
  setRowLine: { borderBottomWidth: 1, borderBottomColor: colors.border },
  setTitle: { fontFamily: fonts.bodyRegular, fontSize: 15, color: colors.text },
  setSub: { fontFamily: fonts.bodyRegular, fontSize: 12, color: 'rgba(255,255,255,0.6)', marginTop: 2 },
  setValue: { fontFamily: fonts.bodyRegular, fontSize: 15, color: 'rgba(255,255,255,0.6)' },
  footnote: { fontFamily: fonts.headingItalic, fontSize: 16, lineHeight: 22, color: 'rgba(255,255,255,0.75)', textAlign: 'center', marginTop: spacing.md },
});
