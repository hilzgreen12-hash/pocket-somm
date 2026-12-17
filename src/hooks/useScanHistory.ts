import AsyncStorage from '@react-native-async-storage/async-storage';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import * as Location from 'expo-location';
import { supabase } from '../api/supabase';
import { useAuth } from './useAuth';
import { useWarmLabelThumbs } from './useLabelImageUrl';
import type { ExtractedWine, RecommendationResponse } from '../types/wine';
import { normaliseCity } from '../utils/city';
import { deleteScanSession } from '../api/restaurantSessions';

const STORAGE_KEY = 'vinster_scan_history';
const MAX_LOCAL = 3;

// Per-user storage key for the "View Last Result" cache. Scoping by user id
// means a user's last results PERSIST across signing out and back in and
// across app updates (AsyncStorage survives both), while still keeping one
// account's results from showing under another on a shared device. The
// account-switch cleanup in useAuth only wipes the legacy base key, so these
// scoped keys are left intact. Signed-out scans fall back to the base key.
export function scanHistoryKey(userId: string | null | undefined): string {
  return userId ? `${STORAGE_KEY}_${userId}` : STORAGE_KEY;
}

interface ScanHistoryItem {
  id: string;
  savedAt: string;
  extractedWines: ExtractedWine[];
  recommendation: RecommendationResponse;
  savedToAccount: boolean;
  city?: string | null;
  restaurantName?: string | null;
  sessionId?: string;
}

// A scan_sessions row as the Review tab sees it. Every wine-list scan has one;
// it shows as a restaurant visit once the user names, rates or adds to it (see
// isRestaurantVisit). Visits added by hand are rows with no scan.
export interface RestaurantVisit {
  id: string;
  capturedAt: string;
  extractedWines: ExtractedWine[];
  recommendation: RecommendationResponse;
  city: string | null;
  restaurantName: string | null;
  restaurantNote: string | null;
  ratingFood: number | null;
  ratingService: number | null;
  ratingWineList: number | null;
  ratingOverall: number | null;
  ratingValue: number | null;
  ratingAtmosphere: number | null;
  ratingGlassware: number | null;
  isFavourite: boolean;
  // Storage path of the restaurant-visit photo (migration 088), or null.
  restaurantPhotoPath: string | null;
}

async function readLocal(userId: string | null | undefined): Promise<ScanHistoryItem[]> {
  try {
    const raw = await AsyncStorage.getItem(scanHistoryKey(userId));
    return raw ? JSON.parse(raw) : [];
  } catch {
    return [];
  }
}

async function writeLocal(userId: string | null | undefined, items: ScanHistoryItem[]) {
  await AsyncStorage.setItem(scanHistoryKey(userId), JSON.stringify(items));
}

// A STABLE local id for a scan, derived from its content — so the mount-time
// cacheScanLocally write and the later autoSave write for the SAME scan collapse
// into one entry instead of two (both previously used Date.now(), so the same
// scan showed twice in local "View Last Result" history).
function localScanKey(rec: RecommendationResponse, wines: ExtractedWine[]): string {
  const first = wines[0];
  return ['ls', wines.length, first?.producer ?? '', first?.name ?? '', (rec.summary ?? '').slice(0, 24)]
    .join('|').toLowerCase();
}

// Caches a fresh scan to local AsyncStorage only (no Supabase, no GPS).
// Fires on result render so View Last Result always works inside the
// session, regardless of whether the user has tapped Save to Archive.
export async function cacheScanLocally(userId: string | null | undefined, input: { extractedWines: ExtractedWine[]; recommendation: RecommendationResponse; restaurantName?: string | null; city?: string | null }) {
  const newItem: ScanHistoryItem = {
    id: localScanKey(input.recommendation, input.extractedWines),
    savedAt: new Date().toISOString(),
    extractedWines: input.extractedWines,
    recommendation: input.recommendation,
    savedToAccount: false,
    city: input.city ?? null,
    restaurantName: input.restaurantName ?? null,
  };
  const existing = await readLocal(userId);
  const updated = [newItem, ...existing.filter((e) => e.id !== newItem.id)].slice(0, MAX_LOCAL);
  await writeLocal(userId, updated);
}

// Update the locally cached scan backed by a given scan_sessions row (the
// restaurant named later, or an alternative set of picks), so View Last Result
// and Recent Scans replay what the user actually ended up with.
export async function updateLocalScan(userId: string | null | undefined, sessionId: string, patch: Partial<ScanHistoryItem>) {
  const existing = await readLocal(userId);
  if (!existing.some((e) => e.sessionId === sessionId)) return;
  await writeLocal(userId, existing.map((e) => (e.sessionId === sessionId ? { ...e, ...patch } : e)));
}

// Keep a scan's saved picks in step with the alternative set the user asked for.
export async function saveScanRecommendation(userId: string | null | undefined, sessionId: string, recommendation: RecommendationResponse) {
  await supabase.from('scan_sessions').update({ recommendation }).eq('id', sessionId);
  await updateLocalScan(userId, sessionId, { recommendation });
}

export function useScanHistory() {
  const { session } = useAuth();
  const qc = useQueryClient();

  const { data: history = [] } = useQuery<ScanHistoryItem[]>({
    queryKey: ['scan-history', session?.user.id ?? null],
    queryFn: () => readLocal(session?.user.id ?? null),
  });

  const { data: archive = [], isLoading: archiveLoading, error: archiveError, refetch: refetchArchive } = useQuery<RestaurantVisit[]>({
    queryKey: ['scan-archive', session?.user.id],
    enabled: !!session,
    // No refetch on every mount (owner speed sweep, 2026-12-17): it downloaded
    // every visit's full wine list + recommendation each time a screen opened.
    // Every write (results, restaurant review, photos, manual visits, deletes,
    // linked reviews) invalidates 'scan-archive', and the 60s default staleTime
    // refreshes anything older on open.
    queryFn: async () => {
      const userId = session?.user.id;
      if (!userId) return [];
      // Paged: a single request stops at the ~1000-row cap and older visits
      // would silently drop off. id breaks captured_at ties so pages are stable.
      const PAGE = 500;
      const data: any[] = [];
      for (let from = 0; ; from += PAGE) {
        const { data: page, error } = await supabase
          .from('scan_sessions')
          .select('id, captured_at, extracted_wines, recommendation, city, restaurant_name, restaurant_note, rating_food, rating_service, rating_wine_list, rating_overall, rating_value, rating_atmosphere, rating_glassware, is_favourite, restaurant_photo_path')
          .eq('user_id', userId)
          .order('captured_at', { ascending: false })
          .order('id', { ascending: true })
          .range(from, from + PAGE - 1);
        if (error) throw error;
        const rows = page ?? [];
        data.push(...rows);
        if (rows.length < PAGE) break;
      }
      return data.map((row: any) => ({
        id: row.id,
        capturedAt: row.captured_at,
        extractedWines: row.extracted_wines as ExtractedWine[],
        recommendation: row.recommendation as RecommendationResponse,
        city: row.city ?? null,
        restaurantName: row.restaurant_name ?? null,
        restaurantNote: row.restaurant_note ?? null,
        ratingFood: row.rating_food ?? null,
        ratingService: row.rating_service ?? null,
        ratingWineList: row.rating_wine_list ?? null,
        ratingOverall: row.rating_overall ?? null,
        ratingValue: row.rating_value ?? null,
        ratingAtmosphere: row.rating_atmosphere ?? null,
        ratingGlassware: row.rating_glassware ?? null,
        isFavourite: row.is_favourite ?? false,
        restaurantPhotoPath: row.restaurant_photo_path ?? null,
      }));
    },
  });
  // Restaurant photos for the Review tab's restaurant carousel.
  useWarmLabelThumbs(archive, (v) => v.restaurantPhotoPath, 8);

  const autoSave = useMutation({
    // cityOverride (Find Online): the list came from the web, so the phone's
    // location says nothing about the restaurant — use the town the user typed
    // (or none) and skip GPS entirely.
    mutationFn: async ({ extractedWines, recommendation, restaurantNameOverride, cityOverride }: { extractedWines: ExtractedWine[]; recommendation: RecommendationResponse; restaurantNameOverride?: string | null; cityOverride?: string | null }) => {
      // Surface a clear failure when the auth token hasn't hydrated yet —
      // previously this branch silently skipped the Supabase insert, so the
      // user saw "Saved ✓" but the archive query found nothing.
      if (!session) {
        throw new Error('Sign in to save to archive — your save did not reach the cloud.');
      }
      const now = new Date().toISOString();

      let city: string | null = null;
      let restaurantName: string | null = null;
      let latitude: number | null = null;
      let longitude: number | null = null;
      if (cityOverride !== undefined) city = cityOverride ? normaliseCity(cityOverride) : null;
      else try {
        let { status } = await Location.getForegroundPermissionsAsync();
        if (status !== 'granted') {
          const req = await Location.requestForegroundPermissionsAsync();
          status = req.status;
        }
        if (status === 'granted') {
          // High accuracy + reject a coarse/stale fix. A low-accuracy network
          // fix (or a cached one from an earlier location, e.g. the airport) can
          // reverse-geocode to a town kilometres away — the cause of two wines
          // from the same lunch landing under different cities (Ferno vs
          // Novello). When the fix isn't precise and recent, we leave the city
          // blank rather than stamp a wrong one; it's editable in the library.
          const pos = await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.High });
          const accuracyM = pos.coords.accuracy ?? Number.POSITIVE_INFINITY;
          const ageMs = Date.now() - (pos.timestamp ?? Date.now());
          if (accuracyM <= 2000 && ageMs <= 120000) {
            latitude = pos.coords.latitude;
            longitude = pos.coords.longitude;
            const [geo] = await Location.reverseGeocodeAsync({ latitude: pos.coords.latitude, longitude: pos.coords.longitude });
            if (geo) {
              const rawCity = geo.city ?? geo.subregion ?? geo.region ?? null;
              city = rawCity ? normaliseCity(rawCity) : null;
              // Deliberately DON'T derive a venue/restaurant name from reverse-
              // geocoding. It returns the NEAREST business (e.g. "Porte Noire"),
              // which is frequently not where the user is — and it was silently
              // stamping venues onto scans and the wine reviews saved from them
              // that the user never typed. The venue is left blank for the user to
              // fill in; a user-typed name (restaurantNameOverride) still applies.
            }
          }
        }
      } catch { /* location unavailable */ }

      // User-typed restaurant name takes precedence over the GPS-derived one
      // since the user knows the establishment better than reverse geocoding.
      if (restaurantNameOverride !== undefined && restaurantNameOverride !== null) {
        const trimmed = restaurantNameOverride.trim();
        restaurantName = trimmed.length > 0 ? trimmed : restaurantName;
      }

      let sessionId: string | undefined;
      const { data: inserted, error: insertError } = await supabase
        .from('scan_sessions')
        .insert({
          user_id: session.user.id,
          captured_at: now,
          extracted_wines: extractedWines,
          recommendation,
          city,
          latitude,
          longitude,
          restaurant_name: restaurantName,
          image_path: null,
          preferences_snapshot: null,
        })
        .select('id')
        .single();
      if (insertError) {
        // Surface the failure so the UI can fall out of "Saved ✓" — the
        // local AsyncStorage write below is skipped to avoid a misleading
        // success state. Include code + details to help diagnose RLS or
        // schema issues that just say "permission denied" otherwise.
        const detail = [insertError.code, insertError.message, insertError.details]
          .filter(Boolean)
          .join(' — ');
        throw new Error(`scan_sessions insert failed: ${detail || 'unknown error'}`);
      }
      if (!inserted?.id) {
        // Should never happen because .single() throws on missing row, but
        // belt-and-braces — if we got here without an inserted id the row
        // wasn't actually written.
        throw new Error('scan_sessions insert returned no row id');
      }
      sessionId = inserted.id;

      // Verify the inserted row is selectable under the same auth
      // context. If the insert succeeded but the row isn't returned by
      // a SELECT, that's an RLS read-side issue we want surfaced
      // explicitly — otherwise the user sees a successful save and an
      // empty archive (the bug we're chasing).
      const { data: verify, error: verifyError } = await supabase
        .from('scan_sessions')
        .select('id')
        .eq('id', sessionId)
        .maybeSingle();
      if (verifyError) {
        throw new Error(`scan_sessions verify failed: ${verifyError.message}`);
      }
      if (!verify) {
        throw new Error(`scan_sessions row ${sessionId} not visible after insert — RLS read policy may be rejecting your own rows.`);
      }

      // NB: we deliberately DON'T auto-set a photo from the scanned wine-list
      // image any more. Cropping the list's top strip in as restaurant_photo_path
      // (a) put a photo of the menu — not the night — on the Recent Scans / Recent
      // Reviews card, and (b) made the "+ Add Image / + Add Photo" flow think a
      // photo already existed, so the user couldn't add their own. The photo now
      // stays empty until the user adds one via that flow (take / upload / find).

      const newItem: ScanHistoryItem = {
        id: localScanKey(recommendation, extractedWines),
        savedAt: now,
        extractedWines,
        recommendation,
        savedToAccount: !!session,
        city,
        restaurantName,
        sessionId,
      };
      const existing = await readLocal(session.user.id);
      // Keep a restaurant name the mount-time entry already had (a Find Online
      // restaurant) rather than overwriting it with this save's blank one.
      const earlier = existing.find((e) => e.id === newItem.id);
      if (!newItem.restaurantName && earlier?.restaurantName) newItem.restaurantName = earlier.restaurantName;
      // Dedupe against the mount-time cacheScanLocally entry for this same scan.
      const updated = [newItem, ...existing.filter((e) => e.id !== newItem.id)].slice(0, MAX_LOCAL);
      await writeLocal(session.user.id, updated);
      return updated;
    },
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['scan-history'] });
      qc.invalidateQueries({ queryKey: ['scan-archive'] });
      // history tab uses a separate query key; invalidate it too so newly
      // saved scans appear without an app restart
      qc.invalidateQueries({ queryKey: ['scan-sessions'] });
    },
  });

  // Delete a visit (its scan_sessions row and photo). Its wines stay in Your
  // Wine Reviews, unlinked — hence the chosen-wines refresh.
  const deleteVisit = useMutation({
    mutationFn: async (id: string) => {
      if (!session) throw new Error('Sign in required');
      await deleteScanSession(id);
    },
    // Optimistically drop the row so a long-press delete is instant.
    onMutate: async (id: string) => {
      const key = ['scan-archive', session?.user.id];
      await qc.cancelQueries({ queryKey: key });
      const previous = qc.getQueryData(key);
      qc.setQueryData(key, (old: RestaurantVisit[] | undefined) =>
        Array.isArray(old) ? old.filter((it) => it.id !== id) : old,
      );
      return { previous, key };
    },
    onError: (_err, _id, ctx) => {
      if (ctx?.key) qc.setQueryData(ctx.key, ctx.previous);
    },
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['scan-archive'] });
      qc.invalidateQueries({ queryKey: ['scan-sessions'] });
      qc.invalidateQueries({ queryKey: ['chosen-wines', session?.user.id] });
      // Its matched lineups were unmatched (deleteScanSession).
      qc.invalidateQueries({ queryKey: ['lineup-archives'] });
      qc.invalidateQueries({ queryKey: ['lineup'] });
    },
  });

  return { history, archive, archiveLoading, archiveError, refetchArchive, autoSave, deleteVisit };
}
