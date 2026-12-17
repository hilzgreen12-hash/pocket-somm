import { router } from 'expo-router';
import { supabase } from '../api/supabase';
import { fetchPlacementsForWine } from '../api/placements';

// Open a cellar wine where it's kept (owner, 2026-12-17 — from Serve's
// Complementary Wine Pairings): a rack or fridge with the bottle highlighted,
// its bin cell, or the home alt cellar it's in (highlighted). Not placed at
// home — unplaced, or only in external storage — opens Your Full Cellar List
// showing just that wine. Never generates Wine Intel on the way.
export async function openWhereStored(wineId: string): Promise<void> {
  const list = `/cellar/list?wine=${wineId}`;
  try {
    const mine = (await fetchPlacementsForWine(wineId)).filter((p) => (p.quantity ?? 0) > 0);
    const rack = mine.find((p) => p.kind === 'rack' && p.rack_id);
    if (rack) { router.push(`/cellar/rack/${rack.rack_id}?highlight=${wineId}` as any); return; }
    const cell = mine.find((p) => p.kind === 'bin' && p.bin_cell_id);
    if (cell) { router.push(`/cellar/bin/cell/${cell.bin_cell_id}` as any); return; }
    const locIds = Array.from(new Set(mine.filter((p) => p.kind === 'location' && p.storage_location_id).map((p) => p.storage_location_id!)));
    if (locIds.length) {
      // External storage isn't "at home" — those go to the list instead.
      const { data } = await supabase.from('storage_locations').select('id, is_external').in('id', locIds);
      const home = (data ?? []).find((l: { id: string; is_external: boolean | null }) => !l.is_external);
      if (home) { router.push(`/cellar/storage-location/${home.id}?highlight=${wineId}` as any); return; }
    }
  } catch { /* fall through to the list */ }
  router.push(list as any);
}
