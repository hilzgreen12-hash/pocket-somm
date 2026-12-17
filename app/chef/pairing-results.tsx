import { useState, useRef } from 'react';
import { ScrollView, View, Text, TextInput, TouchableOpacity, StyleSheet, Modal, Share } from 'react-native';
import { KeyboardAvoidingView } from 'react-native-keyboard-controller';
import * as Sharing from 'expo-sharing';
import { shareResult, sharerNameFrom, vinsterSharedLead } from '../../src/utils/shareCard';
import { askShareNote, afterNoteRedraw } from '../../src/services/shareNote';
import { captureRef } from 'react-native-view-shot';
import { showAlert } from '../../src/components/AppAlert';
import { VINSTER_TEXT_SHARE_FOOTER } from '../../src/constants/share';
import { PairMasthead } from '../../src/components/PairMasthead';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { router, useLocalSearchParams } from 'expo-router';
import { useFoodPairingStore, type CellarRecommendation, type GeneralRecommendation, type PriceBandExample, type ServingSuggestion, type ComplementaryWine } from '../../src/stores/foodPairingStore';
import { useCellar, invalidateCellarViews } from '../../src/hooks/useCellar';
import { useHomeCellarWines } from '../../src/hooks/useHomeCellarWines';
import { useAuth } from '../../src/hooks/useAuth';
import { usePreferences } from '../../src/hooks/usePreferences';
import { fetchPlacementsForWines } from '../../src/api/placements';
import { archiveBottles, ARCHIVE_NOTE_MAX } from '../../src/services/archiveNight';
import { todayYmd } from '../../src/utils/reviewDate';
import { currencySymbol } from '../../src/constants/currency';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';
import type { CellarWine } from '../../src/types/wine';
import { cellarWinesForStyle } from '../../src/utils/cellarStyleMatch';
import { wineNameParts } from '../../src/utils/wineHeader';

function isPriceBandExample(ex: PriceBandExample | string): ex is PriceBandExample {
  return typeof ex === 'object' && ex !== null && 'priceBand' in ex;
}

// Shared "Serving Suggestion" block: how to serve the wine (temperature,
// decanting, glassware) plus a wine to enjoy before and after. Renders nothing
// for archived pairings generated before these fields existed.
function ServingBlock({ serving, aperitif, digestif }: { serving?: ServingSuggestion; aperitif?: ComplementaryWine; digestif?: ComplementaryWine }) {
  const hasServing = !!(serving && (serving.temperature || serving.decant || serving.glassware));
  const hasBefore = !!aperitif?.style;
  const hasAfter = !!digestif?.style;
  if (!hasServing && !hasBefore && !hasAfter) return null;
  return (
    <>
      {hasServing ? (
        <>
          <Text style={[styles.cardSection, { marginTop: spacing.md }]}>Serving Suggestion</Text>
          {serving?.temperature ? <Text style={styles.cardItem}>Temperature · {serving.temperature}</Text> : null}
          {serving?.decant ? <Text style={styles.cardItem}>Decanting · {serving.decant}</Text> : null}
          {serving?.glassware ? <Text style={styles.cardItem}>Glassware · {serving.glassware}</Text> : null}
        </>
      ) : null}
      {hasBefore ? (
        <>
          <Text style={[styles.cardSection, { marginTop: spacing.md }]}>Enjoy Before</Text>
          <Text style={styles.cardItem}>{aperitif!.style}{aperitif!.reason ? ` — ${aperitif!.reason}` : ''}</Text>
        </>
      ) : null}
      {hasAfter ? (
        <>
          <Text style={[styles.cardSection, { marginTop: spacing.md }]}>Enjoy After</Text>
          <Text style={styles.cardItem}>{digestif!.style}{digestif!.reason ? ` — ${digestif!.reason}` : ''}</Text>
        </>
      ) : null}
    </>
  );
}

// Capitalise the dish so the results heading reads as a proper title
// regardless of how the user typed their brief.
function titleCase(s: string): string {
  return s.replace(/\b\w/g, (c) => c.toUpperCase());
}

const RANK_LABELS = ['1st choice', '2nd choice', '3rd choice'];

function CellarResults({ recommendations, wines, onSelect }: {
  recommendations: CellarRecommendation[];
  wines: ReturnType<typeof useCellar>['wines'];
  onSelect: (wine: CellarWine, recName: string) => void;
}) {
  // Only show recommendations that still map to a real cellar wine — the model
  // occasionally emits a "placeholder" filler rec when it can't field three
  // genuine matches, which used to render as a dead "no longer in your cellar"
  // card. Drop those rather than surface them.
  const live = recommendations.filter((rec) => wines.some((w) => w.id === rec.cellarWineId));
  // Where each wine's bottles are, so "View in Your Home Storage" jumps
  // straight to one of them: a rack or fridge, a bin cell, else an alt cellar.
  const liveIds = live.map((rec) => rec.cellarWineId);
  const { data: placements = [] } = useQuery({
    queryKey: ['placements-list', 'pairing', liveIds.join(',')],
    queryFn: () => fetchPlacementsForWines(liveIds),
    enabled: liveIds.length > 0,
  });
  function storageHref(w: CellarWine): string {
    const mine = placements.filter((p) => p.cellar_wine_id === w.id);
    const rack = mine.find((p) => p.kind === 'rack');
    if (rack) return `/cellar/rack/${rack.rack_id}?highlight=${w.id}`;
    const cell = mine.find((p) => p.kind === 'bin');
    if (cell) return `/cellar/bin/cell/${cell.bin_cell_id}`;
    const loc = mine.find((p) => p.kind === 'location');
    if (loc) return `/cellar/storage-location/${loc.storage_location_id}?highlight=${w.id}`;
    return `/cellar/${w.id}`; // not placed anywhere → the wine card
  }
  return (
    <>
      {live.map((rec) => {
        const wine = wines.find((w) => w.id === rec.cellarWineId)!;
        // Vintage rides in the title (plain, no brackets); the subtitle carries
        // only region/country so the year isn't repeated.
        const v = wine.vintage != null ? String(wine.vintage) : '';
        // Title from the cellar's own producer + wine name — the AI's wineName
        // can arrive as "X by Producer, Region, Country (2021)", repeating the
        // region shown just below (seen 2026-12-07).
        const producer = (wine.producer ?? '').trim();
        const name = (wine.wine_name ?? '').trim();
        const own = producer && name && !name.toLowerCase().startsWith(producer.toLowerCase())
          ? `${producer} ${name}` : (name || producer);
        const base = own || rec.wineName;
        const title = v && !base.includes(v) ? `${base} ${v}` : base;
        const subtitle = wine.region ?? '';
        return (
          <View key={rec.cellarWineId} style={styles.card}>
            {/* Tap the wine name (or the View Wine Intel link) to open its card. */}
            <TouchableOpacity onPress={() => router.push(`/cellar/${wine.id}` as any)} activeOpacity={0.7}>
              <Text style={styles.cardWine}>{title}</Text>
            </TouchableOpacity>
            {subtitle ? <Text style={[styles.cardSubtitle, styles.cardSubtitleWhite]}>{subtitle}</Text> : null}
            <TouchableOpacity onPress={() => router.push(`/cellar/${wine.id}` as any)} activeOpacity={0.7} hitSlop={{ top: 6, bottom: 6, left: 4, right: 4 }} style={styles.intelLink}>
              <Text style={styles.intelLinkText}>View Wine Intel</Text>
            </TouchableOpacity>
            <Text style={styles.cardBody}>{rec.rationale}</Text>

            {rec.serving || rec.aperitif || rec.digestif ? (
              <ServingBlock serving={rec.serving} aperitif={rec.aperitif} digestif={rec.digestif} />
            ) : rec.servingTip ? (
              <>
                <Text style={[styles.cardSection, { marginTop: spacing.md }]}>Serving tip</Text>
                <Text style={styles.cardItem}>{rec.servingTip}</Text>
              </>
            ) : null}

            {/* Jump straight to where this bottle lives (rack / bin / location). */}
            <TouchableOpacity onPress={() => router.push(storageHref(wine) as any)} activeOpacity={0.8} style={styles.cardBtn}>
              <Text style={styles.cardBtnText}>View In Your Home Storage</Text>
            </TouchableOpacity>

            <TouchableOpacity onPress={() => onSelect(wine, rec.wineName)} activeOpacity={0.8} style={styles.cardBtn}>
              <Text style={styles.cardBtnText}>Select and Archive This Wine</Text>
            </TouchableOpacity>
          </View>
        );
      })}
    </>
  );
}

function GeneralResults({ results, summary, currency, wines }: { results: GeneralRecommendation[]; summary: string | null; currency: string; wines: CellarWine[] }) {
  const sym = currencySymbol(currency);
  // "Find in My Cellar" per style: which results have been checked.
  const [checked, setChecked] = useState<Set<number>>(() => new Set());
  return (
    <>
      {summary ? <Text style={styles.summary}>{summary}</Text> : null}
      {results.map((result, i) => (
        <View key={i} style={styles.card}>
          <Text style={styles.cardWine}>{result.wineStyle}</Text>
          <Text style={styles.cardSubtitle}>{RANK_LABELS[i] ?? `Choice ${i + 1}`} · {result.region}</Text>
          <Text style={styles.cardBody}>{result.whyItWorks}</Text>

          <Text style={[styles.cardSection, { marginTop: spacing.md }]}>What to look for</Text>
          <Text style={styles.cardItem}>{result.characteristics}</Text>

          {/* Legacy archived pairings may still carry a free-text priceGuide. */}
          {result.priceGuide ? (
            <Text style={[styles.cardItem, { color: colors.gold, marginTop: spacing.xs }]}>{result.priceGuide}</Text>
          ) : null}

          {/* Current pairings carry a single budget-appropriate whereToLook.
              Older archived pairings fall back to the price-band examples. */}
          {result.whereToLook ? (
            <>
              <Text style={[styles.cardSection, { marginTop: spacing.md }]}>Where to look</Text>
              <Text style={styles.cardItem}>{result.whereToLook}</Text>
            </>
          ) : result.examples && result.examples.length > 0 ? (
            <>
              <Text style={[styles.cardSection, { marginTop: spacing.md }]}>Where to look for it</Text>
              {result.examples.map((ex, j) => {
                if (isPriceBandExample(ex)) {
                  const band = Math.min(3, Math.max(1, ex.priceBand));
                  return (
                    <View key={j} style={styles.bandRow}>
                      <Text style={styles.bandSymbol}>{sym.repeat(band)}</Text>
                      <Text style={styles.bandRegion}>{ex.region}</Text>
                    </View>
                  );
                }
                // Legacy archived pairings carried producer-string examples.
                return <Text key={j} style={styles.cardItem}>· {ex}</Text>;
              })}
            </>
          ) : null}

          <ServingBlock serving={result.serving} aperitif={result.aperitif} digestif={result.digestif} />

          {/* Find Wine Near Me (Vinster Partners, then Wine-Searcher) is faded
              and not tappable until it works well (owner, 2026-12-08) — shown
              so users can see it's coming. The screen stays at
              /chef/find-near-me with params { style, region } for when it returns. */}
          <View style={[styles.cardBtn, styles.cardBtnSoon]} pointerEvents="none">
            <Text style={styles.cardBtnText}>Find Wine Near Me · Coming Soon</Text>
          </View>

          {/* Find in My Cellar (owner, 2026-12-07): home wines that fit this
              style, matched on the phone — no lookup. */}
          <TouchableOpacity
            style={styles.cardBtn}
            activeOpacity={0.8}
            onPress={() => setChecked((prev) => new Set(prev).add(i))}
          >
            <Text style={styles.cardBtnText}>Find in My Cellar</Text>
          </TouchableOpacity>
          {checked.has(i) ? (() => {
            const found = cellarWinesForStyle(wines, result.wineStyle, result.region);
            if (!found.length) return <Text style={styles.cellarNone}>There are no wines that match currently in your cellar</Text>;
            return (
              <View style={styles.cellarFound}>
                {found.slice(0, 8).map((w) => {
                  const name = [...wineNameParts(w.producer, w.wine_name)].filter(Boolean).join(' ');
                  return (
                    <TouchableOpacity key={w.id} onPress={() => router.push(`/cellar/${w.id}` as any)} activeOpacity={0.7} style={styles.cellarFoundRow}>
                      <Text style={styles.cellarFoundName} numberOfLines={2}>{name}{w.vintage ? ` ${w.vintage}` : ''}</Text>
                      <Text style={styles.cellarFoundMeta}>{w.quantity} {w.quantity === 1 ? 'bottle' : 'bottles'} · View Wine Intel</Text>
                    </TouchableOpacity>
                  );
                })}
                {found.length > 8 ? <Text style={styles.cellarFoundMore}>and {found.length - 8} more in your cellar</Text> : null}
              </View>
            );
          })() : null}
        </View>
      ))}
    </>
  );
}

export default function PairingResultsScreen() {
  const { savedAt, city } = useLocalSearchParams<{ fromHistory?: string; savedAt?: string; city?: string }>();
  const { dish, mode, cellarResult, generalResult, generalSummary } = useFoodPairingStore();
  // Only bottles kept at home are recommended (never external storage).
  const { wines } = useHomeCellarWines();
  const { session } = useAuth();
  const { preferences } = usePreferences();
  const userCurrency = preferences?.defaultCurrency ?? 'GBP';
  const qc = useQueryClient();
  const [renderedAt] = useState(() => new Date().toISOString());
  // Share the whole results area as a high-resolution PNG so the print stays
  // crisp. captureRef renders at the device pixel ratio (no upscaling blur);
  // we capture the laid-out content view so off-screen results are included.
  const shareRef = useRef<View>(null);
  const [sharing, setSharing] = useState(false);

  // The sharer's optional note, shown at the foot of the captured results.
  const [shareUserNote, setShareUserNote] = useState<string | null>(null);
  async function handleSharePage() {
    if (sharing) return;
    const userNote = await askShareNote({ title: 'Pairing Note', name: titleCase(dish) || 'Your pairing' });
    if (userNote === undefined) return;
    setShareUserNote(userNote);
    await afterNoteRedraw();
    setSharing(true);
    try {
      await new Promise((r) => setTimeout(r, 60)); // one paint before snapshot
      if (shareRef.current && (await Sharing.isAvailableAsync())) {
        const uri = await captureRef(shareRef, { format: 'png', quality: 1, result: 'tmpfile' });
        await shareResult(uri, { sharerName: sharerNameFrom(session), message: vinsterSharedLead(sharerNameFrom(session), 'a wine pairing') });
        return;
      }
      await Share.share({ message: `My Vinster wine pairing for ${titleCase(dish)}${VINSTER_TEXT_SHARE_FOOTER}` });
    } catch (err) {
      showAlert({ title: 'Could not share', body: err instanceof Error ? err.message : 'Please try again.' });
    } finally {
      setSharing(false);
      setShareUserNote(null);
    }
  }

  // Selection modal — opens when the user taps "Select This Wine" on a
  // cellar recommendation. Lets them archive bottles without leaving the
  // results page.
  const [selecting, setSelecting] = useState<{ wine: CellarWine; recName: string } | null>(null);
  const [bottleCount, setBottleCount] = useState('1');
  // Cellar Note carried onto the archived bottle — prefilled "Opened with <the
  // recipe> · <date>" so the archive records why/when it was opened.
  const [archiveNote, setArchiveNote] = useState('');
  const [archiving, setArchiving] = useState(false);
  const [archivedSuccess, setArchivedSuccess] = useState<{ count: number; recName: string } | null>(null);

  const stampDateSource = savedAt || renderedAt;
  const stampDate = stampDateSource
    ? new Date(stampDateSource).toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric' })
    : null;
  const stampLocation = (city ?? '').trim() || null;

  function handleBack() {
    // Don't reset — keep the latest search in memory so "View last result"
    // on the Chef tab can return the user to it within the same session.
    router.replace('/(tabs)/chef');
  }

  function openSelect(wine: CellarWine, recName: string) {
    setSelecting({ wine, recName });
    setBottleCount('1');
    setArchiveNote(`Opened with ${titleCase(dish)}`.slice(0, ARCHIVE_NOTE_MAX));
    setArchivedSuccess(null);
  }

  function closeSelect() {
    setSelecting(null);
    setBottleCount('1');
    setArchiveNote('');
    setArchivedSuccess(null);
  }

  // Archive the chosen bottles, dated today, with the note as their Archive Note
  // (the wine's own Cellar Note is left alone).
  async function handleArchiveWine() {
    if (!selecting || !session?.user.id) return;
    const count = Math.max(1, parseInt(bottleCount, 10) || 0);
    const wine = selecting.wine;
    if (count > wine.quantity) {
      showAlert({ title: 'Not enough bottles', body: `You only have ${wine.quantity} ${wine.quantity === 1 ? 'bottle' : 'bottles'} of this wine in your cellar.` });
      return;
    }
    setArchiving(true);
    try {
      const { archived } = await archiveBottles(wine.id, count, todayYmd(), { note: archiveNote.trim() || undefined });
      if (archived === 0) throw new Error('This wine is no longer in your cellar. Go back and try again.');
      setArchivedSuccess({ count: archived, recName: selecting.recName });
    } catch (err) {
      showAlert({ title: 'Could not archive', body: err instanceof Error ? err.message : 'Please try again.' });
    } finally {
      invalidateCellarViews(qc);
      setArchiving(false);
    }
  }

  return (
    <ScrollView keyboardShouldPersistTaps="handled" style={styles.container} contentContainerStyle={{ paddingBottom: 80 }}>
      <TouchableOpacity onPress={handleBack} style={styles.backRow}>
        <Text accessibilityLabel="Back" style={[styles.backLink, { color: colors.gold, fontSize: 22 }]}>←</Text>
      </TouchableOpacity>

      <View ref={shareRef} collapsable={false} style={styles.shareArea}>
        {(stampDate || stampLocation) && (
          <View style={styles.stampRow}>
            {stampDate ? <Text style={styles.stampDate}>{stampDate}</Text> : null}
            {stampLocation ? <Text style={styles.stampLocation}>{stampLocation}</Text> : null}
          </View>
        )}

        <PairMasthead
          eyebrow="Wine Pairings"
          sub="Paired by Vinster"
          title={titleCase(dish)}
          meta={mode === 'cellar' ? 'Selected from Cellar' : 'Selected from Market'}
        />

        <View style={styles.section}>
          {mode === 'general' && <Text style={styles.sectionTitle}>Style Recommendations</Text>}
          {mode === 'cellar' && cellarResult && (
            <CellarResults recommendations={cellarResult} wines={wines} onSelect={openSelect} />
          )}
          {mode === 'general' && generalResult && (
            <GeneralResults results={generalResult} summary={generalSummary} currency={userCurrency} wines={wines} />
          )}
        </View>

        {shareUserNote ? (
          <View style={styles.shareNoteBlock}>
            <Text style={styles.shareNoteLabel}>Pairing Note</Text>
            <Text style={styles.shareNoteText}>{shareUserNote}</Text>
          </View>
        ) : null}
        <Text style={styles.shareFooter}>Paired with Vinster</Text>
      </View>

      <TouchableOpacity style={styles.shareButton} onPress={handleSharePage} disabled={sharing} activeOpacity={0.85}>
        <Text style={styles.shareButtonText}>{sharing ? 'Preparing…' : 'Share this pairing'}</Text>
      </TouchableOpacity>

      <Modal visible={selecting !== null} transparent animationType="fade" onRequestClose={closeSelect}>
        <KeyboardAvoidingView behavior="padding" style={styles.modalOverlay}>
          <View style={styles.modalSheet}>
            {selecting && archivedSuccess ? (
              <>
                <Text style={styles.successTick}>✓</Text>
                <Text style={styles.modalTitle}>This wine has been archived</Text>
                <Text style={styles.successCount}>
                  {archivedSuccess.count} {archivedSuccess.count === 1 ? 'bottle' : 'bottles'}
                </Text>
                <Text style={styles.modalBody}>
                  Your cellar and archive have been updated. You can edit this wine and add notes later from the archive.
                </Text>
                <TouchableOpacity style={styles.archiveBtn} onPress={closeSelect} activeOpacity={0.8}>
                  <Text style={styles.archiveBtnText}>Back to wine results</Text>
                </TouchableOpacity>
              </>
            ) : selecting ? (
              <>
                <Text style={styles.modalTitle}>{selecting.recName}</Text>
                <Text style={styles.modalBody}>
                  Archive this wine — you can edit it and add notes later.
                </Text>

                <Text style={styles.fieldLabel}>How many bottles?</Text>
                <TextInput
                  style={styles.input}
                  value={bottleCount}
                  onChangeText={setBottleCount}
                  keyboardType="number-pad" returnKeyType="done"
                  placeholder="1"
                  placeholderTextColor={colors.textMuted}
                  maxLength={3}
                />
                <Text style={styles.fieldHint}>
                  {selecting.wine.quantity} in cellar
                </Text>

                <Text style={styles.fieldLabel}>Archive Note</Text>
                <TextInput
                  style={[styles.input, styles.noteInput]}
                  value={archiveNote}
                  onChangeText={(t) => setArchiveNote(t.slice(0, ARCHIVE_NOTE_MAX))}
                  placeholder="e.g. Opened with Coq au Vin"
                  placeholderTextColor={colors.textMuted}
                  maxLength={ARCHIVE_NOTE_MAX}
                  multiline
                />
                <Text style={styles.fieldHint}>Saved to this wine's card in your archive.</Text>

                <TouchableOpacity
                  style={[styles.archiveBtn, archiving && styles.btnDisabled]}
                  onPress={handleArchiveWine}
                  disabled={archiving}
                  activeOpacity={0.8}
                >
                  <Text style={styles.archiveBtnText}>{archiving ? 'Archiving…' : 'Archive Wine'}</Text>
                </TouchableOpacity>

                <TouchableOpacity onPress={closeSelect} style={styles.cancelLink}>
                  <Text style={styles.cancelLinkText}>Cancel selection</Text>
                </TouchableOpacity>
              </>
            ) : null}
          </View>
        </KeyboardAvoidingView>
      </Modal>

    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  // Opaque wrapper so the captured PNG has the page's background (not
  // transparent) and includes the full results, not just the visible part.
  shareArea: { backgroundColor: colors.background },
  // The sharer's note — only in the captured image, while sharing.
  shareNoteBlock: { marginHorizontal: spacing.xl, marginTop: spacing.lg, borderTopWidth: 1, borderColor: colors.gold, paddingTop: spacing.md, gap: 6 },
  shareNoteLabel: { fontFamily: fonts.headingSemibold, fontSize: 14, color: colors.gold, textTransform: 'uppercase', letterSpacing: 2, textAlign: 'center' },
  shareNoteText: { fontFamily: fonts.headingRegular, fontSize: 18, lineHeight: 25, color: colors.text, textAlign: 'center' },
  shareFooter: { fontFamily: fonts.headingItalic, fontSize: 14, color: colors.gold, textAlign: 'center', marginTop: spacing.md, marginBottom: spacing.sm },
  shareButton: { borderWidth: 1, borderColor: colors.gold, borderRadius: 14, padding: spacing.md, alignItems: 'center', marginHorizontal: spacing.xl, marginTop: spacing.lg },
  shareButtonText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  backRow: { paddingHorizontal: spacing.xl, paddingTop: 56, paddingBottom: spacing.sm },
  backLink: { fontSize: 16, fontFamily: fonts.bodyRegular, color: colors.textMuted },
  stampRow: { alignItems: 'center', gap: 2, paddingHorizontal: spacing.xl, paddingBottom: spacing.sm },
  stampDate: { fontFamily: fonts.bodySemibold, fontSize: 13, color: colors.gold, textTransform: 'uppercase', letterSpacing: 1 },
  stampLocation: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.textMuted, textAlign: 'center' },

  cellarNone: { fontSize: 15, fontFamily: fonts.bodyItalic, color: colors.text, textAlign: 'center', marginTop: spacing.sm },
  cellarFound: { marginTop: spacing.sm },
  cellarFoundRow: { paddingVertical: spacing.sm, borderTopWidth: 1, borderTopColor: colors.border },
  cellarFoundName: { fontSize: 15, fontFamily: fonts.headingSemibold, color: colors.text },
  cellarFoundMeta: { fontSize: 13, fontFamily: fonts.bodyItalic, color: colors.gold, marginTop: 2 },
  cellarFoundMore: { fontSize: 13, fontFamily: fonts.bodyItalic, color: colors.text, textAlign: 'center', marginTop: spacing.xs },
  successTick: { fontFamily: fonts.headingBold, fontSize: 56, color: colors.gold, textAlign: 'center', marginBottom: spacing.sm },
  successCount: { fontFamily: fonts.headingBold, fontSize: 18, color: colors.gold, textAlign: 'center', marginTop: spacing.xs, marginBottom: spacing.sm },
  section: { padding: spacing.xl },
  sectionTitle: { fontSize: 20, fontFamily: fonts.headingBold, color: colors.text, marginBottom: spacing.md },
  summary: { fontSize: 15, fontFamily: fonts.bodyItalic, color: colors.textMuted, lineHeight: 20, marginBottom: spacing.md },
  card: { backgroundColor: colors.surface, borderRadius: 8, padding: spacing.md, marginBottom: spacing.md },
  // Matches the recipe-result headers (dishName): 22pt headingBold, but kept
  // left-aligned so the region/country subtitle sits neatly beneath.
  cardWine: { fontSize: 22, fontFamily: fonts.headingBold, color: colors.text },
  // From My Cellar cards: region in white, then a gold italic "View Wine
  // Intel" link to the wine's card (owner, 2026-12-07 — replaced the chevron).
  cardSubtitleWhite: { color: colors.text },
  intelLink: { alignSelf: 'flex-start', marginTop: spacing.xs },
  intelLinkText: { fontSize: 15, fontFamily: fonts.bodyItalic, color: colors.gold },
  // Gold-outline bubble buttons inside each cellar card (View in Your Cellar,
  // Select and Archive This Wine).
  cardBtn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, paddingHorizontal: spacing.md, alignItems: 'center', marginTop: spacing.sm },
  cardBtnSoon: { opacity: 0.4 },
  cardBtnText: { fontSize: 14, fontFamily: fonts.headingSemibold, color: colors.gold, letterSpacing: 0.3 },
  // Scaled up to sit proportionally beneath the larger wine header, and set in
  // the same face as the title (headingBold) rather than body italic.
  cardSubtitle: { fontSize: 16, fontFamily: fonts.headingBold, color: colors.gold, marginTop: 4 },
  cardBody: { fontSize: 14, fontFamily: fonts.bodyRegular, color: colors.textMuted, marginTop: spacing.sm, lineHeight: 20 },
  cardSection: { fontSize: 12, fontFamily: fonts.bodySemibold, color: colors.textMuted, textTransform: 'uppercase', letterSpacing: 0.5, marginBottom: spacing.xs },
  cardItem: { fontSize: 14, fontFamily: fonts.bodyRegular, color: colors.text, lineHeight: 20, marginBottom: 4 },
  bandRow: { flexDirection: 'row', alignItems: 'baseline', gap: spacing.sm, marginBottom: 6 },
  bandSymbol: { fontFamily: fonts.bodyBold, fontSize: 16, color: colors.gold, minWidth: 40, letterSpacing: 1 },
  bandRegion: { flex: 1, fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.text, lineHeight: 20 },
  modalOverlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'center', alignItems: 'center', paddingHorizontal: spacing.xl },
  modalSheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.border, padding: spacing.xl, width: '100%' },
  modalTitle: { fontFamily: fonts.headingBold, fontSize: 22, color: colors.text, textAlign: 'center', letterSpacing: 0.5, marginBottom: spacing.xs },
  modalBody: { fontFamily: fonts.bodyRegular, fontSize: 16, color: '#FFFFFF', textAlign: 'center', lineHeight: 22, marginBottom: spacing.lg },
  fieldLabel: { fontSize: 12, fontFamily: fonts.bodySemibold, color: colors.textMuted, textTransform: 'uppercase', letterSpacing: 0.5, marginBottom: 6 },
  input: { borderWidth: 1, borderColor: colors.border, borderRadius: 8, paddingHorizontal: spacing.md, paddingVertical: spacing.sm, fontSize: 16, fontFamily: fonts.bodySemibold, color: colors.text, backgroundColor: colors.surface },
  // Cellar Note input — regular weight, taller, top-aligned for the note text.
  noteInput: { fontFamily: fonts.bodyRegular, fontSize: 15, minHeight: 46, textAlignVertical: 'top', marginTop: 4 },
  fieldHint: { fontSize: 13, fontFamily: fonts.bodyItalic, color: colors.textMuted, marginTop: 4, marginBottom: spacing.lg, textAlign: 'right' },
  archiveBtn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, alignItems: 'center' },
  archiveBtnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  btnDisabled: { opacity: 0.6 },

  cancelLink: { alignItems: 'center', paddingVertical: spacing.md },
  cancelLinkText: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.textMuted, textDecorationLine: 'underline' },
});
