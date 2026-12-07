import { supabase } from './supabase';

// Cellar Pass (migration 160, edge function cellar-pass): a user with a large
// imported cellar asks for every imported wine to be filled with intel and a
// label image. Vinster's owner approves it by email; the user accepts the
// Cellar Pass Terms; the phone then fills the wines in daily allowances.

export type CellarPassStatus = 'requested' | 'approved' | 'declined' | 'done';

export interface CellarPass {
  id: string;
  cellar_name: string | null;
  wine_count: number;
  bottle_count: number;
  note: string | null;
  status: CellarPassStatus;
  created_at: string;
  approved_at: string | null;
  terms_accepted_at: string | null;
  finished_at: string | null;
  wines_done: number;
  // Wines claimed on day_date (UTC) — today's share of the daily allowance.
  day_date: string | null;
  day_count: number;
}

// Imports bigger than this are offered a Cellar Pass.
export const CELLAR_PASS_MIN_WINES = 50;
// Each Pass fills at most this many wines a day (the database enforces it —
// migration 169; all Passes together are also capped at 100 a day).
export const CELLAR_PASS_WINES_PER_DAY = 40;

// A Pass's numbers for the user: approved, used, still to go, and today's share.
export function cellarPassNumbers(pass: CellarPass) {
  const approved = pass.wine_count ?? 0;
  const used = Math.min(approved, pass.wines_done ?? 0);
  const today = new Date().toISOString().slice(0, 10);
  const usedToday = pass.day_date === today ? (pass.day_count ?? 0) : 0;
  return {
    approved,
    used,
    toGo: Math.max(0, approved - used),
    usedToday,
    leftToday: Math.max(0, CELLAR_PASS_WINES_PER_DAY - usedToday),
  };
}

// One line for alerts: "Your Cellar Pass: 65 approved · 62 used · 3 to go.
// Today: 38 of 40 used, 2 left."
export function cellarPassSummary(pass: CellarPass): string {
  const n = cellarPassNumbers(pass);
  return `Your Cellar Pass: ${n.approved} approved · ${n.used} used · ${n.toGo} to go. Today: ${n.usedToday} of ${CELLAR_PASS_WINES_PER_DAY} used, ${n.leftToday} left.`;
}

const COLUMNS = 'id, cellar_name, wine_count, bottle_count, note, status, created_at, approved_at, terms_accepted_at, finished_at, wines_done, day_date, day_count';

// The user's most recent Pass, or null.
export async function fetchMyCellarPass(userId: string): Promise<CellarPass | null> {
  const { data, error } = await supabase
    .from('cellar_pass_requests')
    .select(COLUMNS)
    .eq('user_id', userId)
    .order('created_at', { ascending: false })
    .limit(1)
    .maybeSingle();
  if (error) throw error;
  return (data as CellarPass | null) ?? null;
}

export async function requestCellarPass(input: {
  cellarName: string | null;
  wineCount: number;
  bottleCount: number;
  note: string | null;
}): Promise<{ pass: CellarPass; existing?: boolean }> {
  const { data, error } = await supabase.functions.invoke('cellar-pass', { body: input });
  if (error) {
    let message = 'Your request could not be sent. Please try again.';
    try {
      const body = await (error as { context?: Response }).context?.json();
      if (body?.message) message = body.message;
    } catch { /* keep the default */ }
    throw new Error(message);
  }
  return data as { pass: CellarPass; existing?: boolean };
}

export async function acceptCellarPassTerms(passId: string): Promise<void> {
  const { error } = await supabase.rpc('cellar_pass_accept_terms', { p_pass: passId });
  if (error) throw error;
}

// How many more wines the phone may fill now (0 = today's allowance is used).
export async function claimCellarPassWines(passId: string, wanted: number): Promise<number> {
  const { data, error } = await supabase.rpc('cellar_pass_claim', { p_pass: passId, p_wanted: wanted });
  if (error) throw error;
  return Number(data) || 0;
}

// Give back wines claimed but never started (the run was stopped part-way), so
// they don't count against the Pass's approved number or today's allowance.
export async function releaseCellarPassWines(passId: string, unused: number): Promise<void> {
  if (unused <= 0) return;
  const { error } = await supabase.rpc('cellar_pass_release', { p_pass: passId, p_unused: unused });
  if (error) throw error;
}

export async function finishCellarPass(passId: string): Promise<void> {
  const { error } = await supabase.rpc('cellar_pass_finish', { p_pass: passId });
  if (error) throw error;
}
