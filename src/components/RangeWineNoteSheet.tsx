import { Modal, View, Text, TouchableOpacity, Pressable, StyleSheet, ActivityIndicator, ScrollView } from 'react-native';
import { useEffect, useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { IconRow } from './OptionCards';
import { PartnerOfferList } from './winecard/PartnerOffers';
import { fetchPartnerOffers, partnersAvailableHere, type PartnerOffer } from '../api/partners';
import { openWhereToBuy } from '../api/merchantLinks';
import { useAuth } from '../hooks/useAuth';
import { fetchRangeWineNote } from '../api/label';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';

// Tapping a wine in "The {producer} range" opens this — a short "inside line" on
// that wine plus its key technical details, fetched on demand. Shared by the
// scan intel card and the cellar wine card.
export function RangeWineNoteSheet({
  producer, wineName, region, tier, visible, onClose, source = 'intel-card',
}: {
  // Where the pop-up was opened, for referral / tap records.
  source?: 'wine-card' | 'intel-card';
  producer: string | null;
  wineName: string | null;
  region?: string | null;
  // The wine's placement in the producer's range (Entry … Flagship) so the note
  // stays consistent with the range card.
  tier?: string | null;
  visible: boolean;
  onClose: () => void;
}) {
  // Cache the inside line by wine identity so re-opening the same wine (even after
  // closing) is instant — Vinster generates it once, not on every open. staleTime
  // keeps it warm for the whole session (and well beyond).
  const norm = (s?: string | null) => (s ?? '').trim().toLowerCase();

  // "Find In The Market ›" (owner, 2026-12-17): Vinster Partners' listings for
  // this wine (any vintage), shown here; none (or outside the UK) → Wine-Searcher.
  const { session } = useAuth();
  const [finding, setFinding] = useState(false);
  const [offers, setOffers] = useState<PartnerOffer[] | null>(null);
  useEffect(() => { setOffers(null); setFinding(false); }, [visible, producer, wineName]);
  const findInMarket = async () => {
    if (finding) return;
    const wine = { producer: producer ?? '', wine_name: wineName ?? '', vintage: null };
    if (partnersAvailableHere()) {
      setFinding(true);
      try {
        const found = await fetchPartnerOffers({ ...wine, region: region ?? null });
        if (found.length) { setOffers(found); return; }
      } catch { /* fall back to Wine-Searcher */ } finally { setFinding(false); }
    }
    openWhereToBuy(wine, session?.user.id, source);
  };
  const enabled = visible && !!(wineName && wineName.trim());
  const { data: note, isFetching, isError } = useQuery({
    queryKey: ['range-wine-note', norm(producer), norm(wineName), norm(region), norm(tier)],
    queryFn: async () => {
      const r = await fetchRangeWineNote({ producer, wineName, region, tier });
      if (!r) throw new Error('no inside line'); // don't cache an empty result — let a retry re-fetch
      return r;
    },
    enabled,
    staleTime: 1000 * 60 * 60,
    gcTime: 1000 * 60 * 60,
    retry: 1,
  });
  const loading = enabled && isFetching && note == null && !isError;
  const failed = enabled && isError && !isFetching;

  const unknown = !!note && 'unknown' in note;
  const known = note && !('unknown' in note) ? note : null;
  const details = known ? [known.grape, known.region, known.style].filter(Boolean).join(' · ') : '';

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <View style={styles.overlay}>
        {/* Tap-outside-to-close backdrop sits BEHIND the sheet so it never
            competes with the note's ScrollView for touch/scroll gestures. */}
        <Pressable style={StyleSheet.absoluteFill} onPress={onClose} />
        <View style={styles.sheet}>
          {producer ? <Text style={styles.producerLine} numberOfLines={2}>{producer}</Text> : null}
          <Text style={styles.title} numberOfLines={2}>{wineName ?? 'Wine'}</Text>
          {loading ? (
            <View style={styles.loadingRow}>
              <ActivityIndicator color={colors.gold} />
              <Text style={styles.loadingText}>Pulling the inside line…</Text>
            </View>
          ) : unknown ? (
            <Text style={styles.failed}>Vinster doesn't know this wine well enough to comment.</Text>
          ) : known ? (
            <ScrollView
              style={styles.noteScroll}
              contentContainerStyle={styles.noteScrollContent}
              showsVerticalScrollIndicator
              nestedScrollEnabled
              keyboardShouldPersistTaps="handled"
            >
              {details ? <Text style={styles.details}>{details}</Text> : null}
              <Text style={styles.note}>{known.note}</Text>
            </ScrollView>
          ) : failed ? (
            <Text style={styles.failed}>Vinster couldn't pull the inside line just now. Tap the wine again to retry.</Text>
          ) : null}
          {offers ? (
            <View style={styles.offers}>
              <Text style={styles.offersTitle}>From Vinster Partners</Text>
              <ScrollView style={{ maxHeight: 260 }} nestedScrollEnabled>
                <PartnerOfferList offers={offers} source={source} showVintage />
              </ScrollView>
              <Text style={styles.wsLink} onPress={() => openWhereToBuy({ producer: producer ?? '', wine_name: wineName ?? '', vintage: null }, session?.user.id, source)} accessibilityRole="link">Or search on Wine-Searcher ›</Text>
            </View>
          ) : wineName ? (
            <View style={styles.marketRow}>
              <IconRow icon={finding ? 'hourglass-outline' : 'pricetag-outline'} title={finding ? 'Looking…' : 'Find In The Market'} subtitle="Vinster Partners or Wine-Searcher" onPress={() => void findInMarket()} disabled={finding} />
            </View>
          ) : null}
          <TouchableOpacity style={styles.closeBtn} onPress={onClose} activeOpacity={0.7}>
            <Text style={styles.closeText}>Close</Text>
          </TouchableOpacity>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  marketRow: { alignSelf: 'stretch', marginTop: spacing.md },
  offers: { alignSelf: 'stretch', marginTop: spacing.md },
  offersTitle: { fontFamily: fonts.bodySemibold, fontSize: 12, letterSpacing: 1.2, textTransform: 'uppercase', color: colors.gold, marginBottom: 6 },
  wsLink: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.gold, textAlign: 'center', marginTop: spacing.sm, textDecorationLine: 'underline' },
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'center', alignItems: 'center', paddingHorizontal: spacing.xl },
  sheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.gold, padding: spacing.xl, width: '100%', maxWidth: 460 },
  noteScroll: { maxHeight: 340 },
  noteScrollContent: { paddingBottom: spacing.xs },
  producerLine: { fontFamily: fonts.bodySemibold, fontSize: 20.5, color: colors.gold, textAlign: 'center', marginBottom: 4, letterSpacing: 0.3 },
  title: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, textAlign: 'center', marginBottom: spacing.sm, letterSpacing: 0.3 },
  details: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.gold, textAlign: 'center', marginBottom: spacing.md, letterSpacing: 0.3 },
  note: { fontFamily: fonts.bodyRegular, fontSize: 16, color: colors.text, lineHeight: 24 },
  loadingRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: spacing.sm, paddingVertical: spacing.lg },
  loadingText: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted },
  failed: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted, textAlign: 'center', lineHeight: 20, paddingVertical: spacing.md },
  closeBtn: { alignSelf: 'center', paddingVertical: spacing.sm, marginTop: spacing.md },
  closeText: { fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.gold, textDecorationLine: 'underline' },
});
