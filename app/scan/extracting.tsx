import { useEffect, useRef, useState } from 'react';
import { Text, StyleSheet, TouchableOpacity, ScrollView } from 'react-native';
import { SearchProgress } from '../../src/components/SearchProgress';
import { useKeepAwake } from 'expo-keep-awake';
import { router, useLocalSearchParams, useNavigation } from 'expo-router';
import { useScanStore, type ScanAttempt } from '../../src/stores/scanStore';
import { usePreferences } from '../../src/hooks/usePreferences';
import { prepareScanTiles } from '../../src/services/ocr';
import { finalizeRecommendation, recommendWines } from '../../src/services/recommender';
import { startScanJob, pollScanJob, logScanClientError, MAX_SHARED_PDF_BYTES, type StartedScanJob } from '../../src/api/scanJob';
import { showAlert } from '../../src/components/AppAlert';
import { isNetworkError } from '../../src/api/invokeResilient';
import { ensureConnectionForUpload } from '../../src/utils/connectionGuard';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';
import { resolveIntelCurrency } from '../../src/utils/localCurrency';
import { noteHappyMoment } from '../../src/services/ratingPrompt';
import { File } from 'expo-file-system';

// The "reading your wine list" screen. It prepares the photos (or the chosen
// online list), starts the scan on the server (scan-start), polls until the
// picks are ready, then hands them to the results screen. On failure it shows
// "The Problem:" with a reference code; Try Again returns to Home to start over.
// Leaving mid-scan doesn't lose the job: coming back to the same list resumes
// it (see ScanAttempt in the scan store).
//
//   prepare photos → currency → start job → poll → finalise picks → results

type Stage = 'reading' | 'recommending' | 'error';

export default function ExtractingScreen() {
  useKeepAwake();
  // last=1: "Use The Last List" — the list is already read; only the picking runs.
  const { last: lastParam } = useLocalSearchParams<{ last?: string }>();
  const { imageUri, imageUris, imageSource, onlineSource, preferences, setExtractedWines, setRecommendation, setError } = useScanStore();
  const lastList = useScanStore((st) => (lastParam === '1' ? st.lastList : null));
  const { preferences: userProfile, prefsLoading } = usePreferences();
  const [stage, setStage] = useState<Stage>('reading');
  const [errorDetail, setErrorDetail] = useState('');
  // Small print on the error screen: a reference code (the job's, or one made
  // on the phone) and the real reason, so any failure can be traced.
  const [errorRef, setErrorRef] = useState<{ ref: string; reason: string } | null>(null);
  // The failed scan can be picked up again in place (see run's catch).
  const [canResume, setCanResume] = useState(false);
  const navigation = useNavigation();
  const stepRef = useRef('checking the connection');
  const jobRef = useRef<StartedScanJob | null>(null);
  const source = onlineSource ? 'online' : imageSource;
  // Online lists never get photo advice ("clear and well lit", "isn't your photo").
  const notYourPhoto = onlineSource ? '' : ' — it isn\'t your photo';

  // A failure on the phone: show its reference and send it to the server log.
  function phoneFailure(reason: string) {
    const ref = jobRef.current ? jobRef.current.jobId.slice(0, 8).toUpperCase() : Math.random().toString(36).slice(2, 8).toUpperCase();
    const full = `${reason} (while ${stepRef.current})`;
    setErrorRef({ ref, reason: full });
    logScanClientError({ ref, stage: stepRef.current, message: reason, source });
  }

  // Start once, after the saved preferences have loaded — otherwise dislikes and
  // the default currency/budget could be silently missing from the scan.
  const started = useRef(false);
  const tokenRef = useRef({ active: true });
  useEffect(() => () => { tokenRef.current.active = false; }, []);
  useEffect(() => {
    if (started.current || prefsLoading) return;
    started.current = true;
    if (lastList) {
      void runLastList(tokenRef.current);
      return;
    }
    if (!imageUri && !imageUris && !onlineSource) {
      router.dismissTo('/scan/wine-list');
      return;
    }
    run(tokenRef.current);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [prefsLoading]);

  // The scan in progress for this list and these preferences: the one left
  // running when the user last went Back, or a new one.
  function currentAttempt(): ScanAttempt {
    const list = onlineSource ? (onlineSource.fileUri ?? onlineSource.url) : (imageUris ?? [imageUri]).join('|');
    const key = JSON.stringify({ list, preferences });
    const store = useScanStore.getState();
    if (store.scanAttempt?.key === key) return store.scanAttempt;
    // One id per scan (see startScanJob): a retried upload gets the same job.
    const attempt = { key, clientRef: `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`, job: null, currency: null };
    store.setScanAttempt(attempt);
    return attempt;
  }

  // Prepare the list and start its job on the server. Null when it can't be
  // started (the error is already on screen) or the screen closed before the
  // upload.
  async function startJob(token: { active: boolean }, clientRef: string): Promise<{ job: StartedScanJob; currency: string } | null> {
    // Pre-flight the connection before the heavy upload: block if offline,
    // warn+confirm on a weak signal, otherwise proceed as usual.
    if (!(await ensureConnectionForUpload())) { router.dismissTo('/scan/wine-list'); return null; }
    // Step 1: prepare the image(s) locally (resize/compress to base64). Only
    // the prep is client-side now; the OCR itself runs server-side in the job.
    setStage('reading');
    stepRef.current = 'preparing the photos';
    const uris = onlineSource ? [] : (imageUris ?? (imageUri ? [imageUri] : []));
    const images: string[] = [];
    for (const u of uris) {
      // A tall photo becomes 2–4 overlapping tiles so small print stays sharp.
      try { images.push(...await prepareScanTiles(u, imageSource)); }
      catch { /* skip an unreadable image; the batch continues */ }
    }
    if (!token.active) return null;
    if (!images.length && !onlineSource) {
      setErrorDetail('Could not read the photo. Please try a clearer, well-lit shot with the full list in frame.');
      phoneFailure('none of the photos could be opened on this phone');
      setStage('error');
      return null;
    }
    // A shared PDF over the limit would be refused by the server as if no list
    // had been sent; say what's wrong instead. (Home checks the size the share
    // reports, but some apps don't report one.)
    if (onlineSource?.fileUri && new File(onlineSource.fileUri).size > MAX_SHARED_PDF_BYTES) {
      setErrorDetail("That PDF is too large (10 MB max). Share the wine list's web link instead, or a screenshot of the page you want.");
      setStage('error');
      return null;
    }

    // Step 2: local-currency detection (client-side — GPS). Only PROMPTS when
    // the detected country's currency differs from the diner's home currency,
    // so home users are never asked. Done up front so the background job runs
    // uninterrupted.
    const profileCurrency = (userProfile?.defaultCurrency ?? 'GBP').toUpperCase();
    // Abroad, ask once per app session whether to use the local currency (the
    // answer is remembered). A list found online isn't where the phone is, so
    // it always uses the home currency.
    const currency = onlineSource ? profileCurrency : await resolveIntelCurrency(profileCurrency);
    if (!token.active) return null;

    // Step 3: start the async job (returns in <1s); run() then polls for the
    // result. The colour "no {colour} wines" check and the preference
    // pre-filters run server-side inside the job — the app never holds the
    // ~90s connection.
    const profile = userProfile ? {
      dislikedRegions: userProfile.dislikedRegions,
      dislikedGrapes: userProfile.dislikedGrapes,
      defaultBudget: userProfile.defaultBudget,
      favouriteRegions: userProfile.favouriteRegions,
      favouriteGrapes: userProfile.favouriteGrapes,
    } : null;

    stepRef.current = 'sending the list';
    const input = onlineSource?.fileUri
      ? { pdfBase64: await new File(onlineSource.fileUri).base64() }
      : onlineSource ? { sourceUrl: onlineSource.url } : { images };
    const job = await startScanJob(input, { scanPreferences: preferences, profile, currency, budgetCurrency: profileCurrency, ...(onlineSource?.city ? { listCity: onlineSource.city } : {}) }, clientRef);
    return { job, currency };
  }

  async function run(token: { active: boolean }) {
    const attempt = currentAttempt();
    try {
      let job = attempt.job;
      let scanCurrency = attempt.currency;
      if (!job || !scanCurrency) {
        const fresh = await startJob(token, attempt.clientRef);
        if (!fresh) return;
        ({ job, currency: scanCurrency } = fresh);
        // Kept even if the screen has just closed, so coming back resumes it.
        useScanStore.getState().setScanAttempt({ ...attempt, job, currency: scanCurrency });
        if (!token.active) return;
      }
      jobRef.current = job;

      stepRef.current = 'waiting for the result';
      const outcome = await pollScanJob(job, {
        isCancelled: () => !token.active,
        timeoutMs: onlineSource ? 300000 : undefined,
        onStatus: (s) => { if (s === 'recommending') setStage('recommending'); },
      });
      if (!token.active) return;
      // The job has finished: the next scan of this list starts afresh.
      useScanStore.getState().setScanAttempt(null);

      if (outcome.status === 'error' || !outcome.recommendation) {
        // The server's own record of what went wrong, under this job's code.
        setErrorRef({ ref: job.jobId.slice(0, 8).toUpperCase(), reason: outcome.failure || outcome.error || 'no picks came back' });
        setErrorDetail(outcome.error ?? (onlineSource ? "Vinster couldn't read that wine list. Try another result, or use Scan a List or Upload a List instead." : 'Vinster was unable to generate recommendations from this input — make sure the list is clear and well lit, with all the information in focus.'));
        setStage('error');
        return;
      }

      stepRef.current = 'showing the picks';
      // Apply the same post-processing as the inline path — crucially, inject the
      // real menu price into each pick from the OCR-read list.
      const recommendation = finalizeRecommendation(outcome.recommendation, {
        wines: outcome.wines ?? [],
        currency: scanCurrency,
      });
      if (!recommendation.wines.length) {
        setErrorDetail('No wines on this list matched your preferences. Try widening your budget or clearing a filter, then scan again.');
        setStage('error');
        return;
      }

      if (outcome.wines) setExtractedWines(outcome.wines);
      setRecommendation(recommendation);
      // Land results DIRECTLY on the Wine List form: dismiss the transient
      // camera/preview/extracting screens first, then push results. Otherwise
      // those screens sit below results in the stack and Back — including the
      // Android system back, which the native stack handles itself and JS
      // BackHandler can't intercept — pops to a stale/erroring transient screen.
      router.dismissTo('/scan/wine-list');
      router.push('/scan/results');
      noteHappyMoment('wine-list-scan');
      // Some photos (or pages of an online list) couldn't be read: the picks are
      // real, but from part of the list. (Photos are sent as tiles, so this is
      // "part of the list", not a count.)
      if (outcome.photosFailed && outcome.photosFailed > 0) {
        setTimeout(() => showAlert({
          title: "Part of the list couldn't be read",
          body: outcome.photosBusy && outcome.photosBusy > 0
            ? "Vinster has read a lot of lists for you this hour, so part of this one was skipped. Your picks come from the rest of it — scan again in a little while for the full list."
            : onlineSource
            ? 'Your picks come from the rest of it.'
            : 'Your picks come from the rest of it. For the full list next time, take each page straight on, well lit and in focus.',
        }), 600);
      }
    } catch (err) {
      if (!token.active) return;
      if (err instanceof Error && err.message === 'cancelled') return;
      // Lost connection or a slow job: it may still be running, so Try Again
      // resumes it rather than paying for a new one. Anything else ends this scan.
      const resumable = isNetworkError(err) || (err instanceof Error && err.name === 'ScanTimeout');
      if (!resumable) useScanStore.getState().setScanAttempt(null);
      setCanResume(resumable);
      const message = err instanceof Error ? err.message : String(err);
      const isRateLimit = /minute|too many|rate limit/i.test(message);
      const friendly = isNetworkError(err)
        ? "Vinster couldn't reach the internet — you may be offline or on a weak signal. Find better reception and tap Try Again."
        : err instanceof Error && err.name === 'ScanTimeout'
        ? `This scan is taking much longer than usual${notYourPhoto}. Please try again in a moment.`
        : err instanceof Error && err.name === 'ScanLost'
        ? `Vinster lost touch with this scan${notYourPhoto}. Please try again; signing in again may help.`
        : isRateLimit
        ? message
        : onlineSource
        ? "Vinster couldn't read this list just now. Please try again in a moment."
        : 'Vinster was unable to generate recommendations from this input — make sure the list is clear and well lit, with all the information in focus.';
      setErrorDetail(friendly);
      setError(message);
      phoneFailure(message);
      setStage('error');
    }
  }

  // "Use The Last List": new picks from the last list read, with the
  // preferences just set. The server shortlists it the same way as a scan.
  async function runLastList(token: { active: boolean }) {
    const list = lastList!;
    setStage('recommending');
    try {
      stepRef.current = 'checking the connection';
      if (!(await ensureConnectionForUpload())) { router.dismissTo('/scan/wine-list'); return; }
      stepRef.current = 'choosing from your last list';
      const currency = userProfile?.defaultCurrency ?? 'GBP';
      const recommendation = await recommendWines({
        // The whole list (up to 400) taken evenly; recommend keeps the requested
        // colours and the wines Vinster knows.
        wines: list.wines.length <= 400 ? list.wines : Array.from({ length: 400 }, (_, i) => list.wines[Math.floor((i * list.wines.length) / 400)]),
        ...preferences,
        currency,
      });
      if (!token.active) return;
      if (!recommendation.wines.length) {
        setErrorDetail('No wines on this list matched your preferences. Try widening your budget or clearing a filter, then try again.');
        setStage('error');
        return;
      }
      setExtractedWines(list.wines);
      setRecommendation(recommendation);
      router.dismissTo('/scan/wine-list');
      router.push('/scan/results');
      noteHappyMoment('wine-list-scan');
    } catch (err) {
      if (!token.active) return;
      const message = err instanceof Error ? err.message : String(err);
      setErrorDetail(isNetworkError(err)
        ? "Vinster couldn't reach the internet — you may be offline or on a weak signal. Find better reception and tap Try Again."
        : /minute|too many|rate limit/i.test(message)
        ? message
        : "Vinster couldn't choose from your last list just now. Please try again in a moment.");
      setError(message);
      phoneFailure(message);
      setStage('error');
    }
  }

  // An online list that couldn't be read: pick another. Find Online is still
  // open beneath (with its search and results) unless the link was shared in
  // from another app — then a fresh search starts.
  function chooseAnotherList() {
    if (navigation.getState()?.routes.some((r) => r.name === 'scan/find-online')) {
      router.dismissTo('/scan/find-online');
      return;
    }
    useScanStore.getState().reset();
    router.dismissAll();
    router.push('/scan/find-online');
  }

  if (stage === 'error') {
    return (
      <ScrollView contentContainerStyle={styles.errorContainer}>
        <Text style={styles.errorTitle}>Please Try Again!</Text>
        {/* "The Problem:" tells the user this is real feedback about their scan,
            not a generic failure. */}
        <Text style={styles.errorLabel}>The Problem:</Text>
        <Text style={styles.errorBody}>{errorDetail}</Text>
        {errorRef ? (
          <Text style={styles.errorRef} selectable>Ref {errorRef.ref} · {errorRef.reason.slice(0, 160)}</Text>
        ) : null}
        {onlineSource && !onlineSource.fileUri ? (
          <TouchableOpacity style={[styles.retryButton, styles.buttonGap]} onPress={chooseAnotherList}>
            <Text style={styles.retryText}>{onlineSource.restaurant ? 'Choose Another Result' : 'Search Online'}</Text>
          </TouchableOpacity>
        ) : null}
        {/* A scan that may still be running picks up where it was; otherwise
            start again from the beginning: back to Home, with "How should
            Vinster read the list?" open (no half-remembered route or photo). */}
        <TouchableOpacity style={styles.retryButton} onPress={() => {
          if (canResume) {
            setCanResume(false);
            setErrorRef(null);
            setStage('reading');
            run(tokenRef.current);
            return;
          }
          const st = useScanStore.getState();
          st.reset();
          st.setRestartListChoice(true);
          router.dismissAll();
          router.navigate('/(tabs)' as any);
        }}>
          <Text style={styles.retryText}>Try Again</Text>
        </TouchableOpacity>
      </ScrollView>
    );
  }

  return (
    <SearchProgress
      title={stage === 'reading' ? (onlineSource ? 'Reading the wine list online…' : 'Reading your wine list…') : 'Finding your perfect match…'}
      subtitle={onlineSource ? 'Usually under a minute — longer lists can take up to two' : 'Usually under a minute'}
      body="Vinster is assessing the wine list for its 3 top picks based on critic scores, value for money, and vintage quality/drinkability, all set against your preferences"
      durationMs={onlineSource ? 120000 : 70000}
    />
  );
}

const styles = StyleSheet.create({
  errorContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    padding: spacing.xl,
    backgroundColor: colors.background,
  },
  // Header — large and white.
  errorTitle: {
    fontSize: 34,
    fontFamily: fonts.headingBold,
    color: '#FFFFFF',
    marginBottom: spacing.lg,
    textAlign: 'center',
  },
  // "The Problem:" and the description beneath it, both gold.
  errorLabel: {
    fontSize: 18,
    fontFamily: fonts.bodySemibold,
    color: colors.gold,
    textAlign: 'center',
    marginBottom: spacing.xs,
  },
  errorBody: {
    fontSize: 18,
    fontFamily: fonts.bodyRegular,
    color: colors.gold,
    textAlign: 'center',
    lineHeight: 26,
    marginBottom: spacing.xl,
  },
  // Reference code + real reason, small and quiet beneath the message.
  errorRef: {
    fontSize: 12,
    fontFamily: fonts.bodyRegular,
    color: colors.textMuted,
    textAlign: 'center',
    marginTop: -spacing.md,
    marginBottom: spacing.xl,
    opacity: 0.8,
  },
  retryButton: {
    borderWidth: 1,
    borderColor: '#FFFFFF',
    borderRadius: 8,
    paddingHorizontal: spacing.xl,
    paddingVertical: spacing.md,
  },
  buttonGap: {
    marginBottom: spacing.md,
  },
  retryText: {
    color: '#fff',
    fontFamily: fonts.headingSemibold,
    fontSize: 16,
  },
});
