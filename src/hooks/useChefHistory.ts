import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { captureCity } from '../utils/captureCity';
import { useAuth } from './useAuth';
import {
  deleteChefLabelSession,
  deleteChefPairingSession,
  insertChefLabelSession,
  insertChefPairingSession,
  listChefLabelSessions,
  listChefPairingSessions,
  updateChefLabelSessionNotes,
} from '../api/chef';
import type { CellarRecommendation, GeneralRecommendation } from '../stores/foodPairingStore';
import type { Pairing, WineDetailsComplete } from '../types/wine';
import { noteHappyMoment } from '../services/ratingPrompt';

// Shared, time-capped city lookup (owner sweep, 2026-12-17: this file had its
// own copy with no timeout, so a cold GPS fix could hold the save spinner).
export function useChefLabelHistory() {
  const { session } = useAuth();
  const userId = session?.user.id ?? '';
  const qc = useQueryClient();

  const { data: sessions = [], isLoading } = useQuery({
    queryKey: ['chef-label-sessions', userId],
    queryFn: () => listChefLabelSessions(userId),
    enabled: !!userId,
    // Not on every mount (speed sweep, 2026-12-17): saves, deletes, notes and
    // folder changes all invalidate; 60s staleTime covers the rest.
  });

  const save = useMutation({
    mutationFn: async (input: {
      wine: WineDetailsComplete;
      filters: Record<string, unknown> | null;
      pairings: Pairing[];
    }) => {
      if (!userId) throw new Error('Sign in required');
      const city = await captureCity();
      return insertChefLabelSession({ userId, ...input, city });
    },
    onSuccess: () => {
      noteHappyMoment('cookbook-save');
      void qc.invalidateQueries({ queryKey: ['chef-label-sessions', userId] });
    },
  });

  const remove = useMutation({
    mutationFn: (id: string) => deleteChefLabelSession(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['chef-label-sessions', userId] }),
  });

  const updateNotes = useMutation({
    mutationFn: ({ id, notes }: { id: string; notes: string | null }) => updateChefLabelSessionNotes(id, notes),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['chef-label-sessions', userId] }),
  });

  return { sessions, isLoading, save, remove, updateNotes };
}

export function useChefPairingHistory() {
  const { session } = useAuth();
  const userId = session?.user.id ?? '';
  const qc = useQueryClient();

  const { data: sessions = [], isLoading } = useQuery({
    queryKey: ['chef-pairing-sessions', userId],
    queryFn: () => listChefPairingSessions(userId),
    enabled: !!userId,
  });

  const save = useMutation({
    mutationFn: async (input: {
      dish: string;
      mode: 'cellar' | 'general';
      cellarResult: CellarRecommendation[] | null;
      generalResult: GeneralRecommendation[] | null;
      generalSummary: string | null;
    }) => {
      if (!userId) throw new Error('Sign in required');
      const city = await captureCity();
      return insertChefPairingSession({ userId, ...input, city });
    },
    onSuccess: () => { void qc.invalidateQueries({ queryKey: ['chef-pairing-sessions', userId] }); },
  });

  const remove = useMutation({
    mutationFn: (id: string) => deleteChefPairingSession(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: ['chef-pairing-sessions', userId] }),
  });

  return { sessions, isLoading, save, remove };
}
