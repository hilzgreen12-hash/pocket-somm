import type { ReactNode } from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { HOME_TILE, colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';

// The faded Home tile (owner, 2026-12-07): the picture at 55% under a dark
// wash with the tile's name over it in gold — the Search & Discover and
// Community Musings look, used across the Home carousels. `lines` are stacked
// (e.g. "12 December" over "2026"); the first is the larger.
export function FadedTile({ lines, children, width = HOME_TILE.w, height = HOME_TILE.h }: {
  lines: string[];
  children: ReactNode;
  width?: number;
  height?: number;
}) {
  return (
    <View style={[styles.frame, { width, height }]}>
      <View style={styles.picture} pointerEvents="none">{children}</View>
      <View style={styles.scrim} pointerEvents="none" />
      <View style={styles.overlay} pointerEvents="none">
        {lines.filter(Boolean).map((l, i) => (
          // textBreakStrategy="simple": Android's default line-breaking can drop
          // the last word of a wrapped title ("Archived Last" for "Archived
          // Last Month", owner 2026-12-08).
          <Text key={i} style={i === 0 ? styles.title : styles.sub} numberOfLines={3} textBreakStrategy="simple" allowFontScaling={false}>{l}</Text>
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  frame: { borderRadius: 12, overflow: 'hidden', backgroundColor: colors.surface, borderWidth: 1, borderColor: colors.borderWhite },
  picture: { ...StyleSheet.absoluteFillObject, opacity: 0.63 },
  scrim: { ...StyleSheet.absoluteFillObject, backgroundColor: 'rgba(18,11,10,0.39)' },
  overlay: { ...StyleSheet.absoluteFillObject, alignItems: 'center', justifyContent: 'center', paddingHorizontal: spacing.sm },
  title: { fontSize: 19, fontFamily: fonts.headingSemibold, color: colors.gold, lineHeight: 24, textAlign: 'center' },
  sub: { fontSize: 17, fontFamily: fonts.headingSemibold, color: colors.gold, lineHeight: 22, textAlign: 'center', marginTop: 2 },
});
