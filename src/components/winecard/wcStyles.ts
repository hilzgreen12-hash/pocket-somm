import { StyleSheet } from 'react-native';
import { colors, spacing } from '../../constants/theme';
import { fonts } from '../../constants/fonts';
import { ARCHIVED, useArchivedCard } from './cardTheme';

// The wine card's visual language (tabs, facts bar, cards, history, verdict,
// cellar picks) — shared so the Wine Intel screen reads the same.
const base = StyleSheet.create({
  // The tab buttons sit straight on the page's terracotta (no dark band), so
  // the card carries less brown; the history and review boxes keep theirs.
  // One segmented bar (wine card redesign, 2026-12-29), like Cellar
  // Statistics and the Drinking Diary: the chosen tab gold-edged.
  TabBar: { flexDirection: 'row', gap: 4, marginHorizontal: spacing.lg, marginTop: spacing.sm, padding: 4, borderRadius: 12, backgroundColor: '#4A2522' },
  Tab: { flex: 1, height: 36, alignItems: 'center', justifyContent: 'center', borderRadius: 9, borderWidth: 1, borderColor: 'transparent' },
  TabOn: { backgroundColor: '#572F2B', borderColor: colors.gold },
  TabText: { fontFamily: fonts.headingBold, fontSize: 15, color: 'rgba(255,255,255,0.7)' },
  TabTextOn: { color: colors.gold },
  Facts: { flexDirection: 'row', marginTop: spacing.md, marginHorizontal: spacing.lg, backgroundColor: '#6A3B37', borderRadius: 12, borderWidth: 1, borderColor: 'rgba(224,184,74,0.55)' },
  Fact: { flex: 1, alignItems: 'center', paddingVertical: 10, paddingHorizontal: 4, gap: 2, borderRightWidth: 1, borderRightColor: 'rgba(255,255,255,0.1)' },
  FactLast: { borderRightWidth: 0 },
  FactLabel: { fontFamily: fonts.bodyRegular, fontSize: 10, letterSpacing: 1, textTransform: 'uppercase', color: 'rgba(255,255,255,0.8)' },
  FactValue: { fontFamily: fonts.bodySemibold, fontSize: 16, color: colors.text },
  FactSub: { fontFamily: fonts.bodyRegular, fontSize: 10.5, color: 'rgba(255,255,255,0.8)' },
  FactAction: { fontFamily: fonts.headingSemibold, fontSize: 13, color: colors.gold },
  Body: { paddingHorizontal: spacing.xl, paddingTop: spacing.lg, gap: spacing.md },
  History: { backgroundColor: '#3E2120', borderRadius: 14, borderWidth: 1, borderColor: 'rgba(224,184,74,0.35)', paddingHorizontal: spacing.md, paddingTop: spacing.sm },
  HistoryTitle: { fontSize: 13, fontFamily: fonts.bodySemibold, color: colors.gold, textTransform: 'uppercase', letterSpacing: 0.5, marginBottom: 2 },
  HistoryRow: { flexDirection: 'row', alignItems: 'center', gap: 10, minHeight: 44, paddingVertical: 8, borderBottomWidth: 1, borderBottomColor: 'rgba(255,255,255,0.08)' },
  HistoryText: { flex: 1, fontFamily: fonts.bodyRegular, fontSize: 14, lineHeight: 20, color: colors.text },
  Cellared: { fontFamily: fonts.headingItalic, fontSize: 18, color: colors.text, textAlign: 'center' },
  CellarNoteRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', marginTop: -6 },
  CellarNoteLabel: { fontFamily: fonts.bodySemibold, fontSize: 15, color: colors.gold },
  CellarNoteInput: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.text, padding: 0, margin: 0, minWidth: 170, textAlign: 'center' },
  Card: { backgroundColor: colors.surface, borderRadius: 14, padding: spacing.md, gap: 6 },
  CardHead: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'baseline' },
  Inside: { backgroundColor: '#3E2120', borderWidth: 1, borderColor: 'rgba(224,184,74,0.35)' },
  H2: { fontFamily: fonts.headingBold, fontSize: 18, color: colors.text },
  Label: { fontFamily: fonts.bodyRegular, fontSize: 10.5, letterSpacing: 1, textTransform: 'uppercase', color: 'rgba(255,255,255,0.8)' },
  Value: { fontFamily: fonts.bodySemibold, fontSize: 19, color: colors.text },
  GoldValue: { fontFamily: fonts.bodySemibold, fontSize: 16, color: colors.gold },
  GoldTitle: { fontFamily: fonts.headingBold, fontSize: 19, color: colors.gold },
  Small: { fontFamily: fonts.bodyRegular, fontSize: 12.5, color: 'rgba(255,255,255,0.85)' },
  SmallItalic: { fontFamily: fonts.bodyItalic, fontSize: 12, color: 'rgba(255,255,255,0.85)' },
  BodyText: { fontFamily: fonts.bodyRegular, fontSize: 14.5, lineHeight: 22, color: colors.text },
  Link: { fontFamily: fonts.bodyRegular, fontSize: 13.5, color: colors.gold },
  LinkSmall: { fontFamily: fonts.bodyRegular, fontSize: 13, color: colors.gold, marginTop: 2 },
  ScoreRow: { flexDirection: 'row', alignItems: 'baseline', gap: 10, flexWrap: 'wrap' },
  BigScore: { fontFamily: fonts.headingBold, fontSize: 28, color: colors.gold },
  BigScoreOf: { fontSize: 15 },
  List: { borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.1)', marginTop: 4 },
  Row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 10, minHeight: 44, paddingVertical: 6, borderBottomWidth: 1, borderBottomColor: 'rgba(255,255,255,0.08)' },
  RowLast: { borderBottomWidth: 0 },
  RowText: { fontFamily: fonts.bodyRegular, fontSize: 14.5, color: colors.text, flexShrink: 1 },
  RowRight: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  RowScore: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.gold },
  Chevron: { fontSize: 20, color: colors.gold },
  Note: { gap: 4 },
  NoteText: { fontFamily: fonts.bodyItalic, fontSize: 13.5, lineHeight: 19, color: colors.text },
  TwoUp: { flexDirection: 'row', gap: spacing.sm },
  Half: { flex: 1 },
  VsBar: { flexDirection: 'row', alignItems: 'baseline', justifyContent: 'space-between', paddingVertical: 10, paddingHorizontal: spacing.md, borderRadius: 12, borderWidth: 1, borderColor: 'rgba(224,184,74,0.55)' },
  VsValue: { fontFamily: fonts.bodySemibold, fontSize: 18, color: colors.gold },
  VsDiff: { fontFamily: fonts.bodyRegular, fontSize: 13 },
  TRow: { flexDirection: 'row', paddingVertical: 5 },
  THead: { borderBottomWidth: 1, borderBottomColor: 'rgba(255,255,255,0.1)' },
  TCell: { flex: 1, fontFamily: fonts.bodyRegular, fontSize: 13.5, color: colors.text },
  TYear: { flex: 1.5 },
  // Spans the score, price and per-point columns for a vintage with no data.
  TNoData: { flex: 3 },
  TMine: { color: colors.gold, fontFamily: fonts.bodySemibold },
  BestStar: { color: colors.gold },
  Verdict: { marginTop: 6, padding: spacing.sm, borderRadius: 12, backgroundColor: 'rgba(224,184,74,0.08)', borderWidth: 1, borderColor: 'rgba(224,184,74,0.35)', gap: 8 },
  Chips: { flexDirection: 'row', flexWrap: 'wrap', gap: 6 },
  Chip: { paddingVertical: 4, paddingHorizontal: 10, borderRadius: 14, borderWidth: 1, borderColor: 'rgba(255,255,255,0.5)', fontFamily: fonts.bodyRegular, fontSize: 12.5, color: colors.text, overflow: 'hidden' },
  ChipGold: { borderColor: colors.gold, color: colors.gold },
  ChipGreen: { borderColor: colors.gold, color: colors.gold },
  Pairings: { flexDirection: 'row', alignItems: 'center', gap: 12, padding: spacing.md, borderRadius: 14, borderWidth: 1, borderColor: colors.gold },
  PairingsSub: { fontFamily: fonts.bodyItalic, fontSize: 13, lineHeight: 19, color: 'rgba(255,255,255,0.9)' },
  Pick: { flexDirection: 'row', alignItems: 'center', gap: 10, marginTop: 4, padding: spacing.sm, borderRadius: 10, backgroundColor: 'rgba(224,184,74,0.08)', borderWidth: 1, borderColor: 'rgba(224,184,74,0.35)' },
  PickName: { fontFamily: fonts.headingBold, fontSize: 16, color: colors.text },
  PickNone: { fontFamily: fonts.bodyItalic, fontSize: 12.5, color: 'rgba(255,255,255,0.8)', marginTop: 2 },
  RarityRow: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  RarityMeter: { flex: 1, flexDirection: 'row', gap: 4 },
  RarityStep: { flex: 1, height: 8, borderRadius: 4, backgroundColor: 'rgba(255,255,255,0.2)' },
  RarityStepOn: { backgroundColor: colors.gold },
  RegenWrap: { alignSelf: 'center', paddingVertical: 10, paddingHorizontal: 12 },
  Regen: { fontFamily: fonts.bodyRegular, fontSize: 15, color: colors.text, textDecorationLine: 'underline', textAlign: 'center' },
  insideTitle: { fontSize: 13, fontFamily: fonts.bodySemibold, color: colors.gold, textTransform: 'uppercase', letterSpacing: 0.5 },
  insideBody: { fontSize: 16, fontFamily: fonts.bodyRegular, color: colors.text, lineHeight: 23 },
  footnote: { fontFamily: fonts.bodyItalic, fontSize: 12, color: 'rgba(255,255,255,0.8)', marginTop: 4 },
  loadingRow: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm, paddingVertical: spacing.sm },
  outlineBtn: { minHeight: 46, borderRadius: 12, borderWidth: 1, borderColor: colors.gold, alignItems: 'center', justifyContent: 'center' },
  outlineBtnText: { fontFamily: fonts.headingSemibold, fontSize: 17, color: colors.gold },
  addReview: { flexDirection: 'row', alignItems: 'center', gap: 12, padding: spacing.md, borderRadius: 14, backgroundColor: colors.surface, borderWidth: 1, borderStyle: 'dashed', borderColor: 'rgba(224,184,74,0.7)' },
});

export const wc = base;

// Archived wine cards (option D): cream page, terracotta panels that keep the
// white text and gold figures, espresso tabs and buttons, dark text for the
// few things that sit straight on the cream.
export const wcArchived = StyleSheet.create({
  ...base,
  TabBar: { ...base.TabBar, backgroundColor: 'rgba(62,33,32,0.12)' },
  TabOn: { backgroundColor: ARCHIVED.espresso, borderColor: ARCHIVED.espresso },
  TabText: { ...base.TabText, color: ARCHIVED.espresso },
  TabTextOn: { color: ARCHIVED.gold },
  Facts: { ...base.Facts, backgroundColor: ARCHIVED.panel, borderColor: ARCHIVED.panel },
  History: { ...base.History, backgroundColor: ARCHIVED.panel, borderColor: ARCHIVED.panel },
  Cellared: { ...base.Cellared, color: ARCHIVED.espresso },
  CellarNoteLabel: { ...base.CellarNoteLabel, color: ARCHIVED.accent },
  CellarNoteInput: { ...base.CellarNoteInput, color: ARCHIVED.ink },
  Card: { ...base.Card, backgroundColor: ARCHIVED.panel },
  Inside: { ...base.Inside, backgroundColor: ARCHIVED.panel, borderColor: ARCHIVED.gold },
  // Sit on the cream otherwise — given a panel so their white text reads.
  Note: { ...base.Note, backgroundColor: ARCHIVED.panel, borderRadius: 14, padding: spacing.md },
  VsBar: { ...base.VsBar, backgroundColor: ARCHIVED.panel, borderColor: ARCHIVED.panel },
  Verdict: { ...base.Verdict, backgroundColor: ARCHIVED.panel, borderColor: ARCHIVED.gold },
  Pairings: { ...base.Pairings, backgroundColor: ARCHIVED.panel, borderColor: ARCHIVED.panel },
  Pick: { ...base.Pick, backgroundColor: ARCHIVED.panel },
  Regen: { ...base.Regen, color: ARCHIVED.espresso },
  footnote: { ...base.footnote, color: ARCHIVED.inkMuted },
  outlineBtn: { ...base.outlineBtn, borderColor: ARCHIVED.espresso },
  outlineBtnText: { ...base.outlineBtnText, color: ARCHIVED.espresso },
  addReview: { ...base.addReview, backgroundColor: ARCHIVED.panel },
});

// The card's styles: archived colours inside an archived card, else the usual.
export function useWc() {
  return useArchivedCard() ? wcArchived : wc;
}

