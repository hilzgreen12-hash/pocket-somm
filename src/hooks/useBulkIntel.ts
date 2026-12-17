import { useCallback, useEffect, useRef, useState } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from './useAuth';
import { usePreferences } from './usePreferences';
import { useCellarContext } from './useCellarContext';
import { showAlert } from '../components/AppAlert';
import { BULK_BATCH_SIZE, isBulkEligible, loadTriedWines, updateCellarIntelBatch } from '../services/bulkIntel';
import { wineHeaderLine } from '../utils/wineHeader';
import { supabase } from '../api/supabase';
import type { CellarWine } from '../types/wine';

// How many more wines a bulk update may start now: none once 300 of the
// app-wide 500 daily Wine-Searcher calls are used (migration 161), so scans and
// wine cards come first. If the check itself can't be made, a full bunch runs.
async function bulkAllowance(): Promise<number> {
  try {
    const { data, error } = await supabase.rpc('bulk_value_allowance');
    if (error) return BULK_BATCH_SIZE;
    return Math.max(0, Number(data) || 0);
  } catch {
    return BULK_BATCH_SIZE;
  }
}

function showAllowanceUsed() {
  showAlert({
    title: 'Vinster has done all it can for today',
    body: 'Vinster shares a daily allowance of value lookups across everyone, and keeps enough back for scans and wine cards. Press again tomorrow to carry on — every wine already updated is saved.',
  });
}

const NO_TRIED = new Map<string, number>();

const NUMBER_WORDS = ['one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten'];

// "Vinster couldn't fill intelligence on two of your wines: A & B."
function unfilledText(wines: CellarWine[]): string {
  const names = wines.map((w) => wineHeaderLine(w.producer, w.wine_name, w.vintage) || w.wine_name);
  const list = names.length > 1 ? `${names.slice(0, -1).join(', ')} & ${names[names.length - 1]}` : names[0];
  const count = NUMBER_WORDS[names.length - 1] ?? String(names.length);
  return `Vinster couldn't fill intelligence on ${count} of your wines: ${list}.`;
}

// A screen's bulk critic-score + value run (see services/bulkIntel): which wines
// may be in one, the confirm-then-run of the next bunch of 25, its progress and
// its Stop. Leaving the screen stops the run; wines already done stay saved.
// `onFinished` refreshes the screen's data when a run ends or is stopped.
export function useBulkIntel(onFinished: () => void, opts?: { findLabels?: boolean }) {
  const { session } = useAuth();
  const userId = session?.user.id;
  const { role } = useCellarContext();
  const { preferences } = usePreferences();
  const qc = useQueryClient();
  const canRun = !!userId && role !== 'view';

  const triedQuery = useQuery({
    queryKey: ['bulk-intel-tried', userId],
    queryFn: () => loadTriedWines(userId!),
    enabled: !!userId,
  });
  const tried = triedQuery.data ?? NO_TRIED;

  const [progress, setProgress] = useState<{ done: number; total: number } | null>(null);
  const abortRef = useRef<AbortController | null>(null);
  // Set until a run's in-flight wines have settled — including after Stop — so
  // a quick second press can't pay for the same wines twice.
  const inFlightRef = useRef(false);
  useEffect(() => () => abortRef.current?.abort(), []);

  const eligible = useCallback(
    (wines: CellarWine[]) => (canRun ? wines.filter((w) => isBulkEligible(w, tried)) : []),
    [canRun, tried],
  );

  async function run(batch: CellarWine[], runOpts?: { includeImports?: boolean; what?: 'values' | 'intel' }) {
    if (!userId) return;
    const controller = new AbortController();
    abortRef.current = controller;
    inFlightRef.current = true;
    setProgress({ done: 0, total: batch.length });
    let unfilled: CellarWine[] = [];
    const wsDownIds: string[] = [];
    const failedIds: string[] = [];
    let crashed = false;
    try {
      unfilled = await updateCellarIntelBatch(batch, {
        userId,
        currency: preferences?.defaultCurrency ?? 'GBP',
        findLabels: opts?.findLabels,
        includeImports: runOpts?.includeImports,
        onProgress: (done, total) => { if (!controller.signal.aborted) setProgress({ done, total }); },
        signal: controller.signal,
        wsDownIds,
        failedIds,
      });
    } catch {
      crashed = true;
      showAlert({ title: 'Could not finish', body: 'Some wines could not be updated. Please try again.' });
    } finally {
      inFlightRef.current = false;
      if (abortRef.current === controller) abortRef.current = null;
      setProgress(null);
      void qc.invalidateQueries({ queryKey: ['bulk-intel-tried', userId] });
      onFinished();
    }
    if (crashed || controller.signal.aborted) return;
    // Always say how it went (owner, 2026-12-17): what was updated, what
    // couldn't be, and when Wine-Searcher wasn't answering.
    const updated = Math.max(0, batch.length - unfilled.length);
    const lines: string[] = [];
    if (unfilled.length > 0) lines.push(unfilledText(unfilled));
    if (failedIds.length > 0) lines.push("Vinster couldn't be reached for some of them — check your connection and try again.");
    if (wsDownIds.length > 0) {
      const n = wsDownIds.length;
      lines.push(`Wine-Searcher isn't answering just now, so the ${n === 1 ? 'value for one wine is' : `values for ${NUMBER_WORDS[n - 1] ?? n} wines are`} Vinster's own estimate. Vinster will ask Wine-Searcher again for ${n === 1 ? 'it' : 'them'} tomorrow.`);
    }
    showAlert({
      title: updated > 0
        ? `${runOpts?.what === 'values' ? 'Values' : 'Wine Intelligence'} updated for ${updated} ${updated === 1 ? 'wine' : 'wines'}`
        : `${runOpts?.what === 'values' ? 'Values' : 'Wine Intelligence'} not updated`,
      body: lines.join('\n\n') || undefined,
    });
  }

  // Confirm, then update the next bunch of `targets`. `action` names the
  // button pressed, for "press it again for the next bunch".
  async function start(targets: CellarWine[], what: 'values' | 'intel', action: string) {
    if (!canRun || inFlightRef.current || targets.length === 0) return;
    const allowance = await bulkAllowance();
    if (allowance <= 0) { showAllowanceUsed(); return; }
    const batch = targets.slice(0, Math.min(BULK_BATCH_SIZE, allowance));
    const n = batch.length;
    showAlert({
      title: `Update ${what} for ${n} ${n === 1 ? 'wine' : 'wines'}?`,
      body: `Vinster updates your wines in bunches of ${BULK_BATCH_SIZE} at a time, which it completes with ease.${
        targets.length > n ? ` This will do the next ${n} of ${targets.length} — press "${action}" again for each further bunch.` : ''
      }`,
      buttons: [
        { text: 'Cancel', style: 'cancel' },
        { text: 'Go', onPress: () => void run(batch, { what }) },
      ],
    });
  }

  // Update these wines now, no confirmation: the screen has already shown the
  // person exactly which wines (the Cellar List's "View and update" list).
  // At most one bunch of BULK_BATCH_SIZE per run.
  // `includeImports`: the person picked imported wines by hand (Cellar
  // Statistics' imports list), so they're updated too.
  async function runNow(targets: CellarWine[], runOpts?: { includeImports?: boolean }) {
    if (!canRun || inFlightRef.current || targets.length === 0) return;
    // The progress screen shows at once — not only after the allowance check.
    setProgress({ done: 0, total: Math.min(BULK_BATCH_SIZE, targets.length) });
    const allowance = await bulkAllowance();
    if (allowance <= 0) { setProgress(null); showAllowanceUsed(); return; }
    void run(targets.slice(0, Math.min(BULK_BATCH_SIZE, allowance)), runOpts);
  }

  // "Save Progress and Exit Update": no further wines start; each wine already
  // updated is saved. The run's own finish refreshes the screen.
  function stop() {
    abortRef.current?.abort();
    setProgress(null);
  }

  return { canRun, eligible, progress, start, runNow, stop };
}
