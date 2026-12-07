import { useEffect, useRef, useState } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { useAuth } from './useAuth';
import { usePreferences } from './usePreferences';
import { showAlert } from '../components/AppAlert';
import { updateCellarIntelBatch } from '../services/bulkIntel';
import { CELLAR_PASS_WINES_PER_DAY } from '../api/cellarPass';
import {
  acceptCellarPassTerms, cellarPassNumbers, cellarPassSummary, claimCellarPassWines, fetchMyCellarPass, finishCellarPass, releaseCellarPassWines, type CellarPass,
} from '../api/cellarPass';
import type { CellarWine } from '../types/wine';

// Each imported wine is tried once per Pass, remembered on this phone, so a wine
// Vinster can't identify doesn't use the daily allowance again and again.
const triedKey = (passId: string) => `vinster_cellar_pass_tried_${passId}`;

async function loadTried(passId: string): Promise<Set<string>> {
  try {
    return new Set(JSON.parse((await AsyncStorage.getItem(triedKey(passId))) ?? '[]') as string[]);
  } catch {
    return new Set();
  }
}
async function saveTried(passId: string, ids: Set<string>): Promise<void> {
  try { await AsyncStorage.setItem(triedKey(passId), JSON.stringify([...ids])); } catch { /* best-effort */ }
}

// The signed-in user's Cellar Pass and its run on Your Full Cellar List.
// `targets` are the imported wines still missing intel. The run claims wines
// from the shared daily allowance (the database decides how many), fills them
// a bunch at a time, and stops when the allowance is used, every wine has been
// tried, or the user taps Stop / leaves the screen.
export function useCellarPass(targets: CellarWine[], onFinished: () => void) {
  const { session } = useAuth();
  const userId = session?.user.id;
  const { preferences } = usePreferences();
  const qc = useQueryClient();

  const passQuery = useQuery({
    queryKey: ['cellar-pass', userId],
    queryFn: () => fetchMyCellarPass(userId!),
    enabled: !!userId,
  });
  const pass: CellarPass | null = passQuery.data ?? null;

  const [progress, setProgress] = useState<{ done: number; total: number } | null>(null);
  const abortRef = useRef<AbortController | null>(null);
  const runningRef = useRef(false);
  useEffect(() => () => abortRef.current?.abort(), []);

  const refreshPass = () => qc.invalidateQueries({ queryKey: ['cellar-pass', userId] });

  async function acceptTerms(): Promise<boolean> {
    if (!pass) return false;
    try {
      await acceptCellarPassTerms(pass.id);
      await refreshPass();
      return true;
    } catch {
      showAlert({ title: 'Could not start your Cellar Pass', body: 'Please check your connection and try again.' });
      return false;
    }
  }

  async function run() {
    if (!pass || !userId || runningRef.current || pass.status !== 'approved') return;
    // Today's allowance already used: say so at once — no claim, no reload
    // (owner, 2026-12-07: the message took too long to appear).
    if (cellarPassNumbers(pass).leftToday === 0 && pass.wines_done < pass.wine_count) {
      showAlert({
        title: "Today's Cellar Pass allowance is used",
        body: `Each Cellar Pass fills up to ${CELLAR_PASS_WINES_PER_DAY} wines a day. Come back tomorrow, tap Update beside your imported wines, then Continue Cellar Pass.\n\n${cellarPassSummary(pass)}`,
      });
      return;
    }
    runningRef.current = true;
    const controller = new AbortController();
    abortRef.current = controller;
    const tried = await loadTried(pass.id);
    // A wine Vinster actually answered carries estimated_value_at (a "not
    // found" is stamped too). One without it was never answered — its lookup
    // errored — so it is not "tried" and gets another go. Earlier builds marked
    // every wine in a bunch as tried, errors included, and then called the Pass
    // complete with those wines still empty (41 of 65 on 2026-12-07).
    for (const w of targets) if (!w.estimated_value_at) tried.delete(w.id);
    // Wines whose lookup errored on THIS run: skipped for the rest of the run
    // (so a bad connection can't loop), tried again next time.
    const failedThisRun = new Set<string>();
    let filledThisRun = 0;
    let outcome: 'done' | 'limit' | 'allowance' | 'stopped' | 'error' | 'retry' = 'stopped';
    // Wines this Pass may still claim (the database enforces the same cap).
    let approvedLeft = Math.max(0, (pass.wine_count ?? 0) - (pass.wines_done ?? 0));
    try {
      while (!controller.signal.aborted) {
        const todo = targets.filter((w) => !tried.has(w.id) && !failedThisRun.has(w.id));
        if (todo.length === 0) { outcome = failedThisRun.size > 0 ? 'retry' : 'done'; break; }
        // Every wine the Pass was approved for has been done → the Pass is complete.
        if (approvedLeft <= 0) { outcome = 'limit'; break; }
        const granted = await claimCellarPassWines(pass.id, Math.min(25, todo.length, approvedLeft));
        if (granted === 0) { outcome = 'allowance'; break; }
        approvedLeft -= granted;
        const batch = todo.slice(0, granted);
        // Progress across the whole Pass, not just this bunch.
        const before = targets.length - todo.length;
        setProgress({ done: before, total: targets.length });
        let finished = 0;
        const failedIds: string[] = [];
        await updateCellarIntelBatch(batch, {
          failedIds,
          userId,
          currency: preferences?.defaultCurrency ?? 'GBP',
          findLabels: true,
          cellarPass: true,
          signal: controller.signal,
          onProgress: (done) => { finished = done; if (!controller.signal.aborted) setProgress({ done: before + done, total: targets.length }); },
        });
        // Stopped part-way: wines that never started are tried next time (the
        // allowance already counted them — the safe side for Wine-Searcher).
        const doneNow = controller.signal.aborted ? batch.slice(0, finished) : batch;
        // ...but give the never-started ones back, so they don't count against the
        // Pass's approved number or the day's allowance.
        if (controller.signal.aborted && finished < batch.length) {
          await releaseCellarPassWines(pass.id, batch.length - finished).catch(() => {});
        }
        const failed = new Set(failedIds);
        for (const w of doneNow) {
          if (failed.has(w.id)) failedThisRun.add(w.id);
          else tried.add(w.id);
        }
        filledThisRun += doneNow.length - doneNow.filter((w) => failed.has(w.id)).length;
        await saveTried(pass.id, tried);
        // Errored wines weren't filled: hand their share of the allowance back
        // so they don't count against the Pass or the day.
        const failedNow = doneNow.filter((w) => failed.has(w.id)).length;
        if (failedNow > 0) {
          await releaseCellarPassWines(pass.id, failedNow).catch(() => {});
          approvedLeft += failedNow;
        }
        // A whole bunch errored: the connection is down — stop rather than
        // burn through the rest of the list.
        if (!controller.signal.aborted && failedNow === batch.length) { outcome = 'retry'; break; }
      }
      if (outcome === 'done' || outcome === 'limit') await finishCellarPass(pass.id);
    } catch {
      outcome = 'error';
    } finally {
      runningRef.current = false;
      if (abortRef.current === controller) abortRef.current = null;
      setProgress(null);
    }
    // Nothing filled (refused or stopped at once): the message straight away,
    // with the Pass as it stands; the lists only reload when something changed.
    const changed = filledThisRun > 0;
    void refreshPass();
    if (changed) onFinished();
    const left = targets.filter((w) => !tried.has(w.id)).length;
    // Every pause/finish message ends with the Pass's numbers: approved, used,
    // to go, and today's 40 (owner, 2026-12-07).
    const fresh = changed ? await fetchMyCellarPass(userId).catch(() => null) : pass;
    const tally = fresh && fresh.id === pass.id ? `\n\n${cellarPassSummary(fresh)}` : '';
    if (outcome === 'done') {
      showAlert({ title: 'Cellar Pass complete', body: `Vinster has filled every imported wine it could identify. Wines it couldn't identify are left as they were.${tally}` });
    } else if (outcome === 'limit') {
      showAlert({
        title: 'Cellar Pass complete',
        body: `Your Cellar Pass has filled the ${pass.wine_count} ${pass.wine_count === 1 ? 'wine' : 'wines'} it was approved for.${left > 0 ? ` ${left} imported ${left === 1 ? 'wine is' : 'wines are'} still missing details — request a new Cellar Pass to fill ${left === 1 ? 'it' : 'them'}.` : ''}${tally}`,
      });
    } else if (outcome === 'allowance') {
      showAlert({
        title: "Today's Cellar Pass allowance is used",
        body: `${filledThisRun > 0 ? `Vinster filled ${filledThisRun} ${filledThisRun === 1 ? 'wine' : 'wines'} this time. ` : ''}Each Cellar Pass fills up to ${CELLAR_PASS_WINES_PER_DAY} wines a day. Come back tomorrow, tap Update beside your imported wines, then Continue Cellar Pass.${tally}`,
      });
    } else if (outcome === 'retry') {
      const missed = targets.filter((w) => !tried.has(w.id)).length;
      showAlert({
        title: 'Your Cellar Pass paused',
        body: `${filledThisRun > 0 ? `Vinster filled ${filledThisRun} ${filledThisRun === 1 ? 'wine' : 'wines'} this time. ` : ''}It couldn't reach ${missed} ${missed === 1 ? 'wine' : 'wines'} this time. Every wine already filled is saved — tap Update beside your imported wines, then Continue Cellar Pass, to try ${missed === 1 ? 'it' : 'them'} again.${tally}`,
      });
    } else if (outcome === 'error') {
      showAlert({ title: 'Your Cellar Pass paused', body: 'Vinster lost its connection. Every wine already filled is saved — tap Update beside your imported wines, then Continue Cellar Pass, to carry on.' + tally });
    }
  }

  function stop() {
    abortRef.current?.abort();
    setProgress(null);
  }

  return { pass, refreshPass, acceptTerms, run, stop, progress };
}
