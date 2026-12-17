import { View, Text, ScrollView, TouchableOpacity, StyleSheet } from 'react-native';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { router } from 'expo-router';
import { useAuth } from '../hooks/useAuth';
import { supabase } from '../api/supabase';
import { showAlert } from './AppAlert';
import { splitPersonality } from '../utils/personalityText';
import { launchCamera, launchImageLibrary } from '../utils/imagePicker';
import { ensureMediaPermission } from '../utils/mediaPermissions';
import { uploadAlterEgoPhoto } from '../api/labelPhotos';
import { useLabelThumbUri } from '../hooks/useLabelImageUrl';
import { LabelImage } from './LabelImage';
import { useCellar } from '../hooks/useCellar';
import { FadedTile } from './FadedTile';
import { Collage } from './CellarInsightsCarousel';
import { colors, spacing, HOME_TILE } from '../constants/theme';
import { fontsSpectral as fonts } from '../constants/fonts';

// Best-effort removal of an alter-ego photo from storage (same bucket
// uploadAlterEgoPhoto writes to). A failure only leaves an orphaned file.
function removeAlterEgoPhoto(path: string) {
  supabase.storage.from('wine-labels').remove([path]).then(() => {}, () => {});
}

function fmtDate(iso: string | null | undefined) {
  if (!iso) return '';
  const d = new Date(iso);
  return Number.isNaN(d.getTime()) ? '' : d.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' });
}

// A tile's own photo, behind its title.
function TileImage({ path }: { path?: string | null }) {
  const uri = useLabelThumbUri(path);
  if (!uri) return null;
  return <LabelImage uri={uri} style={StyleSheet.absoluteFill} />;
}

// Carousel of the user's alter-ego sketches (title + date), newest first — each
// card opens that sketch. A user with none yet sees the brown "coming" card and
// two dashed "future" placeholders. Styled like the Cellar / Cookbook carousels.
export function AlterEgoCarousel() {
  const { session } = useAuth();
  const userId = session?.user.id;
  const qc = useQueryClient();
  // Bottles from the user's cellar for each sketch tile's faded collage
  // (owner, 2026-12-17: match the Home carousels). Each tile gets its own four.
  const { wines } = useCellar();
  const labelPaths = (wines ?? []).filter((w) => w.label_image_path).map((w) => w.label_image_path as string);
  const collageFor = (i: number) => {
    if (labelPaths.length === 0) return [];
    const out: string[] = [];
    for (let k = 0; k < Math.min(4, labelPaths.length); k++) out.push(labelPaths[(i * 4 + k) % labelPaths.length]);
    return out;
  };

  const { data: sketches = [] } = useQuery({
    queryKey: ['alter-ego-sketches', userId],
    enabled: !!userId,
    // Keep the cache alive for a day so returning to the Review tab renders the
    // cards INSTANTLY from cache (the momentary "unpopulated" flash was the
    // cache being garbage-collected between visits, not staleness). A normal
    // refetch still runs in the background — showing cached data meanwhile, so
    // no flash — which is what surfaces a newly generated alter-ego.
    gcTime: 1000 * 60 * 60 * 24,
    queryFn: async () => {
      const { data } = await supabase
        .from('personality_sketches')
        .select('id, text, created_at, image_path')
        .eq('user_id', userId!)
        .eq('category', 'alter-ego')
        .order('created_at', { ascending: false });
      return data ?? [];
    },
  });

  const hasSketches = sketches.length > 0;

  // Long-press an alter-ego card: Update Image, Delete Alter-Ego or Cancel.
  function openTileMenu(s: { id: string; text?: string | null; image_path?: string | null }) {
    const { title } = splitPersonality(s.text ?? '');
    showAlert({
      title: title || 'Your Vinster Alter-Ego',
      buttons: [
        { text: 'Update Image', onPress: () => setTimeout(() => openImageMenu(s), 350) },
        { text: 'Delete Alter-Ego', style: 'destructive', onPress: () => setTimeout(() => confirmDelete(s), 350) },
        { text: 'Cancel', style: 'cancel' },
      ],
    });
  }

  function openImageMenu(s: { id: string; image_path?: string | null }) {
    showAlert({
      title: 'Update Image',
      buttons: [
        { text: 'Open Camera', onPress: () => setTimeout(() => void pickImage(s.id, 'camera', s.image_path), 350) },
        { text: 'Upload Image', onPress: () => setTimeout(() => void pickImage(s.id, 'library', s.image_path), 350) },
        ...(s.image_path ? [{ text: 'Remove Image', style: 'destructive' as const, onPress: () => void saveImage(s.id, null, s.image_path) }] : []),
        { text: 'Cancel', style: 'cancel' as const },
      ],
    });
  }

  async function pickImage(id: string, source: 'camera' | 'library', oldPath?: string | null) {
    try {
      if (!userId || !(await ensureMediaPermission(source))) return;
      const res = source === 'camera'
        ? await launchCamera({ mediaTypes: ['images'], quality: 1 })
        : await launchImageLibrary({ mediaTypes: ['images'], quality: 1 });
      if (res.canceled || !res.assets[0]) return;
      const path = await uploadAlterEgoPhoto(userId, res.assets[0].uri, id);
      await saveImage(id, path, oldPath);
    } catch (err) {
      showAlert({ title: 'Could not add that photo', body: err instanceof Error ? err.message : 'Please try again.' });
    }
  }

  async function saveImage(id: string, path: string | null, oldPath?: string | null) {
    const { error } = await supabase.from('personality_sketches').update({ image_path: path }).eq('id', id);
    if (error) {
      // The new upload is now orphaned — tidy it away.
      if (path) removeAlterEgoPhoto(path);
      showAlert({ title: 'Could not update the image', body: 'Please try again.' });
      return;
    }
    // The replaced / removed photo is no longer referenced.
    if (oldPath && oldPath !== path) removeAlterEgoPhoto(oldPath);
    qc.invalidateQueries({ queryKey: ['alter-ego-sketches', userId] });
  }

  function confirmDelete(s: { id: string; text?: string | null; image_path?: string | null }) {
    const { title } = splitPersonality(s.text ?? '');
    showAlert({
      title: 'Delete this alter-ego?',
      body: `${title || 'This alter-ego'} will be removed from your carousel.`,
      buttons: [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Delete',
          style: 'destructive',
          onPress: async () => {
            try {
              // supabase-js RESOLVES (doesn't throw) on a DB/RLS failure, so
              // check the returned error explicitly or a failed delete would be
              // silently swallowed and the card would reappear on refetch.
              const { error } = await supabase.from('personality_sketches').delete().eq('id', s.id);
              if (error) throw new Error(error.message);
              if (s.image_path) removeAlterEgoPhoto(s.image_path);
              qc.invalidateQueries({ queryKey: ['alter-ego-sketches', userId] });
              // The Home tile reads its own query (owner bug sweep 2026-12-11).
              qc.invalidateQueries({ queryKey: ['latest-alter-ego-sketch', userId] });
            } catch (e) {
              showAlert({ title: 'Could not delete', body: e instanceof Error ? e.message : 'Please try again.' });
            }
          },
        },
      ],
    });
  }

  return (
    <>
    <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.carousel}>
      {hasSketches ? (
        sketches.map((s: any, i: number) => {
          const { title } = splitPersonality(s.text ?? '');
          const collage = collageFor(i);
          // No photo of its own → a faded collage of cellar bottles, the title in
          // gold over it and the date beneath, as on the Home carousels.
          if (!s.image_path && collage.length > 0) {
            return (
              <TouchableOpacity
                key={s.id}
                style={styles.collageCard}
                onPress={() => router.push(`/profile/personality?category=alter-ego&sketchId=${s.id}` as any)}
                onLongPress={() => openTileMenu(s)}
                delayLongPress={400}
                activeOpacity={0.85}
              >
                <FadedTile lines={[title || 'Your Vinster Alter-Ego']}>
                  <Collage paths={collage} />
                </FadedTile>
                <Text style={styles.collageDate} numberOfLines={1}>{fmtDate(s.created_at)}</Text>
              </TouchableOpacity>
            );
          }
          return (
            <TouchableOpacity
              key={s.id}
              style={styles.card}
              onPress={() => router.push(`/profile/personality?category=alter-ego&sketchId=${s.id}` as any)}
              onLongPress={() => openTileMenu(s)}
              delayLongPress={400}
              activeOpacity={0.85}
            >
              {s.image_path ? (
                <>
                  <TileImage path={s.image_path} />
                  {/* Over a photo the title and date sit on a band, as on the Cookbook tiles. */}
                  <View style={styles.band}>
                    <Text style={styles.cardName} numberOfLines={2}>{title || 'Your Vinster Alter-Ego'}</Text>
                    <Text style={styles.cardDate}>{fmtDate(s.created_at)}</Text>
                  </View>
                </>
              ) : (
                <>
                  <Text style={styles.cardName} numberOfLines={3}>{title || 'Your Vinster Alter-Ego'}</Text>
                  <Text style={styles.cardDate}>{fmtDate(s.created_at)}</Text>
                </>
              )}
            </TouchableOpacity>
          );
        })
      ) : (
        // No sketches yet — the brown "coming" card. Tap to have Vinster draw
        // the first sketch once there's enough to read.
        collageFor(0).length > 0 ? (
          <TouchableOpacity
            style={styles.collageCard}
            onPress={() => router.push('/profile/personality?category=alter-ego' as any)}
            activeOpacity={0.85}
          >
            <FadedTile lines={['You Are, As Yet, A Mystery']}>
              <Collage paths={collageFor(0)} />
            </FadedTile>
            <Text style={styles.collageDate} numberOfLines={2}>Vinster is quietly judging… your alter-ego is coming.</Text>
          </TouchableOpacity>
        ) : (
          <TouchableOpacity
            style={styles.mysteryCard}
            onPress={() => router.push('/profile/personality?category=alter-ego' as any)}
            activeOpacity={0.85}
          >
            <Text style={styles.mysteryTitle}>You Are, As Yet, A Mystery</Text>
            <Text style={styles.mysterySub}>Vinster is quietly judging… your alter-ego is coming.</Text>
          </TouchableOpacity>
        )
      )}
      {/* Two dashed "future" placeholders always trail the carousel. */}
      <View style={styles.futureCard}><Text style={styles.futureText}>Future Alter Ego's Appear Here</Text></View>
      <View style={styles.futureCard}><Text style={styles.futureText}>Future Alter Ego's Appear Here</Text></View>
    </ScrollView>
    <Text style={styles.hint}>Listed by recency · Swipe to view all →</Text>
    </>
  );
}

const styles = StyleSheet.create({
  // "Listed by recency · Swipe to view all →" hint above the carousel (matches
  // the Cookbook / storage carousels).
  hint: { paddingHorizontal: spacing.xl, paddingTop: spacing.xs, paddingBottom: spacing.xs, fontSize: 12, fontFamily: fonts.bodyItalic, color: colors.textMuted, letterSpacing: 0.3 },
  carousel: { paddingHorizontal: spacing.xl, gap: spacing.sm, paddingBottom: spacing.md },
  // Real sketch card — title then date beneath. Elegant (Cormorant) type to
  // match the Review header. Same footprint as the Cellar / Cookbook chips.
  // Deliberately a touch larger than the Cellar/Cookbook chips (190×134 vs
  // 152×108), with bigger type, as these alter-ego cards are the hero here.
  // Sage-green cards with a black outline (match the Cookbook / storage cards);
  // black title, dark-green date.
  collageCard: { width: HOME_TILE.w },
  collageDate: { fontSize: 14, fontFamily: fonts.headingSemibold, color: colors.text, marginTop: 6, letterSpacing: 0.2 },
  band: { backgroundColor: colors.titleBand, borderRadius: 10, paddingHorizontal: 12, paddingVertical: 6, alignItems: 'center', gap: 2 },
  card: { width: 190, height: 134, overflow: 'hidden', borderWidth: 1, borderColor: colors.borderWhite, borderRadius: 12, padding: spacing.md, justifyContent: 'center', alignItems: 'center', gap: spacing.xs, backgroundColor: colors.surface },
  cardName: { fontSize: 19, fontFamily: fonts.headingSemibold, color: colors.gold, lineHeight: 24, textAlign: 'center' },
  cardDate: { fontSize: 14, fontFamily: fonts.headingRegular, color: colors.textMuted, textAlign: 'center' },
  // Brown "your alter-ego is coming" placeholder.
  // Match the themed sketch cards (and the other tab carousels): brown surface,
  // gold title, muted-white sub — not the old off-theme brown/cream.
  mysteryCard: { width: 190, height: 134, borderWidth: 1, borderColor: colors.borderWhite, borderRadius: 12, padding: spacing.md, justifyContent: 'center', gap: 4, backgroundColor: colors.surface },
  mysteryTitle: { fontSize: 18, fontFamily: fonts.headingBold, color: colors.gold, lineHeight: 23 },
  mysterySub: { fontSize: 14, fontFamily: fonts.headingItalic, color: colors.textMuted, lineHeight: 18 },
  // Dashed gold "future" tiles — same look as the "+ Add" carousel tiles.
  futureCard: { width: HOME_TILE.w, height: HOME_TILE.h, borderWidth: 1, borderStyle: 'dashed', borderColor: colors.gold, borderRadius: 12, alignItems: 'center', justifyContent: 'center', paddingHorizontal: spacing.sm },
  futureText: { fontSize: 15, fontFamily: fonts.headingRegular, color: colors.gold, textAlign: 'center', lineHeight: 19 },
});
