import { create } from 'zustand';
import type { DetectedBottle } from '../api/label';

// A scanned bottle plus where it stood: `positions` are its places in the photo,
// left to right (identical bottles batch into one row with several positions).
export type LineupBottle = DetectedBottle & { positions?: number[] };

// After Add Wines: the rack places the whole lineup from the first slot the
// user taps — positions run left to right from there, and a row's extra
// bottles (`down`) stack below its first slot.
export interface LineupPlanItem { wineId: string; positions: number[]; down: number }
export interface LineupPlan { rackId: string; items: LineupPlanItem[] }
// Wines the lineup added to listings the user already had: told once every
// lineup bottle is placed (or left unplaced).
export interface LineupMergedNote { rackId: string; wineIds: string[]; merged: string[] }

// Holds an in-progress "Add a Lineup" so the scanned list survives leaving the
// scanner (e.g. to re-scan one label) and coming back.
interface LineupState {
  wines: LineupBottle[];
  imageUri: string | null;
  // The rack or fridge the lineup was started from; its bottles wait there to
  // be placed.
  originRackId: string | null;
  // Begin a fresh lineup session for a rack/fridge.
  start: (originRackId: string) => void;
  setLineup: (wines: LineupBottle[], imageUri: string | null) => void;
  // Patch a single detected bottle (used by the lineup edit modal).
  updateBottle: (index: number, patch: Partial<DetectedBottle>) => void;
  clear: () => void;
  // The lineup waiting to be placed (kept after clear()).
  plan: LineupPlan | null;
  setPlan: (plan: LineupPlan | null) => void;
  mergedNote: LineupMergedNote | null;
  setMergedNote: (note: LineupMergedNote | null) => void;
}

export const useLineupStore = create<LineupState>((set) => ({
  wines: [],
  imageUri: null,
  originRackId: null,
  plan: null,
  mergedNote: null,
  start: (originRackId) => set({ wines: [], imageUri: null, originRackId, plan: null, mergedNote: null }),
  setLineup: (wines, imageUri) => set({ wines, imageUri }),
  updateBottle: (index, patch) => set((s) => ({ wines: s.wines.map((b, i) => (i === index ? { ...b, ...patch } : b)) })),
  clear: () => set({ wines: [], imageUri: null, originRackId: null }),
  setPlan: (plan) => set({ plan }),
  setMergedNote: (mergedNote) => set({ mergedNote }),
}));
