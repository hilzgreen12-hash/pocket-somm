import { createElement, useEffect, useState } from 'react';
import { router } from 'expo-router';
import { useQueryClient } from '@tanstack/react-query';
import { useAuth } from './useAuth';
import { usePreferences } from './usePreferences';
import { useCellar } from './useCellar';
import { useChosenWines } from './useChosenWines';
import { useScanHistory } from './useScanHistory';
import { useChefLabelHistory, useChefPairingHistory } from './useChefHistory';
import { supabase } from '../api/supabase';
import { showAlert } from '../components/AppAlert';
import { requestSketch, saveSketch, sketchDue, sketchTextColumn, type SketchCategory } from '../services/personalitySketch';

// Keeps personality sketches current with use of the app (owner, 2026-12-16):
// once per app session, if a sketch is due (30+ days old and enough new
// activity since — see sketchDue), Vinster draws a new one in the background,
// saves it (the old one stays in the You carousel) and says it's ready.
// At most one new sketch per session.
// Per account (bug check, 2026-12-17): a second account signing in on the same
// phone gets its own check.
const checkedUsers = new Set<string>();
const LABEL: Record<SketchCategory, string> = { 'alter-ego': 'Alter Ego', wine: 'Wine Personality', recipe: 'Foodie Personality' };

export function usePersonalityAutoRefresh(onDone?: () => void) {
  const { session } = useAuth();
  const userId = session?.user.id;
  const qc = useQueryClient();
  const { preferences } = usePreferences();
  const { wines, isLoading: l1 } = useCellar();
  const { chosenWines, isLoading: l2 } = useChosenWines();
  const { archive, archiveLoading: l3 } = useScanHistory();
  const { sessions: chefLabelSessions, isLoading: l4 } = useChefLabelHistory();
  const { sessions: chefPairingSessions, isLoading: l5 } = useChefPairingHistory();
  const loading = l1 || l2 || l3 || l4 || l5;

  useEffect(() => {
    // Wait until the lists have actually filled: they report "not loading" a
    // moment before their data arrives, and an empty read finds nothing due.
    // (No data at all means no sketch can be due anyway.)
    const hasData = (wines?.length ?? 0) + (chosenWines?.length ?? 0) + (archive?.length ?? 0) > 0;
    if (!userId || loading || !hasData) return;
    if (checkedUsers.has(userId)) { onDone?.(); return; }
    checkedUsers.add(userId);
    // The lists have been read; the check carries on below without them, so the
    // watcher can unmount (it kept re-downloading the restaurant history on
    // every change for the rest of the session).
    onDone?.();
    const data = {
      preferences: preferences ?? null,
      wines: (wines ?? []) as any[],
      chosenWines: (chosenWines ?? []) as any[],
      archive: (archive ?? []) as any[],
      chefLabelSessions: (chefLabelSessions ?? []) as any[],
      chefPairingSessions: (chefPairingSessions ?? []) as any[],
    };
    (async () => {
      try {
        const cats: SketchCategory[] = ['alter-ego', 'wine', 'recipe'];
        const cols = cats.map((c) => `${sketchTextColumn(c)}_at`).join(', ');
        const { data: profile } = await supabase.from('profiles').select(cols).eq('user_id', userId).maybeSingle();
        const due = cats.find((c) => sketchDue(c, (profile as any)?.[`${sketchTextColumn(c)}_at`] ?? null, data));
        if (!due) return;
        const text = await requestSketch(due, data);
        if (!text) return;
        await saveSketch(userId, due, text);
        qc.invalidateQueries({ queryKey: ['alter-ego-sketches'] });
        qc.invalidateQueries({ queryKey: ['latest-alter-ego-sketch'] });
        showAlert({
          title: 'Vinster has a new sketch of you',
          body: `Your tastes have moved on since your last ${LABEL[due]} — Vinster has drawn a fresh one.`,
          buttons: [
            { text: 'View My Sketch', style: 'gold', onPress: () => router.push(`/profile/personality?category=${due}` as any) },
            { text: 'Later', style: 'cancel' },
          ],
        });
      } catch {
        /* best-effort — the next session tries again */
        checkedUsers.delete(userId);
      }
    })();
  }, [userId, loading, wines?.length, chosenWines?.length, archive?.length]); // eslint-disable-line react-hooks/exhaustive-deps
}

// Mounted once in the tab layout (owner sweep, 2026-12-17): starts 10s after
// launch so its list subscriptions don't compete with the first screen's
// fetches; as its own component its updates don't re-render the tabs; and it
// unmounts once the check has read the lists. Signing in as another account
// mounts it again (keyed by user).
export function PersonalityAutoRefresh(): null {
  const { session } = useAuth();
  const userId = session?.user.id ?? null;
  const [readyFor, setReadyFor] = useState<string | null>(null);
  const [doneFor, setDoneFor] = useState<string | null>(null);
  useEffect(() => {
    if (!userId || checkedUsers.has(userId)) return;
    const t = setTimeout(() => setReadyFor(userId), 10_000);
    return () => clearTimeout(t);
  }, [userId]);
  const run = !!userId && readyFor === userId && doneFor !== userId;
  return (run ? createElement(PersonalityAutoRefreshRunner, { key: userId, onDone: () => setDoneFor(userId) }) : null) as null;
}
function PersonalityAutoRefreshRunner({ onDone }: { onDone: () => void }): null {
  usePersonalityAutoRefresh(onDone);
  return null;
}
