import { IconRow } from '../../src/components/OptionCards';
import { useState } from 'react';
import { View, Text, TouchableOpacity, StyleSheet, ScrollView, useWindowDimensions, Modal } from 'react-native';
import { router } from 'expo-router';
import { TabSwipeView } from '../../src/components/TabSwipeView';
import { HelpTitle } from '../../src/components/HelpTitle';
import { VinsterHeader } from '../../src/components/VinsterHeader';
import { CookbookFoldersCarousel } from '../../src/components/CookbookFoldersCarousel';
import { useLabelStore } from '../../src/stores/labelStore';
import { useFoodPairingStore } from '../../src/stores/foodPairingStore';
import { useChefLabelHistory, useChefPairingHistory } from '../../src/hooks/useChefHistory';
import { colors, spacing } from '../../src/constants/theme';
import { fontsSpectral as fonts } from '../../src/constants/fonts';

interface AppMessage { title: string; body: string; }

const CHEF_HELP = `Start with a wine and Vinster generates original, chef-inspired recipes; start with a recipe and it finds a wine to match — from your cellar or beyond, suited to your ingredients and budget.

Set your dietary preferences and restrictions in the You tab (or adjust them per search) and Vinster shapes every recipe and pairing around them.

Keep the recipes and pairing notes you love in Your Cookbook, and share them with friends.`;

export default function ChefTab() {
  const { height } = useWindowDimensions();
  // Match the Cellar / Community tabs so the header sits at a consistent
  // height across the bottom-nav surfaces.
  const paddingTop = Math.max(55, height * 0.095);
  const { pairings, wineDetailsConfirmed } = useLabelStore();
  const { generalResult, cellarResult, setDish, setMode, setCellarResult, setGeneralResult } = useFoodPairingStore();
  const { sessions: labelSessions } = useChefLabelHistory();
  const { sessions: pairingSessions } = useChefPairingHistory();
  const [message, setMessage] = useState<AppMessage | null>(null);

  function handleViewLastPairing() {
    if (generalResult || cellarResult) {
      router.push('/chef/pairing-results');
      return;
    }
    const last = pairingSessions[0];
    if (!last) {
      setMessage({ title: 'No previous search', body: 'Once you save a wine pairing to your archive, you can come back here to revisit it.' });
      return;
    }
    setDish(last.dish);
    setMode(last.mode);
    if (last.mode === 'cellar') setCellarResult(last.cellar_result ?? []);
    else setGeneralResult(last.general_result ?? [], last.general_summary ?? undefined);
    router.push({
      pathname: '/chef/pairing-results',
      params: {
        fromHistory: 'true',
        savedAt: last.saved_at,
        city: last.city ?? '',
      },
    });
  }

  function handleViewLastLabelSearch() {
    if (wineDetailsConfirmed && pairings.length) {
      router.push('/chef/results');
      return;
    }
    const last = labelSessions[0];
    if (!last) {
      setMessage({ title: 'No previous search', body: 'Once you save a label scan to your archive, you can come back here to revisit it.' });
      return;
    }
    // History view — the results screen reads the saved session by id.
    router.push({
      pathname: '/chef/results',
      params: {
        fromHistory: 'true',
        sessionId: last.id,
        savedAt: last.saved_at,
        city: last.city ?? '',
      },
    });
  }

  return (
    <TabSwipeView style={styles.container}>
    <ScrollView style={{ flex: 1 }} contentContainerStyle={{ paddingBottom: 20, paddingTop }}>

      <VinsterHeader blank />

      <View style={styles.titleRow}>
        <HelpTitle label="Pair" title="How Pair works" body={CHEF_HELP} textStyle={styles.appName} />
        {/* "Ask Vinster" removed from the tab header; the Quick Command inside
            Find a Pairing and the recipe requirements screen stays. */}
      </View>

      <View style={styles.section}>
        <Text style={styles.topBlurb}>
          Generate chef-inspired recipes or wine pairing recommendations from your cellar and beyond. Keep the recipes you love and pairing notes in your cookbook.
        </Text>
      </View>

      {/* Rule between the blurb and the pairing flows (Voice Command now lives in
          the header, so the flows move up into the reclaimed space). */}
      <View style={[styles.divider, styles.voiceDivider]} />

      {/* The two pairing flows — tap to start; press-and-hold to revisit the
          last result. */}
      <View style={styles.section}>
        {/* Idea B (owner, 2026-12-17): full-width icon tiles with a line saying how
            each starts. Long-press still reopens the last result. */}
        <IconRow large icon="wine-outline" title="I've got a wine, find me a recipe" subtitle="Scan it, pick it from your cellar or search" onPress={() => router.push('/chef/review-requirements')} onLongPress={handleViewLastLabelSearch} />
        <IconRow large icon="restaurant-outline" title="I've got a recipe, find me a wine" subtitle="From your home storage, or a style to buy" onPress={() => router.push('/chef/find-pairing')} onLongPress={handleViewLastPairing} />
      </View>

      <View style={styles.divider} />

      {/* Your Cookbook — the archive header + stats bar copied here, with the
          folders rendered as boxes (see CookbookFoldersCarousel). */}
      <CookbookFoldersCarousel />

      <Modal visible={!!message} transparent animationType="fade" onRequestClose={() => setMessage(null)}>
        <TouchableOpacity style={styles.modalOverlay} activeOpacity={1} onPress={() => setMessage(null)}>
          <TouchableOpacity activeOpacity={1} style={styles.modalSheet} onPress={() => {}}>
            <Text style={styles.modalTitle}>{message?.title}</Text>
            <Text style={styles.modalBody}>{message?.body}</Text>
            <TouchableOpacity style={styles.modalButton} onPress={() => setMessage(null)}>
              <Text style={styles.modalButtonText}>Got it</Text>
            </TouchableOpacity>
          </TouchableOpacity>
        </TouchableOpacity>
      </Modal>
    </ScrollView>
    </TabSwipeView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  // Big "Chef" tab title — header, Cormorant.
  appName: { fontSize: 42, fontFamily: fonts.headingBold, color: '#FFFFFF', letterSpacing: 1.5, textAlign: 'center' },
  titleRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: spacing.sm, marginBottom: spacing.sm },
  // 18pt either side of every separator, app-wide.
  divider: { height: 1, backgroundColor: colors.divider, marginHorizontal: spacing.xl, marginVertical: 18 },

  // First divider after the Voice Command button — 18 above/below to match Home.
  // Header separator: 18pt from the blurb's last line (it has 4 of its own) and 18pt below, as on Home.
  voiceDivider: { marginTop: 14, marginBottom: 18 },

  section: { paddingHorizontal: spacing.xl, gap: spacing.sm },

  // Top blurb under the Chef heading — italic blurb directly under the
  // tab title, kept Cormorant per user spec ("blurbs below the headers
  // on the tab screens"). Italics retained.
  topBlurb: { fontSize: 19, fontFamily: fonts.headingRegular, color: '#FFFFFF', lineHeight: 26, marginBottom: spacing.xs, textAlign: 'center' },

  buttonFull: { borderWidth: 1, borderColor: '#FFFFFF', borderRadius: 14, paddingVertical: spacing.sm, paddingHorizontal: spacing.md, alignItems: 'center' },
  // Button label — Cormorant. Matched to the other tab pages (14pt).
  buttonText: { color: '#FFFFFF', fontFamily: fonts.headingSemibold, fontSize: 14, textAlign: 'center' },
  modalOverlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'center', alignItems: 'center', paddingHorizontal: spacing.xl },
  modalSheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.border, padding: spacing.xl, width: '100%' },
  // Pop-up title — Cormorant. Pop-up body — Inter.
  modalTitle: { fontFamily: fonts.headingBold, fontSize: 22, color: colors.text, textAlign: 'center', letterSpacing: 0.5, marginBottom: spacing.sm },
  modalBody: { fontFamily: fonts.bodyRegular, fontSize: 17, color: '#FFFFFF', textAlign: 'center', lineHeight: 24, marginBottom: spacing.lg },
  modalButton: { borderWidth: 1, borderColor: '#FFFFFF', borderRadius: 12, paddingVertical: spacing.sm, alignItems: 'center' },
  // Pop-up button — Cormorant.
  modalButtonText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: '#FFFFFF' },
});
