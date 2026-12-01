import { forwardRef } from 'react';
import { ShareNoteBlock } from './ShareNoteBlock';
import { View, Text, Image, StyleSheet } from 'react-native';
import { share } from '../constants/theme';
import { ShareCardHeader } from './ShareCardHeader';
import { wineHeaderLine } from '../utils/wineHeader';

// Branded card for sharing a single wine review out of Your Wine
// Reviews. Mirrors WineListShareCard's frame, fonts and palette so the
// two share surfaces feel like one family. Rendered off-screen by the
// chosen.tsx screen, captured with react-native-view-shot, and passed
// to the native share sheet so users can post to WhatsApp / Instagram
// etc. — replaces the previous plain-text Share.share path.

interface Props {
  // The sharer's own note, added just before sharing.
  userNote?: string | null;
  // Wine identity
  producer: string | null | undefined;
  wineName: string;
  vintage: string | number | null | undefined;
  region?: string | null;

  // Review content
  userScore: number | null;
  criticScore?: number | null;
  flavourProfile?: string | null;     // tasting one-liner (when present)
  tastingNote?: string | null;        // the user's own note
  otherObservations?: string | null;

  // Stamp
  date: string | null;                // pre-formatted "19 May 2026"
  location: string | null;            // pre-formatted "Marco's, Soho"
  isFavourite?: boolean;

  // Label photo — a resolved local uri (caller pre-resolves the stored path so the
  // off-screen capture includes it). Omitted → the card renders without a photo.
  imageUri?: string | null;
  // Fires once the photo has drawn (or failed), so the caller can wait for it
  // before capturing the card.
  onImageReady?: () => void;
}

export const WineReviewShareCard = forwardRef<View, Props>(
  ({ producer, wineName, vintage, region, userScore, criticScore, flavourProfile, tastingNote, otherObservations, date, location, isFavourite, imageUri, onImageReady, userNote }, ref) => {
    const header = wineHeaderLine(producer, wineName, vintage);
    const stamp = [date, location].filter(Boolean).join(' · ');

    return (
      <View ref={ref} collapsable={false} style={styles.card}>
        <View style={styles.inner}>
          <ShareCardHeader title="My Wine Review" />

          {stamp ? (
            <Text style={styles.stamp} numberOfLines={2}>{stamp}</Text>
          ) : null}

          {imageUri ? (
            <View style={styles.photoFrame}>
              <Image source={{ uri: imageUri }} style={styles.photo} resizeMode="cover" onLoad={onImageReady} onError={onImageReady} />
            </View>
          ) : null}

          <View style={styles.wineBlock}>
            <Text style={styles.wineName} numberOfLines={3}>
              {isFavourite ? <Text style={styles.favouriteStar}>★ </Text> : null}
              {header}
            </Text>
            {region ? <Text style={styles.wineDetail} numberOfLines={2}>{region}</Text> : null}

            {(userScore != null || criticScore != null) ? (
              <View style={styles.scoresRow}>
                {userScore != null ? (
                  <View style={styles.scoreBox}>
                    <Text style={styles.scoreNumber}>{userScore}<Text style={styles.scoreUnit}> /100</Text></Text>
                    <Text style={styles.scoreLabel}>My Score</Text>
                  </View>
                ) : null}
                {criticScore != null ? (
                  <View style={styles.scoreBox}>
                    <Text style={styles.scoreNumber}>{criticScore}<Text style={styles.scoreUnit}> pts</Text></Text>
                    <Text style={styles.scoreLabel}>Critic Score</Text>
                  </View>
                ) : null}
              </View>
            ) : null}

            {flavourProfile ? (
              <Text style={styles.flavourLine} numberOfLines={3}>{flavourProfile}</Text>
            ) : null}

            {tastingNote && tastingNote.trim() ? (
              <Text style={styles.noteBody} numberOfLines={8}>“{tastingNote.trim()}”</Text>
            ) : null}

            {otherObservations && otherObservations.trim() ? (
              <Text style={styles.observationsBody} numberOfLines={6}>{otherObservations.trim()}</Text>
            ) : null}
            {/* The sharer's note. */}
            <ShareNoteBlock note={userNote} label="Review Note" />
          </View>
        </View>
      </View>
    );
  },
);

const CARD_WIDTH = 1080;

// Styles copied 1:1 from WineListShareCard's gold-on-terracotta frame
// so the two cards read as one family when a friend sees a Vinster
// share in a chat thread.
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
  stamp: { fontFamily: 'CormorantGaramond_400Regular_Italic', fontSize: 30, color: share.ink, textAlign: 'center', marginBottom: 32 },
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
  favouriteStar: { color: share.brand },
  wineDetail: { fontFamily: 'CormorantGaramond_400Regular', fontSize: 30, color: share.ink, lineHeight: 38 },
  scoresRow: { flexDirection: 'row', gap: 24, marginTop: 8 },
  scoreBox: { borderWidth: 1, borderColor: share.brandDim, borderRadius: 14, paddingVertical: 18, paddingHorizontal: 24, alignItems: 'flex-start' },
  scoreNumber: { fontFamily: 'CormorantGaramond_700Bold', fontSize: 44, color: share.gold },
  scoreUnit: { fontFamily: 'CormorantGaramond_600SemiBold', fontSize: 24, color: share.gold },
  scoreLabel: { fontFamily: 'CormorantGaramond_600SemiBold', fontSize: 20, color: share.inkMuted, textTransform: 'uppercase', letterSpacing: 2, marginTop: 4 },
  flavourLine: { fontFamily: 'CormorantGaramond_400Regular_Italic', fontSize: 28, color: share.brand, lineHeight: 36, marginTop: 4 },
  noteBody: { fontFamily: 'CormorantGaramond_400Regular_Italic', fontSize: 30, color: share.ink, lineHeight: 40, marginTop: 4 },
  observationsBody: { fontFamily: 'CormorantGaramond_400Regular', fontSize: 26, color: share.ink, lineHeight: 34 },
});
