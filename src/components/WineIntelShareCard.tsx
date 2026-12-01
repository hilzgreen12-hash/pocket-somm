import { forwardRef } from 'react';
import { ShareNoteBlock } from './ShareNoteBlock';
import { View, Text, Image, StyleSheet } from 'react-native';
import { share } from '../constants/theme';
import { ShareCardHeader } from './ShareCardHeader';
import { wineHeaderLine } from '../utils/wineHeader';

// Branded card for sharing a wine's Vinster "intelligence" — critic score,
// drinking window, estimated value and Vinster's tasting note — out of the
// cellar wine card. Mirrors WineReviewShareCard's gold-on-terracotta frame,
// fonts and palette so every Vinster share reads as one family. Rendered
// off-screen, captured with react-native-view-shot and handed to the native
// share sheet. All values arrive pre-formatted (e.g. "£45", "2024–2032") so
// this card stays presentational.

interface Props {
  // The sharer's own note, added just before sharing.
  userNote?: string | null;
  // Wine identity
  producer: string | null | undefined;
  wineName: string | null | undefined;
  vintage: string | number | null | undefined;
  region?: string | null;
  grape?: string | null;

  // Intelligence
  criticScore?: number | null;
  drinkingWindow?: string | null;   // pre-formatted "2024–2032" or a status label
  estimatedValue?: string | null;   // pre-formatted "£45"
  tastingNote?: string | null;      // Vinster's AI tasting note

  // Label photo — a resolved local uri (caller pre-resolves the stored path so the
  // off-screen capture includes it). Omitted → the card renders without a photo.
  imageUri?: string | null;
  // Fires once the photo has drawn (or failed), so the caller can wait for it
  // before capturing the card.
  onImageReady?: () => void;
}

export const WineIntelShareCard = forwardRef<View, Props>(
  ({ producer, wineName, vintage, region, grape, criticScore, drinkingWindow, estimatedValue, tastingNote, imageUri, onImageReady, userNote }, ref) => {
    const header = wineHeaderLine(producer, wineName, vintage);
    const hasStats = criticScore != null || !!drinkingWindow || !!estimatedValue;

    return (
      <View ref={ref} collapsable={false} style={styles.card}>
        <View style={styles.inner}>
          <ShareCardHeader title="Wine Intelligence" />

          {imageUri ? (
            <View style={styles.photoFrame}>
              <Image source={{ uri: imageUri }} style={styles.photo} resizeMode="cover" onLoad={onImageReady} onError={onImageReady} />
            </View>
          ) : null}

          <View style={styles.wineBlock}>
            <Text style={styles.wineName} numberOfLines={3}>{header}</Text>
            {region ? <Text style={styles.wineDetail} numberOfLines={2}>{region}</Text> : null}
            {grape ? <Text style={styles.grapeLine} numberOfLines={2}>{grape}</Text> : null}

            {hasStats ? (
              <View style={styles.statsRow}>
                {criticScore != null ? (
                  <View style={styles.statBox}>
                    <Text style={styles.statValue}>{criticScore}<Text style={styles.statUnit}> pts</Text></Text>
                    <Text style={styles.statLabel}>Critic Score</Text>
                  </View>
                ) : null}
                {drinkingWindow ? (
                  <View style={styles.statBox}>
                    <Text style={styles.statValue}>{drinkingWindow}</Text>
                    <Text style={styles.statLabel}>Drinking Window</Text>
                  </View>
                ) : null}
                {estimatedValue ? (
                  <View style={styles.statBox}>
                    <Text style={styles.statValue}>{estimatedValue}</Text>
                    <Text style={styles.statLabel}>Estimated Value</Text>
                  </View>
                ) : null}
              </View>
            ) : null}

            {tastingNote && tastingNote.trim() ? (
              <Text style={styles.noteBody} numberOfLines={10}>{tastingNote.trim()}</Text>
            ) : null}
            {/* The sharer's note. */}
            <ShareNoteBlock note={userNote} label="Note" />
          </View>
        </View>
      </View>
    );
  },
);

const CARD_WIDTH = 1080;

// Styles mirror WineReviewShareCard 1:1 so the share surfaces feel identical.
const styles = StyleSheet.create({
  card: {
    width: CARD_WIDTH,
    backgroundColor: share.bg,
    padding: 28,
  },
  inner: {
    borderWidth: 4,
    borderColor: share.brand,
    borderRadius: 36,
    paddingHorizontal: 72,
    paddingVertical: 72,
    backgroundColor: share.bg,
  },
  photoFrame: { alignSelf: 'center', width: 520, height: 560, borderRadius: 22, borderWidth: 2, borderColor: share.brand, overflow: 'hidden', marginBottom: 28, backgroundColor: 'rgba(127,79,76,0.06)' },
  photo: { width: '100%', height: '100%' },
  wineBlock: {
    borderWidth: 2,
    borderColor: share.brand,
    borderRadius: 22,
    paddingHorizontal: 36,
    paddingVertical: 36,
    backgroundColor: 'rgba(127,79,76,0.06)',
    gap: 16,
  },
  wineName: { fontFamily: 'CormorantGaramond_700Bold', fontSize: 44, color: share.ink, lineHeight: 52 },
  wineDetail: { fontFamily: 'CormorantGaramond_400Regular', fontSize: 30, color: share.ink, lineHeight: 38 },
  grapeLine: { fontFamily: 'CormorantGaramond_400Regular_Italic', fontSize: 28, color: share.brand, lineHeight: 36 },
  statsRow: { flexDirection: 'row', flexWrap: 'wrap', gap: 24, marginTop: 8 },
  statBox: { borderWidth: 1, borderColor: share.brandDim, borderRadius: 14, paddingVertical: 18, paddingHorizontal: 24, alignItems: 'flex-start' },
  statValue: { fontFamily: 'CormorantGaramond_700Bold', fontSize: 40, color: share.gold },
  statUnit: { fontFamily: 'CormorantGaramond_600SemiBold', fontSize: 24, color: share.gold },
  statLabel: { fontFamily: 'CormorantGaramond_600SemiBold', fontSize: 20, color: share.inkMuted, textTransform: 'uppercase', letterSpacing: 2, marginTop: 4 },
  noteBody: { fontFamily: 'CormorantGaramond_400Regular_Italic', fontSize: 30, color: share.ink, lineHeight: 40, marginTop: 4 },
});
