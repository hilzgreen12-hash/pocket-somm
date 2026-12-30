import type { ReactNode } from 'react';
import { View, Text, TouchableOpacity, StyleSheet } from 'react-native';
import { IconBadge, type IconName } from '../OptionCards';
import { colors, spacing } from '../../constants/theme';
import { fonts } from '../../constants/fonts';
import { useArchivedCard, ARCHIVED } from './cardTheme';

// Wine card redesign (owner-approved mock-up, 2026-12-29): the headline figures
// as Review-tab circles, and the card's two key actions — Your Wine Review and
// Where to Buy — as Idea B tiles under them. Shared by the cellar wine card,
// the archived card and the Wine Intel card so they read as one family.

// The row of circles. Each circle explains itself (or opens what it sums up)
// when tapped.
export function FactCircles({ children, hint }: { children: ReactNode; hint?: ReactNode }) {
  const archived = useArchivedCard();
  return (
    <View style={s.factsWrap}>
      <View style={s.factsRow}>{children}</View>
      {hint === undefined ? (
        <Text style={[s.hint, archived && { color: ARCHIVED.inkMuted }]}>Tap a circle to see how Vinster worked it out</Text>
      ) : hint}
    </View>
  );
}

// One figure: the value inside a gold ring, its label under it, then an
// optional small line ("mixed sizes").
export function FactCircle({ label, sub, onPress, disabled, children }: {
  label: string;
  sub?: string | null;
  onPress?: () => void;
  disabled?: boolean;
  children: ReactNode;
}) {
  const archived = useArchivedCard();
  return (
    <TouchableOpacity style={s.fact} onPress={onPress} disabled={disabled || !onPress} activeOpacity={0.7} accessibilityRole="button" accessibilityLabel={label}>
      <View style={[s.ring, archived && { borderColor: ARCHIVED.accent }]}>{children}</View>
      <Text style={[s.label, archived && { color: ARCHIVED.ink }]} numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.8}>{label}</Text>
      {sub ? <Text style={[s.sub, archived && { color: ARCHIVED.inkMuted }]} numberOfLines={1}>{sub}</Text> : null}
    </TouchableOpacity>
  );
}

// Text styles for what goes inside a ring (the archived card's cream page
// needs dark figures).
export function useFactText() {
  const archived = useArchivedCard();
  return {
    value: [s.value, archived && { color: ARCHIVED.ink }],
    small: [s.valueSmall, archived && { color: ARCHIVED.ink }],
    unit: [s.unit, archived && { color: ARCHIVED.inkMuted }],
    muted: [s.value, s.muted, archived && { color: ARCHIVED.inkMuted }],
    years: [s.years, archived && { color: ARCHIVED.ink }],
  };
}

// A card action tile: a gold-ringed icon with its title inside.
export function CardTile({ icon, title, detail, onPress, disabled, wide }: { icon: IconName; title: string; detail?: string | null; onPress: () => void; disabled?: boolean; wide?: boolean }) {
  const archived = useArchivedCard();
  return (
    <TouchableOpacity
      style={[s.tile, wide && s.tileWide, archived && s.tileArchived, disabled && { opacity: 0.6 }]}
      onPress={onPress}
      disabled={disabled}
      activeOpacity={0.8}
      accessibilityRole="button"
      accessibilityLabel={title}
    >
      <IconBadge name={icon} size={34} />
      {wide && detail ? (
        <View style={s.tileTitleWide}>
          <Text style={s.tileTitle}>{title}</Text>
          <Text style={s.tileDetail} numberOfLines={1}>{detail}</Text>
        </View>
      ) : <Text style={[s.tileTitle, wide && s.tileTitleWide]}>{title}</Text>}
      {wide ? <Text style={s.chevron}>›</Text> : null}
    </TouchableOpacity>
  );
}

export function CardTileRow({ children, style }: { children: ReactNode; style?: object }) {
  return <View style={[s.tileRow, style]}>{children}</View>;
}

const s = StyleSheet.create({
  factsWrap: { marginTop: spacing.md, marginHorizontal: spacing.md },
  factsRow: { flexDirection: 'row', justifyContent: 'space-evenly', alignItems: 'flex-start' },
  fact: { flex: 1, alignItems: 'center', gap: 6, maxWidth: 110 },
  ring: { width: 80, height: 80, borderRadius: 40, borderWidth: 2, borderColor: colors.gold, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 6 },
  value: { fontFamily: fonts.headingBold, fontSize: 26, color: colors.text, textAlign: 'center' },
  valueSmall: { fontFamily: fonts.headingBold, fontSize: 15, lineHeight: 17, color: colors.gold, textAlign: 'center' },
  // The drinking window's years, split over two lines ("2023–" / "2032") so they fill the ring.
  years: { fontFamily: fonts.headingBold, fontSize: 23, lineHeight: 24, color: colors.text, textAlign: 'center' },
  unit: { fontFamily: fonts.bodyRegular, fontSize: 10.5, color: 'rgba(255,255,255,0.75)', textAlign: 'center' },
  muted: { color: colors.textMuted, fontFamily: fonts.bodyItalic, fontSize: 18 },
  label: { fontFamily: fonts.bodyRegular, fontSize: 12.5, color: colors.text, textAlign: 'center' },
  sub: { fontFamily: fonts.bodyRegular, fontSize: 11.5, color: 'rgba(255,255,255,0.75)', textAlign: 'center', marginTop: -3 },
  hint: { fontFamily: fonts.headingItalic, fontSize: 14, color: 'rgba(255,255,255,0.75)', textAlign: 'center', marginTop: 10 },
  tileRow: { flexDirection: 'row', gap: 10 },
  tile: { flex: 1, minHeight: 92, borderRadius: 16, backgroundColor: 'rgba(0,0,0,0.18)', borderWidth: 1.5, borderColor: 'rgba(224,184,74,0.7)', padding: 12, gap: 8 },
  tileWide: { flexDirection: 'row', alignItems: 'center', minHeight: 0, gap: 12 },
  tileArchived: { backgroundColor: ARCHIVED.panel, borderColor: 'rgba(224,184,74,0.85)' },
  tileTitle: { fontFamily: fonts.headingBold, fontSize: 18, lineHeight: 21, color: colors.text },
  tileTitleWide: { flex: 1 },
  tileDetail: { fontFamily: fonts.bodyRegular, fontSize: 13, color: colors.gold, marginTop: 2 },
  chevron: { fontSize: 22, color: colors.gold },
});
