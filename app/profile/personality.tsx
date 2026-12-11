import { useEffect, useRef, useState } from 'react';
import { View, Text, ScrollView, TouchableOpacity, StyleSheet, ActivityIndicator, Share } from 'react-native';
import { showAlert } from '../../src/components/AppAlert';
import { router, useLocalSearchParams } from 'expo-router';
import { useQueryClient } from '@tanstack/react-query';
import { useKeepAwake } from 'expo-keep-awake';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { captureRef } from 'react-native-view-shot';
import * as Sharing from 'expo-sharing';
import { shareResult, sharerNameFrom, vinsterSharedLead } from '../../src/utils/shareCard';
import { askShareNote, afterNoteRedraw } from '../../src/services/shareNote';
import { useAuth } from '../../src/hooks/useAuth';
import { usePreferences } from '../../src/hooks/usePreferences';
import { useCellar } from '../../src/hooks/useCellar';
import { useChosenWines } from '../../src/hooks/useChosenWines';
import { useScanHistory } from '../../src/hooks/useScanHistory';
import { useChefLabelHistory, useChefPairingHistory } from '../../src/hooks/useChefHistory';
import { evaluatePersonalityReadiness, personalityEngagement, PERSONALITY_REFRESH } from '../../src/utils/personalityReadiness';
import { generatePersonality } from '../../src/api/label';
import { supabase } from '../../src/api/supabase';
import { splitPersonality, personalityBlurb } from '../../src/utils/personalityText';
import { PersonalityShareCard } from '../../src/components/PersonalityShareCard';
import { useCommunityMember } from '../../src/hooks/useCommunityMember';
import { isMember, joinCommunity } from '../../src/api/community';
import { withMembership } from '../../src/services/communityShare';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';
import { ShareSheet } from '../../src/components/ShareSheet';
import { GATHER_LOCKED, GATHER_LOCKED_OPACITY } from '../../src/constants/features';

type Category = 'wine' | 'recipe' | 'alter-ego';

// The cached "now" columns on profiles for each category.
function textColFor(cat: Category) {
  return cat === 'wine' ? 'last_wine_personality' : cat === 'recipe' ? 'last_recipe_personality' : 'last_alter_ego_personality';
}

// Personality updates aren't user-triggered any more — the app surfaces a
// fresh sketch only when Vinster decides the user has engaged enough to
// have meaningfully evolved. The previous "I've evolved, Update my sketch"
// button (and its threshold + "Not yet" modal) were removed to prevent
// users from regenerating on demand.

export default function PersonalityScreen() {
  useKeepAwake();
  const { category, sketchId } = useLocalSearchParams<{ category: string; sketchId?: string }>();
  const cat: Category = category === 'recipe' ? 'recipe' : category === 'alter-ego' ? 'alter-ego' : 'wine';
  const { session } = useAuth();
  const { preferences } = usePreferences();
  const community = useCommunityMember();
  const { wines, isLoading: cellarLoading } = useCellar();
  const { chosenWines, isLoading: chosenLoading } = useChosenWines();
  const { archive, archiveLoading } = useScanHistory();
  const { sessions: chefLabelSessions, isLoading: labelLoading } = useChefLabelHistory();
  const { sessions: chefPairingSessions, isLoading: pairingLoading } = useChefPairingHistory();
  const qc = useQueryClient();
  // Whether the activity that feeds the readiness gate is still loading. Until
  // it settles the counts read as zero, so hasEnoughData is transiently false —
  // gating the "not enough data" message on this stops the screen from telling
  // a ready user we don't have enough (the "offered then denied" bug).
  const activityLoading = cellarLoading || chosenLoading || archiveLoading || labelLoading || pairingLoading;

  // Gate the auto-generate behind the SHARED readiness bar (personalityReadiness)
  // so first-time users don't get a sketch invented from a first-session burst.
  // It requires volume + variety + activity spread across multiple days.
  const { wineReady, foodieReady } = evaluatePersonalityReadiness({
    wines: wines ?? [],
    chosenWines: chosenWines ?? [],
    archive: archive ?? [],
    chefLabelSessions: chefLabelSessions ?? [],
    chefPairingSessions: chefPairingSessions ?? [],
  });
  const hasEnoughData = cat === 'wine' ? wineReady : cat === 'recipe' ? foodieReady : (wineReady || foodieReady);

  const [text, setText] = useState<string | null>(null);
  const [lastGeneratedAt, setLastGeneratedAt] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  // Vinster judged there isn't enough genuine signal yet to draw an authentic
  // sketch (its server-side sufficiency gate) — hold the milestone.
  const [notReady, setNotReady] = useState(false);
  const shareCardRef = useRef<View>(null);
  // In-flight guard: a second tap while the share sheet is opening would
  // capture and share twice.
  const sharingRef = useRef(false);

  // When the user has the current sketch on screen, mark it acknowledged
  // so the "your personality is ready" popup on the home screen stops
  // firing for this version. A future regeneration will advance
  // lastGeneratedAt past the stored ack and the popup will return.
  useEffect(() => {
    if (text && lastGeneratedAt) {
      AsyncStorage.setItem(`vinster_personality_acked_${cat}`, lastGeneratedAt).catch(() => {});
    }
  }, [text, lastGeneratedAt, cat]);

  // Hydrate: a specific archived sketch when opened from the carousel
  // (?sketchId=…), otherwise the cached "now" sketch for this category.
  const [hydrated, setHydrated] = useState(false);
  useEffect(() => {
    if (!session?.user.id) return;
    if (sketchId) {
      supabase
        .from('personality_sketches')
        .select('text, created_at')
        .eq('id', sketchId)
        .single()
        .then(({ data }) => {
          if (data) { setText((data as any).text); setLastGeneratedAt((data as any).created_at); }
          setHydrated(true);
        });
      return;
    }
    const textColumn = textColFor(cat);
    const tsColumn = `${textColumn}_at`;
    supabase
      .from('profiles')
      .select(`${textColumn}, ${tsColumn}`)
      .eq('user_id', session.user.id)
      .single()
      .then(({ data }) => {
        if (data) {
          if ((data as any)[textColumn]) setText((data as any)[textColumn]);
          if ((data as any)[tsColumn]) setLastGeneratedAt((data as any)[tsColumn]);
        }
        setHydrated(true);
      });
  }, [session?.user.id, cat, sketchId]);

  // Auto-generate on first visit if there's no cached text yet AND the user
  // has met the minimum activity bar — otherwise we'd invent a sketch from
  // thin air on someone's first session.
  useEffect(() => {
    if (hydrated && !sketchId && !text && !loading && !error && !notReady && hasEnoughData) {
      generate();
    }
  }, [hydrated, hasEnoughData]);

  async function generate() {
    if (!session?.user.id) return;
    setLoading(true);
    setError(null);
    setNotReady(false);
    try {
      const wantsWine = cat === 'wine' || cat === 'alter-ego';
      const wantsFood = cat === 'recipe' || cat === 'alter-ego';
      // Reviewed wines carry the richest signal — the user's own score + tasting
      // note (their voice). Send those so the sketch reflects their palate and
      // opinions, not just which labels they own. Reviewed picks lead, so a big
      // imported review history shapes the sketch even with an empty cellar.
      const reviewed = (chosenWines ?? [])
        .filter((w) => w.user_score != null || (w.tasting_note && w.tasting_note.trim()))
        .map((w) => ({
          producer: w.producer, wine_name: w.wine_name,
          vintage: w.vintage != null ? String(w.vintage) : null, region: w.region,
          score: w.user_score ?? null,
          note: w.tasting_note ? String(w.tasting_note).slice(0, 160) : null,
        }));
      const wineData = wantsWine
        ? [
            ...reviewed,
            ...(wines ?? []).map((w) => ({ producer: w.producer, wine_name: w.wine_name, vintage: w.vintage, region: w.region, score: null, note: null })),
          ].slice(0, 30)
        : undefined;
      // Foodie personality folds in restaurant dining history, saved
      // recipes (each pairing as its own entry, with the session's
      // favourite/star carried through), and any free-form pairing
      // searches. Together this gives Vinster a picture of where they
      // eat, what they cook, and what they treasure.
      const restaurantData = wantsFood
        ? archive
            .filter((a) => (a.restaurantName && a.restaurantName.trim()) || a.ratingOverall != null || a.ratingFood != null)
            .slice(0, 25)
            .map((a) => ({
              name: a.restaurantName,
              city: a.city,
              food: a.ratingFood,
              service: a.ratingService,
              wineList: a.ratingWineList,
              overall: a.ratingOverall,
              note: a.restaurantNote,
            }))
        : undefined;
      const recipeData = wantsFood
        ? (chefLabelSessions ?? [])
            .flatMap((s) => (s.pairings ?? []).map((p) => ({
              dishName: p.dishName,
              chefInspiration: p.chefInspiration ?? null,
              pairingNotes: p.pairingNotes ?? null,
              isFavourite: !!s.is_starred,
            })))
            .slice(0, 25)
        : undefined;
      const result = await generatePersonality(cat, {
        preferences: preferences as unknown as Record<string, unknown>,
        wines: wineData,
        restaurants: restaurantData,
        recipes: recipeData,
      });
      // Server-side sufficiency gate: Vinster declined to sketch from thin
      // signal. Don't persist anything (no last_*_personality, no archive row,
      // so the "your sketch is ready" popup never fires) — just hold.
      if (result.ready === false || !result.text) {
        setNotReady(true);
        return;
      }
      setText(result.text);
      const now = new Date().toISOString();
      setLastGeneratedAt(now);
      const textColumn = textColFor(cat);
      const tsColumn = `${textColumn}_at`;
      // These two writes are logged but deliberately NOT thrown. The sketch
      // has already been generated and shown to the user via setText above,
      // so throwing here would land in the catch and replace a perfectly good
      // result with "Could not generate personality" — a false error.
      //
      // The cost of a silent failure is real but bounded: nothing is cached,
      // so the hydrate effect finds no text and the auto-generate effect pays
      // for a fresh Claude call on the next visit. Logging makes that
      // diagnosable, which is the part that was missing.
      const { error: cacheError } = await supabase.from('profiles').upsert({
        user_id: session.user.id,
        [textColumn]: result.text,
        [tsColumn]: now,
      });
      if (cacheError) {
        console.error('[personality] failed to cache sketch; will regenerate next visit:', cacheError);
      }

      // Append to the personality archive so the user can scroll back
      // through every sketch Vinster has ever drawn for them.
      const { error: archiveError } = await supabase.from('personality_sketches').insert({
        user_id: session.user.id,
        category: cat as any, // 'alter-ego' is valid post-migration 095; generated types lag
        text: result.text,
      });
      if (archiveError) {
        console.error('[personality] failed to append sketch to archive:', archiveError);
      } else {
        // Refresh the You carousel AND the Home tile, which reads its own
        // ['latest-alter-ego-sketch'] query (owner bug sweep 2026-12-11).
        qc.invalidateQueries({ queryKey: ['alter-ego-sketches'] });
        qc.invalidateQueries({ queryKey: ['latest-alter-ego-sketch'] });
      }

      // Snapshot the engagement score at generation time, so growth since this
      // sketch can be measured later.
      try {
        const eng = personalityEngagement({
          wines: wines ?? [], chosenWines: chosenWines ?? [], archive: archive ?? [],
          chefLabelSessions: chefLabelSessions ?? [], chefPairingSessions: chefPairingSessions ?? [],
        });
        const score = cat === 'recipe' ? eng.foodie : eng.wine;
        await AsyncStorage.setItem(`vinster_personality_snap_${cat}_${session.user.id}`, JSON.stringify({ score, at: now }));
      } catch { /* best-effort */ }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Could not generate personality.');
    } finally {
      setLoading(false);
    }
  }

  // Share → the Share pop-up (Share externally / Cancel).
  const [shareSheetOpen, setShareSheetOpen] = useState(false);
  // The sharer's optional note on the share card.
  const [shareUserNote, setShareUserNote] = useState<string | null>(null);
  async function handleShare() {
    if (!text || sharingRef.current) return;
    const { title, body } = splitPersonality(text);
    const userNote = await askShareNote({ title: 'Note', name: title || 'Your Vinster Alter-Ego' });
    if (userNote === undefined) return;
    setShareUserNote(userNote);
    await afterNoteRedraw();
    sharingRef.current = true;
    const heading = cat === 'wine' ? 'My Wine Personality, by Vinster' : cat === 'recipe' ? 'My Foodie Personality, by Vinster' : 'My Vinster Alter-Ego';
    const caption = [heading, title ? `\n${title}` : ''].filter(Boolean).join('\n');

    try {
      // Capture the off-screen branded card as a PNG and hand it to the
      // native share sheet. Falls back to text-only share if capture fails
      // or if expo-sharing isn't available on this device.
      if (shareCardRef.current) {
        // No fixed width/height — capture the card at its natural size so
        // the whole sketch is shared, however long it runs.
        const uri = await captureRef(shareCardRef, {
          format: 'png',
          quality: 1,
          result: 'tmpfile',
        });
        if (await Sharing.isAvailableAsync()) {
          await shareResult(uri, { sharerName: sharerNameFrom(session), message: vinsterSharedLead(sharerNameFrom(session), cat === 'alter-ego' ? 'their vinous alter-ego' : 'their wine personality') });
          return;
        }
      }
      await Share.share({ message: `${caption}\n\n${body}`, title: heading });
    } catch (err) {
      showAlert({ title: 'Could not share', body: err instanceof Error ? err.message : 'Please try again.' });
    } finally {
      sharingRef.current = false;
    }
  }

  // Show or hide the Alter-Ego on the user's Community profile. The server
  // copies the sketch Vinster wrote, so it's always this current one.
  const onProfile = !!community.member?.alter_ego_personality;
  function toggleOnProfile() {
    const m = community.member;
    if (!isMember(m)) { withMembership(m, () => {}); return; }
    const update = async () => {
      try {
        await joinCommunity({ username: m!.username, discoverableByEmail: m!.discoverable_by_email, showPersonality: !onProfile });
        community.refreshMember();
      } catch (err) {
        showAlert({ title: 'Could Not Update', body: err instanceof Error ? err.message : 'Please try again.' });
      }
    };
    if (!onProfile) { void update(); return; }
    showAlert({
      title: 'Remove From Your Profile',
      body: 'Your Alter-Ego will no longer show on your Community profile.',
      buttons: [{ text: 'Remove', style: 'destructive', onPress: () => void update() }, { text: 'Cancel', style: 'cancel' }],
    });
  }

  return (
    <View style={styles.container}>
      <ScrollView contentContainerStyle={{ paddingBottom: 80 }}>
        <View style={styles.topRow}>
          <TouchableOpacity onPress={() => router.back()} style={styles.backRow}>
            <Text accessibilityLabel="Back" style={[styles.backText, { color: colors.gold, fontSize: 22 }]}>←</Text>
          </TouchableOpacity>
          {text ? (
            <View style={styles.topRightStack}>
              <ShareSheet visible={shareSheetOpen} heading={cat === 'wine' ? 'Your Wine Personality' : cat === 'recipe' ? 'Your Foodie Personality' : 'Your Vinster Alter-Ego'} name={null} detail={null} onShareExternally={() => void handleShare()} onClose={() => setShareSheetOpen(false)} />
              <TouchableOpacity onPress={() => setShareSheetOpen(true)} style={styles.shareBtn} activeOpacity={0.7}>
                <Text style={styles.shareText}>+ Share</Text>
              </TouchableOpacity>
              {/* The current Alter-Ego is what a Community profile shows. */}
              {community.enabled && cat === 'alter-ego' && !sketchId ? (
                <TouchableOpacity onPress={toggleOnProfile} style={[styles.postLinkBtn, GATHER_LOCKED && { opacity: GATHER_LOCKED_OPACITY }]} disabled={GATHER_LOCKED} activeOpacity={0.7}>
                  <Text style={styles.postLinkText}>{onProfile ? '✓ on your Community profile' : 'show on my Community profile'}</Text>
                </TouchableOpacity>
              ) : null}
            </View>
          ) : null}
        </View>

        <View style={styles.intro}>
          <Text style={styles.heading}>{
            cat === 'wine' ? 'Your Wine Personality' : cat === 'recipe' ? 'Your Foodie Personality' : 'Your Vinster Alter-Ego'
          }</Text>
          <Text style={styles.subheading}>{personalityBlurb(cat)}</Text>
        </View>

        {loading || (!text && !error && !notReady && (!hydrated || activityLoading)) ? (
          <View style={styles.center}>
            <ActivityIndicator color={colors.gold} />
            <Text style={styles.loadingText}>
              {loading ? 'Vinster is sketching your personality…' : 'Gathering your activity…'}
            </Text>
          </View>
        ) : error ? (
          <View style={styles.center}>
            <Text style={styles.errorTitle}>Couldn't generate</Text>
            <Text style={styles.errorBody}>{error}</Text>
            <TouchableOpacity style={styles.retryBtn} onPress={generate}>
              <Text style={styles.retryBtnText}>Try again</Text>
            </TouchableOpacity>
          </View>
        ) : notReady ? (
          <View style={styles.center}>
            <Text style={styles.errorTitle}>Vinster's still getting to know you</Text>
            <Text style={styles.errorBody}>
              {cat === 'wine'
                ? "There isn't quite a clear enough pattern yet to sketch you honestly. Keep adding and reviewing wines — a real personality is worth the wait."
                : cat === 'recipe'
                  ? "There isn't quite a clear enough pattern yet to sketch you honestly. Review a few restaurants and save some recipes you love — a real personality is worth the wait."
                  : "There isn't quite a clear enough pattern yet to sketch you honestly. Keep scanning, reviewing and cooking — your alter-ego is worth the wait."}
            </Text>
          </View>
        ) : !text && !hasEnoughData ? (
          <View style={styles.center}>
            <Text style={styles.errorTitle}>We don't have enough on you yet</Text>
            <Text style={styles.errorBody}>
              {cat === 'wine'
                ? 'Scan some lists or labels for your personality sketch.'
                : cat === 'recipe'
                  ? 'Rate a few restaurants, save some recipes, or find wine pairings — we need a couple of breadcrumbs before we can sketch you as a foodie.'
                  : 'Keep scanning, reviewing and cooking — Vinster needs a few breadcrumbs before it can sketch your alter-ego.'}
            </Text>
          </View>
        ) : text ? (
          <>
            <View style={styles.sketchCard}>
              {(() => {
                const { title, body } = splitPersonality(text);
                return (
                  <>
                    {title ? <Text style={styles.sketchTitle}>{title}</Text> : null}
                    <Text style={styles.sketchText}>{body}</Text>
                  </>
                );
              })()}
            </View>
            {(() => {
              // Manual refresh, throttled to once every PERSONALITY_REFRESH.manualCooldownDays.
              if (loading) return null;
              const daysSince = lastGeneratedAt ? (Date.now() - Date.parse(lastGeneratedAt)) / 86400000 : Infinity;
              if (lastGeneratedAt && daysSince >= PERSONALITY_REFRESH.manualCooldownDays) {
                return (
                  <TouchableOpacity style={styles.refreshBtn} onPress={generate} activeOpacity={0.7}>
                    <Text style={styles.refreshBtnText}>Refresh my sketch</Text>
                  </TouchableOpacity>
                );
              }
              if (lastGeneratedAt) {
                const daysLeft = Math.max(1, Math.ceil(PERSONALITY_REFRESH.manualCooldownDays - daysSince));
                return <Text style={styles.refreshHint}>Refresh again in {daysLeft} day{daysLeft === 1 ? '' : 's'} — or sooner as Vinster sees you evolve.</Text>;
              }
              return null;
            })()}
          </>
        ) : null}
      </ScrollView>

{/* Off-screen branded share card — rendered at its natural size (1080
          wide, height grows with the sketch) so the capture is never clipped. */}
      {text ? (
        <View style={styles.offscreenShareWrap} pointerEvents="none">
          {(() => {
            const { title, body } = splitPersonality(text);
            return <PersonalityShareCard ref={shareCardRef} title={title} body={body} category={cat} userNote={shareUserNote} />;
          })()}
        </View>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  topRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start', paddingTop: 70, paddingHorizontal: spacing.xl, paddingBottom: spacing.md },
  topRightStack: { alignItems: 'flex-end', gap: 4 },
  postLinkBtn: { paddingVertical: 2, paddingHorizontal: 8 },
  postLinkText: { fontFamily: fonts.bodyItalic, fontSize: 13, color: colors.gold, textDecorationLine: 'underline' },
  backRow: {},
  backText: { fontSize: 16, fontFamily: fonts.bodyRegular, color: colors.textMuted },
  shareBtn: { paddingVertical: 4, paddingHorizontal: 8 },
  shareText: { fontFamily: fonts.headingBold, fontSize: 14, color: colors.gold, letterSpacing: 1 },
  intro: { paddingHorizontal: spacing.xl, paddingBottom: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border, alignItems: 'center', gap: spacing.xs },
  heading: { fontFamily: fonts.headingBold, fontSize: 32, color: colors.text, letterSpacing: 1, textAlign: 'center' },
  subheading: { fontFamily: fonts.headingItalic, fontSize: 16, color: colors.textMuted, textAlign: 'center', lineHeight: 22, marginTop: spacing.xs },
  center: { padding: spacing.xl, alignItems: 'center', gap: spacing.md, marginTop: spacing.xl },
  loadingText: { fontFamily: fonts.bodyItalic, fontSize: 16, color: colors.textMuted, textAlign: 'center' },
  errorTitle: { fontFamily: fonts.headingBold, fontSize: 18, color: colors.text },
  errorBody: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.textMuted, textAlign: 'center' },
  retryBtn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, paddingHorizontal: spacing.lg, marginTop: spacing.sm },
  retryBtnText: { fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.gold },
  sketchCard: { marginHorizontal: spacing.xl, marginTop: spacing.md, padding: spacing.lg, borderWidth: 1, borderColor: colors.gold, borderRadius: 14, backgroundColor: 'rgba(212,176,96,0.06)' },
  refreshBtn: { alignSelf: 'center', borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, paddingHorizontal: spacing.xl, marginTop: spacing.lg },
  refreshBtnText: { fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.gold, letterSpacing: 0.3 },
  refreshHint: { fontFamily: fonts.bodyItalic, fontSize: 13, color: colors.textMuted, textAlign: 'center', marginTop: spacing.lg, marginHorizontal: spacing.xl },
  sketchTitle: { fontFamily: fonts.headingBold, fontSize: 24, color: colors.gold, letterSpacing: 0.5, lineHeight: 30, marginBottom: spacing.md, textAlign: 'center' },
  sketchText: { fontFamily: fonts.bodyRegular, fontSize: 16, color: colors.text, lineHeight: 26 },

  // Hidden off-screen by position only (NOT opacity:0 — that degrades the
  // view-shot rasterisation on Android, which was softening the text).
  offscreenShareWrap: { position: 'absolute', left: -10000, top: 0 },
});
