import { create } from 'zustand';
import type { CompareWineInput } from '../api/compareWines';

// The wines picked in Home's Compare Wines pop-up, handed to the /compare screen.
interface CompareState {
  wines: CompareWineInput[];
  // "Compare producers without a specific vintage" (owner, 2026-12-14).
  producers: boolean;
  setWines: (wines: CompareWineInput[], producers?: boolean) => void;
}

export const useCompareStore = create<CompareState>((set) => ({
  wines: [],
  producers: false,
  setWines: (wines, producers = false) => set({ wines, producers }),
}));
