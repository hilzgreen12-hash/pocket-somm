import { generatePersonality } from '../api/label';
import { supabase } from '../api/supabase';

// Personality sketches: what's sent to Vinster, how a new sketch is saved, and
// when one is due again. Shared by the sketch screen and the background
// refresher (usePersonalityAutoRefresh), so the two can't drift apart.

export type SketchCategory = 'wine' | 'recipe' | 'alter-ego';

export function sketchTextColumn(cat: SketchCategory): string {
  return cat === 'wine' ? 'last_wine_personality' : cat === 'recipe' ? 'last_recipe_personality' : 'last_alter_ego_personality';
}

type AnyWine = { producer: string | null; wine_name: string; vintage: string | null; region: string | null; created_at?: string | null };
type AnyChosen = {
  producer: string | null; wine_name: string; vintage: string | number | null; region: string | null;
  user_score?: number | null; tasting_note?: string | null; source?: string | null; scan_session_id?: string | null;
  chosen_at?: string | null; reviewed_at?: string | null;
};
type AnyVisit = {
  restaurantName?: string | null; city?: string | null; ratingFood?: number | null; ratingService?: number | null;
  ratingWineList?: number | null; ratingOverall?: number | null; restaurantNote?: string | null; capturedAt?: string | null;
};
type AnyChefSession = { is_starred?: boolean | null; saved_at?: string | null; created_at?: string | null; pairings?: { dishName: string; chefInspiration?: string | null; pairingNotes?: string | null }[] | null };

export interface SketchData {
  preferences: unknown;
  wines: AnyWine[];
  chosenWines: AnyChosen[];
  archive: AnyVisit[];
  chefLabelSessions: AnyChefSession[];
  chefPairingSessions: AnyChefSession[];
}

// Ask Vinster for a sketch. Returns null when it declines (too little signal).
export async function requestSketch(cat: SketchCategory, d: SketchData): Promise<string | null> {
  const wantsWine = cat === 'wine' || cat === 'alter-ego';
  const wantsFood = cat === 'recipe' || cat === 'alter-ego';
  // Reviewed wines carry the richest signal — the user's own score + tasting
  // note (their voice) — so they lead; cellar wines follow.
  const reviewed = d.chosenWines
    .filter((w) => w.user_score != null || (w.tasting_note && w.tasting_note.trim()))
    .map((w) => ({
      producer: w.producer, wine_name: w.wine_name,
      vintage: w.vintage != null ? String(w.vintage) : null, region: w.region,
      score: w.user_score ?? null,
      note: w.tasting_note ? String(w.tasting_note).slice(0, 160) : null,
    }));
  const wineData = wantsWine
    ? [...reviewed, ...d.wines.map((w) => ({ producer: w.producer, wine_name: w.wine_name, vintage: w.vintage, region: w.region, score: null, note: null }))].slice(0, 30)
    : undefined;
  const restaurantData = wantsFood
    ? d.archive
        .filter((a) => (a.restaurantName && a.restaurantName.trim()) || a.ratingOverall != null || a.ratingFood != null)
        .slice(0, 25)
        .map((a) => ({ name: a.restaurantName ?? null, city: a.city ?? null, food: a.ratingFood ?? null, service: a.ratingService ?? null, wineList: a.ratingWineList ?? null, overall: a.ratingOverall ?? null, note: a.restaurantNote ?? null }))
    : undefined;
  const recipeData = wantsFood
    ? d.chefLabelSessions
        .flatMap((s) => (s.pairings ?? []).map((p) => ({ dishName: p.dishName, chefInspiration: p.chefInspiration ?? null, pairingNotes: p.pairingNotes ?? null, isFavourite: !!s.is_starred })))
        .slice(0, 25)
    : undefined;
  const result = await generatePersonality(cat, {
    preferences: d.preferences as Record<string, unknown> | null,
    wines: wineData as any,
    restaurants: restaurantData,
    recipes: recipeData,
  });
  if (result.ready === false || !result.text) return null;
  return result.text;
}

// Save a new sketch: the profile's latest copy plus the archive the You
// carousel scrolls back through. Failures are logged, never thrown — the
// sketch has already been made.
export async function saveSketch(userId: string, cat: SketchCategory, text: string): Promise<string> {
  const now = new Date().toISOString();
  const col = sketchTextColumn(cat);
  const { error: cacheError } = await supabase.from('profiles').upsert({ user_id: userId, [col]: text, [`${col}_at`]: now });
  if (cacheError) console.error('[personality] failed to cache sketch:', cacheError);
  const { error: archiveError } = await supabase.from('personality_sketches').insert({ user_id: userId, category: cat as any, text });
  if (archiveError) console.error('[personality] failed to append sketch to archive:', archiveError);
  return now;
}

// When a sketch is due again (owner, 2026-12-16): at least 30 days since the
// last one AND enough new activity since it. Activity is counted from the
// account's own dates, so reinstalling the app never resets it.
export const SKETCH_AUTO_REFRESH = {
  minDays: 30,
  wineActivity: 8,    // new cellar wines + new reviews + new wine-list picks
  foodActivity: 5,    // new restaurant visits + saved recipes / pairings
  alterEgoActivity: 8, // wine + food together
} as const;

const after = (iso: string | null | undefined, since: number) => {
  if (!iso) return false;
  const t = Date.parse(iso);
  return Number.isFinite(t) && t > since;
};

export function activitySince(d: SketchData, sinceIso: string): { wine: number; food: number } {
  const since = Date.parse(sinceIso);
  const newWines = d.wines.filter((w) => after(w.created_at, since)).length;
  const newReviews = d.chosenWines.filter((c) => (c.user_score != null || (c.tasting_note && c.tasting_note.trim())) && after(c.reviewed_at ?? c.chosen_at, since)).length;
  const newListPicks = new Set(d.chosenWines.filter((c) => c.source !== 'other' && c.scan_session_id && after(c.chosen_at, since)).map((c) => c.scan_session_id)).size;
  const newVisits = d.archive.filter((a) => after(a.capturedAt, since)).length;
  const newRecipes = [...d.chefLabelSessions, ...d.chefPairingSessions].filter((s) => after(s.saved_at ?? s.created_at, since)).length;
  return { wine: newWines + newReviews + newListPicks, food: newVisits + newRecipes };
}

export function sketchDue(cat: SketchCategory, lastAt: string | null, d: SketchData, now = Date.now()): boolean {
  if (!lastAt) return false; // the first sketch is made when the user opens it, once they've earned one
  const last = Date.parse(lastAt);
  if (!Number.isFinite(last) || now - last < SKETCH_AUTO_REFRESH.minDays * 86_400_000) return false;
  const a = activitySince(d, lastAt);
  if (cat === 'wine') return a.wine >= SKETCH_AUTO_REFRESH.wineActivity;
  if (cat === 'recipe') return a.food >= SKETCH_AUTO_REFRESH.foodActivity;
  return a.wine + a.food >= SKETCH_AUTO_REFRESH.alterEgoActivity;
}
