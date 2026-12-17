import { FindInMarketRow } from './FindInMarketRow';
import { useEffect, useState } from 'react';
import { router } from 'expo-router';
import { Modal, View, Text, TextInput, TouchableOpacity, StyleSheet, ScrollView, ActivityIndicator } from 'react-native';
import { KeyboardAvoidingView } from 'react-native-keyboard-controller';
import { formatCurrency } from '../constants/currency';
import { Ionicons } from '@expo/vector-icons';
import { LabelThumb } from './LabelThumb';
import { ShareSheet } from './ShareSheet';
import { AddPhotoThumb } from './AddPhotoThumb';
import { LabelPhotoViewer } from './LabelPhotoViewer';
import { WineIdentityHeader } from './WineIdentityHeader';
import { fetchVinsterReview } from '../api/label';
import { showAlert } from './AppAlert';
import { drinkingDateTime } from '../utils/cellarReview';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';
import type { UnifiedReview, UnifiedEntry } from '../utils/reviewModel';
import type { ShareStatus } from '../api/community';
import { GATHER_LOCKED, GATHER_LOCKED_OPACITY } from '../constants/features';

// The personal note is a short private aside. Existing longer notes (e.g. from
// an import) are kept whole; the cap only stops new text going past it.
const PERSONAL_NOTE_MAX = 50;

// The review detail view every wine review opens, whichever collection it's
// in. Layout: thumbnail + wine name, the stats band, "View Vinster's Note"
// (collapsed — Vinster's take, kept apart from the user's own review), then
// each entry newest first: date, score + drink window, where it was drunk, the
// review, and its own Edit / Delete.
function fmtDate(date: string | null): string {
  const t = drinkingDateTime(date);
  return t ? new Date(t).toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric' }) : '';
}

export function ReviewDetailModal({
  review, visible, onClose, onAddReview, onEditEntry, onDeleteEntry, thumbPath, onAddPhoto, onChangePhoto,
  cellarBottles = 0, archiveBottles = 0, onShare, onNoteGenerated, onSavePersonalNote, communityStatus, onCommunity, onViewIntel,
}: {
  review: UnifiedReview | null;
  visible: boolean;
  onClose: () => void;
  onAddReview: () => void;
  onEditEntry: (entry: UnifiedEntry) => void;
  onDeleteEntry: (entry: UnifiedEntry) => Promise<void>;
  thumbPath?: string | null;
  onAddPhoto?: () => void;
  // Long-press the thumbnail: the Label pop-up (change / find online / remove).
  onChangePhoto?: () => void;
  // Tap the wine name → "View Wine Intel": the caller opens the cellar wine card
  // when the wine is in the cellar, else a Wine Intel card (owner, 2026-12-11).
  onViewIntel?: () => void;
  cellarBottles?: number;
  archiveBottles?: number;
  onShare?: () => void;
  // Called once when Vinster's Note is generated on demand, so the caller can
  // persist it to the row and never regenerate it.
  onNoteGenerated?: (note: string) => void;
  // Save (or clear, with '') the personal note on a restaurant/other entry —
  // wired to the "Your Personal Note" popup below.
  onSavePersonalNote?: (entry: UnifiedEntry, note: string) => Promise<void> | void;
  // Vinster Community: whether an entry is shared ('none' = not yet; null =
  // nothing to share, no link), and what tapping the link does.
  communityStatus?: (entry: UnifiedEntry) => 'none' | ShareStatus | null;
  onCommunity?: (entry: UnifiedEntry) => void;
}) {
  // "View Vinster's Note" is collapsed by default; the sommelier note is fetched
  // on demand (like the results card) when it wasn't saved on the wine.
  const [noteOpen, setNoteOpen] = useState(false);
  const [fetchedNote, setFetchedNote] = useState<string | null>(null);
  const [noteLoading, setNoteLoading] = useState(false);
  // Vinster doesn't genuinely recognise this wine (server recognition gate) —
  // honest line instead of a note, and nothing persisted.
  const [noteUnknown, setNoteUnknown] = useState(false);
  const [viewerOpen, setViewerOpen] = useState(false);
  // "Your Personal Note" popup — which entry is open, the editable draft + saving.
  const [personalNoteEntry, setPersonalNoteEntry] = useState<UnifiedEntry | null>(null);
  const [personalNoteDraft, setPersonalNoteDraft] = useState('');
  const [personalNoteMax, setPersonalNoteMax] = useState(PERSONAL_NOTE_MAX);
  const [savingPersonalNote, setSavingPersonalNote] = useState(false);
  const [deletingEntryId, setDeletingEntryId] = useState<string | null>(null);
  // Share Review → the Share pop-up.
  const [shareSheetOpen, setShareSheetOpen] = useState(false);

  // A different review opened → reset the collapsible, its fetched note, and
  // the photo viewer (a sibling modal that would otherwise linger).
  const reviewKey = review?.key ?? null;
  useEffect(() => { setNoteOpen(false); setFetchedNote(null); setNoteUnknown(false); setNoteLoading(false); setViewerOpen(false); setPersonalNoteEntry(null); setShareSheetOpen(false); }, [reviewKey]);

  if (!review) return null;
  const { entries } = review; // newest first
  const intel = review.vinsterIntel;
  const savedNote = (intel.rationale ?? '').trim() || null;
  const displayNote = savedNote || fetchedNote;

  async function toggleNote() {
    const willOpen = !noteOpen;
    setNoteOpen(willOpen);
    if (!willOpen || savedNote || (fetchedNote && fetchedNote.length > 0) || noteUnknown || noteLoading) return;
    setNoteLoading(true);
    try {
      const note = await fetchVinsterReview({
        producer: review!.producer,
        wineName: review!.wineName,
        region: review!.region,
        grape: review!.grape,
        vintage: review!.vintage,
      });
      if (note && typeof note === 'object') { // WINE_UNKNOWN
        setNoteUnknown(true);
        return;
      }
      setFetchedNote(note ?? '');
      // Persist it so re-opening the card is instant and never regenerates.
      if (note) onNoteGenerated?.(note);
    } catch {
      // Offline / fetch failed: show the empty-note fallback (reopening retries)
      // rather than an unhandled rejection (owner bug sweep 2026-12-11).
      setFetchedNote('');
    } finally {
      setNoteLoading(false);
    }
  }

  function openPersonalNote(entry: UnifiedEntry) {
    const current = entry.personalNotes ?? '';
    setPersonalNoteDraft(current);
    setPersonalNoteMax(Math.max(PERSONAL_NOTE_MAX, current.length));
    setPersonalNoteEntry(entry);
  }
  async function savePersonalNote(next: string) {
    if (!personalNoteEntry) return;
    setSavingPersonalNote(true);
    try {
      await onSavePersonalNote?.(personalNoteEntry, next);
      setPersonalNoteEntry(null);
    } catch (err) {
      showAlert({ title: 'Could not save note', body: err instanceof Error ? err.message : 'Please try again.' });
    } finally {
      setSavingPersonalNote(false);
    }
  }

  function openTitleMenu() {
    const editImage = thumbPath ? onChangePhoto : onAddPhoto;
    showAlert({
      title: review!.title,
      buttons: [
        ...(onViewIntel ? [{ text: 'View Wine Intel', style: 'gold' as const, onPress: onViewIntel }] : []),
        ...(editImage ? [{ text: 'Edit Image', onPress: editImage }] : []),
        { text: 'Cancel', style: 'cancel' as const },
      ],
    });
  }

  function confirmDeleteEntry(entry: UnifiedEntry) {
    const when = fmtDate(entry.dateIso);
    showAlert({
      title: 'Delete this review?',
      body: `${review!.title}${when ? `\n${when}` : ''}\n\nThis removes this review only — any other reviews of this wine stay.`,
      buttons: [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Delete',
          style: 'destructive',
          onPress: async () => {
            setDeletingEntryId(entry.id);
            try {
              await onDeleteEntry(entry);
            } catch (err) {
              showAlert({ title: 'Could not delete', body: err instanceof Error ? err.message : 'Please try again.' });
            } finally {
              setDeletingEntryId(null);
            }
          },
        },
      ],
    });
  }

  return (
    <>
    <Modal visible={visible} animationType="slide" onRequestClose={onClose}>
      <View style={styles.container}>
        {/* Fixed header at the same height as Your Wine Reviews: back arrow,
            centred "Wine Review", a rule beneath — the card scrolls below it,
            never behind it (owner, 2026-12-16). */}
        <View style={styles.topBar}>
          <TouchableOpacity onPress={onClose} hitSlop={{ top: 12, bottom: 12, left: 12, right: 12 }} activeOpacity={0.7} style={styles.topSide}>
            <Text accessibilityLabel="Back" style={styles.backText}>←</Text>
          </TouchableOpacity>
          <Text style={styles.cardTypeLabel}>Wine Review</Text>
          <View style={styles.topSide} />
        </View>

        <ScrollView contentContainerStyle={styles.content}>
          {/* Header — thumbnail left, wine name right. Sits well clear of the
              back / Share controls above it. */}
          <View style={styles.headerRow}>
            {thumbPath ? (
              <TouchableOpacity onPress={() => setViewerOpen(true)} onLongPress={onChangePhoto} delayLongPress={350} activeOpacity={0.85}>
                <LabelThumb path={thumbPath} fallbackText={review.title} style={styles.headerThumb} radius={5} frame={0} />
              </TouchableOpacity>
            ) : (
              <AddPhotoThumb style={styles.headerThumb} radius={5} onPress={() => onAddPhoto?.()} />
            )}
            {/* Tap the wine name → View Wine Intel / Edit Image (owner, 2026-12-11). */}
            <TouchableOpacity style={styles.headerIdentity} onPress={openTitleMenu} activeOpacity={0.7} accessibilityRole="button" accessibilityLabel="Wine options">
              <WineIdentityHeader
                producer={review.producer}
                wineName={review.wineName}
                vintage={review.vintage}
                region={review.region}
                grape={review.grape}
                align="left"
                size="lg"
                numberOfLinesName={3}
              />
            </TouchableOpacity>
          </View>

          <View style={styles.rule} />
          <View style={styles.statsBand}>
            <Text style={styles.stats}>
              {review.count} {review.count === 1 ? 'Review' : 'Reviews'}
              {review.averageScore != null ? ` · ${review.averageScore} Average Score` : ''}
            </Text>
            <Text style={styles.statsSub}>
              {cellarBottles} {cellarBottles === 1 ? 'Bottle' : 'Bottles'} in Your Cellar
              {' · '}
              {archiveBottles} {archiveBottles === 1 ? 'Bottle' : 'Bottles'} in Your Archive
            </Text>
          </View>

          {/* Vinster's own take — collapsed, off by default, separate from the
              diner's OWN review below. Sommelier note fetched on demand. */}
          <TouchableOpacity style={[styles.vinsterToggleRow, styles.vinsterToggleCentered]} onPress={toggleNote} activeOpacity={0.7}>
            <Text style={styles.vinsterToggleText}>View Vinster's Note</Text>
            <Ionicons name={noteOpen ? 'chevron-up-outline' : 'chevron-down-outline'} size={16} color={colors.gold} />
          </TouchableOpacity>
          {noteOpen ? (
            <View style={styles.vinsterBlock}>
              {intel.criticScore != null ? (
                <Text style={styles.vinsterField}><Text style={styles.vinsterLabel}>Critic Score · </Text>{intel.criticScore} pts</Text>
              ) : null}
              {intel.vintageAssessment ? (
                <Text style={styles.vinsterField}><Text style={styles.vinsterLabel}>Vintage · </Text>{intel.vintageAssessment.label}. {intel.vintageAssessment.notes}</Text>
              ) : null}
              {intel.rarityAssessment ? (
                <Text style={styles.vinsterField}><Text style={styles.vinsterLabel}>Rarity · </Text>{intel.rarityAssessment.label}. {intel.rarityAssessment.notes}</Text>
              ) : null}
              {noteLoading ? (
                <View style={styles.noteLoadingRow}>
                  <ActivityIndicator color={colors.gold} />
                  <Text style={styles.noteLoadingText}>Pouring Vinster's Note…</Text>
                </View>
              ) : displayNote ? (
                <Text style={styles.vinsterField}><Text style={styles.vinsterLabel}>Sommelier's Note · </Text>{displayNote}</Text>
              ) : noteUnknown ? (
                <Text style={styles.noteRetry}>Vinster doesn't know this bottle well enough to describe it.</Text>
              ) : (
                <Text style={styles.noteRetry}>Vinster couldn't write this note just now — tap "View Vinster's Note" again to retry.</Text>
              )}
            </View>
          ) : null}

          <View style={styles.rule} />

          {entries.map((e) => {
            // The Location field ("Restaurant, home, other…") drives the single
            // origin line: "You had this wine at X". The date stands alone.
            const place = (e.location ?? '').trim();
            const drink = (e.drinkingWindow ?? '').trim();
            const deleting = deletingEntryId === e.id;
            return (
              <View key={e.id} style={styles.entry}>
                <View style={styles.metaRow}>
                  <Text style={styles.stamp}>{fmtDate(e.dateIso) || 'Undated'}</Text>
                  {/* Edit only — a review is deleted from its Edit screen
                      ("Delete this review"; owner, 2026-12-16). */}
                  <View style={styles.entryActions}>
                    <TouchableOpacity onPress={() => onEditEntry(e)} disabled={deleting} hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }}>
                      <Text style={styles.editLink}>{deleting ? 'Deleting…' : 'Edit'}</Text>
                    </TouchableOpacity>
                  </View>
                </View>
                {(e.favourite || e.score != null) ? (
                  <View style={styles.scoreRow}>
                    {e.favourite ? <Text style={styles.star}>★</Text> : null}
                    {e.score != null ? <Text style={styles.score}>{e.score} / 100</Text> : null}
                  </View>
                ) : null}

                {place ? (() => {
                  // A review saved from a restaurant visit links to that
                  // restaurant's review (same target as the wine cards' "View").
                  const sessionId = e.ref.kind === 'chosen' ? e.ref.row.scan_session_id : null;
                  return (
                    <View style={styles.originRow}>
                      <Text style={styles.originLine}>You had this wine at {place}</Text>
                      {sessionId ? (
                        <TouchableOpacity
                          onPress={() => { onClose(); setTimeout(() => router.push(`/restaurants/reviews?openSession=${sessionId}` as any), 350); }}
                          activeOpacity={0.7}
                          hitSlop={{ top: 6, bottom: 6, left: 6, right: 6 }}
                        >
                          <Text style={styles.originLink}>Open Restaurant Review</Text>
                        </TouchableOpacity>
                      ) : null}
                    </View>
                  );
                })() : null}

                {(e.note ?? '').trim() ? (
                  <Text style={styles.sectionBody}>{e.note}</Text>
                ) : null}

                {/* Drinking window and price paid: one gold line under the review (owner, 2026-12-16). */}
                {drink || e.pricePaid != null ? (
                  <Text style={styles.drinkLine}>
                    {[drink ? `Drink: ${drink}` : null,
                      e.pricePaid != null ? `Paid ${formatCurrency(Number(e.pricePaid), e.priceCurrency ?? 'GBP', { decimals: 0 })}` : null,
                    ].filter(Boolean).join('  ·  ')}
                  </Text>
                ) : null}

                {/* Personal note: a private note surfaced only as a gold link.
                    Cellar entries keep theirs as the wine card's private note, so
                    only restaurant/other entries show it here. */}
                {e.ref.kind === 'chosen' && (e.personalNotes ?? '').trim() && onSavePersonalNote ? (
                  <TouchableOpacity onPress={() => openPersonalNote(e)} activeOpacity={0.7} hitSlop={{ top: 6, bottom: 6, left: 6, right: 6 }}>
                    <Text style={styles.personalNoteLink}>Your Personal Note</Text>
                  </TouchableOpacity>
                ) : null}

                {(() => {
                  // A tasting already on the Community shows where it stands
                  // (tap to manage it); sharing a new one is from Share Review.
                  const status = onCommunity && communityStatus ? communityStatus(e) : null;
                  if (!status || status === 'none') return null;
                  const label = status === 'visible' ? '✓ Shared to Community'
                    : status === 'removed' ? 'Removed from Community'
                    : 'Waiting for Vinster’s check';
                  return (
                    <TouchableOpacity
                      onPress={() => onCommunity!(e)}
                      disabled={GATHER_LOCKED}
                      style={GATHER_LOCKED ? { opacity: GATHER_LOCKED_OPACITY } : undefined}
                      activeOpacity={0.7}
                      hitSlop={{ top: 6, bottom: 6, left: 6, right: 6 }}
                    >
                      <Text style={styles.communityLink}>{label}</Text>
                    </TouchableOpacity>
                  );
                })()}

                <View style={styles.rule} />
              </View>
            );
          })}

          {/* Share Review — a full-width gold button at the foot of the card. */}
          {onShare || onCommunity ? (
            <TouchableOpacity style={styles.exportBtn} onPress={() => setShareSheetOpen(true)} activeOpacity={0.85}>
              <Text style={styles.exportBtnText}>Share Review</Text>
            </TouchableOpacity>
          ) : null}
          {/* + Add Review — white, under Share Review (moved from the top right; owner, 2026-12-16). */}
          <TouchableOpacity style={styles.addReviewBtn} onPress={onAddReview} activeOpacity={0.85}>
            <Text style={styles.addReviewText}>+ Add Review</Text>
          </TouchableOpacity>
          {/* Buy it again (owner, 2026-12-17). */}
          <FindInMarketRow producer={review.producer} wineName={review.wineName} vintage={review.vintage} region={review.region} source="wine-card" style={{ alignSelf: 'stretch', marginTop: spacing.md }} />
          {(() => {
            // Share Review → Share to Community (the newest tasting) and
            // Share externally (the share card).
            const latest = entries[0];
            const st = latest && onCommunity && communityStatus ? communityStatus(latest) : null;
            const when = latest?.dateIso ? new Date(drinkingDateTime(latest.dateIso)).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' }) : null;
            return (
              <ShareSheet
                visible={shareSheetOpen}
                heading="Your Wine Review"
                name={review.title}
                detail={[when, latest?.location].filter(Boolean).join(' · ') || null}
                community={st && latest ? {
                  label: st === 'none' ? 'Share to Community' : st === 'visible' ? '✓ Shared to Community' : st === 'removed' ? 'Removed from Community' : 'Waiting for Vinster’s Check',
                  onPress: () => onCommunity!(latest),
                } : null}
                onShareExternally={() => onShare?.()}
                onClose={() => setShareSheetOpen(false)}
              />
            );
          })()}
        </ScrollView>
      </View>
    </Modal>
    {/* Full-screen zoomable viewer — a SIBLING of the card Modal, not nested:
        a <Modal> nested inside another <Modal> fails to present on Android, so
        tapping the thumbnail did nothing. As a sibling it stacks on top. */}
    <LabelPhotoViewer
      visible={viewerOpen}
      path={thumbPath}
      fallbackText={review.title}
      onClose={() => setViewerOpen(false)}
    />
    {/* "Your Personal Note" popup — view / edit / delete the private note. */}
    <Modal visible={personalNoteEntry !== null} transparent animationType="fade" onRequestClose={() => setPersonalNoteEntry(null)}>
      <KeyboardAvoidingView behavior="padding" style={styles.pnOverlay}>
        <View style={styles.pnSheet}>
          <TouchableOpacity style={styles.pnClose} onPress={() => setPersonalNoteEntry(null)} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }} accessibilityLabel="Close" activeOpacity={0.7}>
            <Text style={styles.pnCloseText}>✕</Text>
          </TouchableOpacity>
          <Text style={styles.pnTitle}>Your Personal Note</Text>
          <Text style={styles.pnSubtitle} numberOfLines={2}>{review.title}</Text>
          <TextInput
            style={styles.pnInput}
            value={personalNoteDraft}
            onChangeText={(t) => setPersonalNoteDraft(t.slice(0, personalNoteMax))}
            placeholder={`A short private note — max ${PERSONAL_NOTE_MAX} characters.`}
            placeholderTextColor={colors.textMuted}
            maxLength={personalNoteMax}
            multiline
            textAlignVertical="top"
            autoFocus
          />
          <Text style={styles.pnCount}>{personalNoteDraft.length}/{PERSONAL_NOTE_MAX}</Text>
          <TouchableOpacity style={[styles.pnSaveBtn, savingPersonalNote && { opacity: 0.5 }]} onPress={() => void savePersonalNote(personalNoteDraft)} disabled={savingPersonalNote} activeOpacity={0.85}>
            <Text style={styles.pnSaveText}>{savingPersonalNote ? 'Saving…' : 'Save'}</Text>
          </TouchableOpacity>
          <TouchableOpacity style={styles.pnDeleteBtn} onPress={() => void savePersonalNote('')} disabled={savingPersonalNote} activeOpacity={0.7}>
            <Text style={styles.pnDeleteText}>Delete Note</Text>
          </TouchableOpacity>
        </View>
      </KeyboardAvoidingView>
    </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  topBar: { paddingTop: 70, paddingHorizontal: spacing.xl, paddingBottom: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border, flexDirection: 'row', alignItems: 'center', backgroundColor: colors.background },
  topSide: { width: 40 },
  backText: { fontFamily: fonts.bodyRegular, fontSize: 22, color: colors.gold },

  // Foot-of-card Share Review — gold outline + gold font only (no fill), sized to match
  // the Cellar tab buttons (paddingVertical sm / paddingHorizontal md, 14pt).
  exportBtn: { marginTop: spacing.lg, borderWidth: 1, borderColor: colors.gold, borderRadius: 14, paddingVertical: spacing.sm, paddingHorizontal: spacing.md, alignItems: 'center' },
  exportBtnText: { fontFamily: fonts.headingSemibold, fontSize: 14, color: colors.gold, letterSpacing: 0.3 },
  // + Add Review under Share Review: same size, white outline and font.
  addReviewBtn: { marginTop: spacing.md, borderWidth: 1, borderColor: '#FFFFFF', borderRadius: 14, paddingVertical: spacing.sm, paddingHorizontal: spacing.md, alignItems: 'center' },
  addReviewText: { fontFamily: fonts.headingSemibold, fontSize: 14, color: '#FFFFFF', letterSpacing: 0.3 },
  // Centred gold card-type chip — same face/size/spacing as the Cellar card's.
  // Sits BELOW the top controls (back / +Add Review) rather than level
  // with them, so the card's title and everything under it clear the header.
  cardTypeLabel: { flex: 1, textAlign: 'center', fontFamily: fonts.headingBold, fontSize: 16, color: colors.gold, textTransform: 'uppercase', letterSpacing: 1 },
  // Extra top padding drops the header clear of the back / Share controls.
  content: { padding: spacing.xl, paddingTop: spacing.lg, paddingBottom: 60 },

  headerRow: { flexDirection: 'row', alignItems: 'flex-start', gap: spacing.md, marginBottom: spacing.md },
  // Larger label thumbnail next to the wine name — tap to enlarge full-screen.
  headerThumb: { width: 96, height: 128 },
  headerIdentity: { flex: 1 },

  rule: { height: StyleSheet.hairlineWidth, backgroundColor: colors.borderLight },
  // Stats band + Vinster's Note are centred, matching the request.
  statsBand: { paddingVertical: spacing.sm, gap: 3, alignItems: 'center' },
  // Same size as the review dates (stamp, 17pt; owner, 2026-12-16).
  stats: { fontFamily: fonts.bodySemibold, fontSize: 17, color: colors.gold, textAlign: 'center' },
  statsSub: { fontFamily: fonts.bodySemibold, fontSize: 13, color: colors.gold, textAlign: 'center' },

  // View Vinster's Note — collapsible, sits between the stats band and the rule.
  vinsterToggleRow: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm, paddingVertical: spacing.sm },
  vinsterToggleCentered: { justifyContent: 'center' },
  vinsterToggleText: { fontFamily: fonts.headingSemibold, fontSize: 13, color: '#FFFFFF', textTransform: 'uppercase', letterSpacing: 1.2 },
  vinsterBlock: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, padding: spacing.md, gap: spacing.sm, backgroundColor: 'rgba(212,176,96,0.06)', marginBottom: spacing.sm },
  vinsterLabel: { fontFamily: fonts.bodyBold, color: colors.gold },
  vinsterField: { fontFamily: fonts.bodyRegular, fontSize: 15, color: colors.text, lineHeight: 21 },
  noteLoadingRow: { flexDirection: 'row', alignItems: 'center', gap: spacing.sm },
  noteLoadingText: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted },
  noteRetry: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted, lineHeight: 20 },

  entry: { paddingTop: spacing.md },
  metaRow: { flexDirection: 'row', alignItems: 'baseline', justifyContent: 'space-between' },
  // Larger date · location stamp; concise origin line beneath it in white, smaller.
  stamp: { fontFamily: fonts.bodySemibold, fontSize: 17, color: colors.text, flex: 1 },
  originLine: { fontFamily: fonts.bodyRegular, fontSize: 13, color: colors.gold, marginTop: spacing.sm },
  // The origin line with its "Open Restaurant Review" link beside it (wraps on narrow screens).
  originRow: { flexDirection: 'row', flexWrap: 'wrap', alignItems: 'baseline', columnGap: spacing.sm },
  originLink: { fontFamily: fonts.headingSemibold, fontSize: 13, color: colors.gold, textDecorationLine: 'underline', marginTop: spacing.sm },
  entryActions: { flexDirection: 'row', gap: spacing.md },
  editLink: { fontFamily: fonts.headingSemibold, fontSize: 14, color: colors.gold, textDecorationLine: 'underline' },
  deleteLink: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.textMuted, textDecorationLine: 'underline' },

  scoreRow: { flexDirection: 'row', alignItems: 'baseline', gap: 10, marginTop: 8, marginBottom: spacing.sm },
  star: { fontSize: 18, color: colors.gold },
  score: { fontFamily: fonts.bodyBold, fontSize: 18, color: '#FFFFFF' },
  drinkLine: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.gold, marginTop: spacing.sm },

  sectionBody: { fontFamily: fonts.bodyRegular, fontSize: 16, color: colors.text, lineHeight: 24 },

  // Yellow link that opens the private-note popup, below the review copy.
  personalNoteLink: { fontFamily: fonts.headingSemibold, fontSize: 14, color: colors.gold, textDecorationLine: 'underline', marginTop: spacing.sm, marginBottom: spacing.xs },
  communityLink: { marginTop: spacing.sm, fontSize: 14, fontFamily: fonts.bodyItalic, color: colors.gold },

  // "Your Personal Note" popup.
  pnOverlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'center', alignItems: 'center', paddingHorizontal: spacing.xl },
  pnSheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.gold, padding: spacing.xl, width: '100%', maxWidth: 460 },
  pnClose: { position: 'absolute', top: spacing.md, right: spacing.md, zIndex: 2, padding: 4 },
  pnCloseText: { fontFamily: fonts.bodyRegular, fontSize: 20, color: colors.text },
  pnTitle: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, letterSpacing: 0.4, marginBottom: 2, paddingRight: spacing.lg },
  pnSubtitle: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.gold, marginBottom: spacing.md },
  pnInput: { borderWidth: 1, borderColor: colors.border, borderRadius: 10, padding: spacing.md, minHeight: 64, fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, backgroundColor: colors.surface },
  pnCount: { fontFamily: fonts.bodyRegular, fontSize: 12, color: colors.textMuted, textAlign: 'right', marginTop: 4 },
  pnSaveBtn: { marginTop: spacing.md, borderWidth: 1, borderColor: colors.gold, borderRadius: 10, paddingVertical: spacing.sm, alignItems: 'center', backgroundColor: 'rgba(224,184,74,0.12)' },
  pnSaveText: { fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.gold },
  pnDeleteBtn: { marginTop: spacing.sm, paddingVertical: spacing.sm, alignItems: 'center' },
  pnDeleteText: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.textMuted, textDecorationLine: 'underline' },
});
