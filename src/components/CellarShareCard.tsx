import { forwardRef } from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { share } from '../constants/theme';
import { ShareCardHeader } from './ShareCardHeader';

// Branded card for sharing a cellar list — the image that goes with the
// message (the full list travels as a PDF link). "Wine Cellar", then which
// list ("Full Cellar List", "Small Wine Rack"…), its wines and bottles, and the
// sharer's Cellar Note. Same frame and type as the recipe share card; captured
// off-screen as a PNG.

interface Props {
  // "Full Cellar List", or the storage location's name.
  listName: string;
  wineCount: number;
  bottleCount: number;
  // The sharer's own note, added just before sharing.
  userNote?: string | null;
}

export const CellarShareCard = forwardRef<View, Props>(({ listName, wineCount, bottleCount, userNote }, ref) => (
  <View ref={ref} collapsable={false} style={styles.card}>
    <View style={styles.inner}>
      <ShareCardHeader title="Wine Cellar" />
      <Text style={styles.list}>{listName}</Text>
      <Text style={styles.counts}>
        {wineCount} {wineCount === 1 ? 'Wine' : 'Wines'}  ·  {bottleCount} {bottleCount === 1 ? 'Bottle' : 'Bottles'}
      </Text>
      {userNote?.trim() ? (
        <View style={styles.noteBlock}>
          <Text style={styles.noteLabel}>Cellar Note</Text>
          <Text style={styles.note} numberOfLines={8}>{userNote.trim()}</Text>
        </View>
      ) : null}
    </View>
  </View>
));

const styles = StyleSheet.create({
  card: { width: 1080, backgroundColor: share.bg, padding: 28 },
  inner: { borderWidth: 4, borderColor: share.brand, borderRadius: 36, paddingHorizontal: 64, paddingVertical: 64, backgroundColor: share.bg },
  list: { fontFamily: 'CormorantGaramond_700Bold', fontSize: 58, lineHeight: 68, color: share.ink, textAlign: 'center', marginTop: 40 },
  counts: { fontFamily: 'CormorantGaramond_700Bold', fontSize: 26, color: share.brand, textTransform: 'uppercase', letterSpacing: 2.5, textAlign: 'center', marginTop: 20 },
  noteBlock: { marginTop: 44, borderTopWidth: 2, borderColor: share.brand, paddingTop: 28, gap: 10 },
  noteLabel: { fontFamily: 'CormorantGaramond_600SemiBold', fontSize: 28, color: share.brand, textTransform: 'uppercase', letterSpacing: 4, textAlign: 'center' },
  note: { fontFamily: 'CormorantGaramond_400Regular', fontSize: 34, lineHeight: 46, color: share.ink, textAlign: 'center' },
});
