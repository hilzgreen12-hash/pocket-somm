import { useRef, useState } from 'react';
import { router } from 'expo-router';
import { useQueryClient } from '@tanstack/react-query';
import { useAuth } from '../../../hooks/useAuth';
import { invalidateCellarViews } from '../../../hooks/useCellar';
import { useRackStore } from '../../../stores/rackStore';
import { getCellarWineById, updateCellarWine, deleteCellarWine } from '../../../api/cellar';
import { clearSlotOfWine, assignSlots } from '../../../api/racks';
import { addLocationPlacement, moveBottlesToLocation, fetchPlacementsForWine, placedCount } from '../../../api/placements';
import { noteAwaitingForBin } from '../../../services/binMoves';
import { removeWineFromFilter } from '../../../api/customFilters';
import { evictCachedLabel } from '../../../api/labelImageCache';
import { archiveBottles, archiveDateIso } from '../../../services/archiveNight';
import { releaseHomeBottles, releaseLeavingBottles, loosenBottlesFor } from '../../../services/moveBottles';
import { rackRoomFor, confirmRackRoom } from '../../../services/rackMoves';
import { formatWineTitle } from '../../../utils/wineTitle';
import { showAlert } from '../../AppAlert';
import type { CellarWine } from '../../../types/wine';
import type { ArchiveSource, MoveDestination, WineCardData } from './useWineCardData';
import { usePlaceInLocation } from './usePlaceInLocation';

// The rack slot the card was opened from (tapping a bottle in a rack).
export type TappedSlot = { rackId: string; row: number; col: number };

const errorText = (err: unknown) => (err instanceof Error ? err.message : 'Please try again.');

// Everything the card does to a wine's bottles: add, move, place, archive and
// delete. Each action reads the wine fresh where counts matter and refreshes
// every cellar view after.
export function useBottleActions(wine: CellarWine, data: WineCardData, opts: { tappedSlot: TappedSlot | null; onDeleted: () => void }) {
  const qc = useQueryClient();
  const { session } = useAuth();
  const userId = session?.user.id;
  const [working, setWorking] = useState(false);
  const [moving, setMoving] = useState(false);
  const place = usePlaceInLocation(data);
  // The Location filter an archive was scoped to: the wine leaves that filter.
  const archiveFilterRef = useRef<string | null>(null);
  const tappedSlotUsedRef = useRef(false);

  const refresh = () => {
    invalidateCellarViews(qc);
    void qc.invalidateQueries({ queryKey: ['cellar-locations'] });
  };

  // The bottle the user tapped to open the card leaves first: its slot is freed
  // (so it becomes loose, and the archive/delete then takes loose bottles
  // first). Used once, and only while the slot still holds this wine.
  async function freeTappedSlot(): Promise<boolean> {
    const slot = opts.tappedSlot;
    if (!slot || tappedSlotUsedRef.current) return false;
    tappedSlotUsedRef.current = true;
    return clearSlotOfWine(slot.rackId, slot.row, slot.col, wine.id);
  }

  // The archive/delete failed after the tapped slot was freed: put the bottle
  // back in its slot (only while the wine is live and still has a loose bottle
  // for it — a part-done removal must not be re-placed), and let it be used
  // again on retry.
  async function restoreTappedSlot() {
    const slot = opts.tappedSlot;
    tappedSlotUsedRef.current = false;
    if (!slot) return;
    try {
      const fresh = await getCellarWineById(wine.id);
      if (!fresh || fresh.archived_at) return;
      if ((fresh.quantity ?? 0) - placedCount(await fetchPlacementsForWine(wine.id)) <= 0) return;
      await assignSlots(slot.rackId, [{ row: slot.row, col: slot.col }], wine.id);
    } catch {
      // Best effort: the bottle stays loose in Your Full Cellar List.
    }
  }

  // A wine filed under more than one Location filter: ask which one the
  // bottles are being removed from first.
  function chooseArchiveFilter(then: () => void) {
    const tagged = data.locations.filter((l) => l.wineIds.includes(wine.id));
    if (tagged.length <= 1) {
      archiveFilterRef.current = tagged[0]?.id ?? null;
      then();
      return;
    }
    showAlert({
      title: 'Remove from which location?',
      body: 'This wine is filed under more than one location.',
      buttons: [
        ...tagged.map((l) => ({ text: l.name, onPress: () => { archiveFilterRef.current = l.id; then(); } })),
        { text: 'Cancel', style: 'cancel' as const },
      ],
    });
  }

  async function archive(input: { count: number; date: string; note: string; source: ArchiveSource | null }) {
    if (working) return;
    setWorking(true);
    let fromTappedSlot = false;
    try {
      fromTappedSlot = await freeTappedSlot();
      const { archived, archivedWineId } = await archiveBottles(wine.id, input.count, input.date, {
        fromUnit: fromTappedSlot ? undefined : input.source?.unit ?? undefined,
        note: input.note || undefined,
      });
      if (archived === 0 || !archivedWineId) throw new Error('This wine is no longer in your cellar. Go back and try again.');
      // Every bottle went: the row itself is now the archive record.
      const whole = archivedWineId === wine.id;
      const filterId = archiveFilterRef.current;
      archiveFilterRef.current = null;
      if (filterId) await removeWineFromFilter(filterId, wine.id);
      if (whole && userId) {
        // Move the row from the live cellar to the archive in the cache straight
        // away: the card keeps showing it (now archived) and a fresh add can't
        // match it as a duplicate while the refetch lands.
        const now = { ...wine, archived_at: archiveDateIso(input.date), archive_note: input.note || null };
        qc.setQueryData<CellarWine[]>(['cellar', userId], (old) => (old ?? []).filter((w) => w.id !== wine.id));
        qc.setQueryData<CellarWine[]>(['cellar-archive', userId], (old) => [now, ...(old ?? []).filter((w) => w.id !== wine.id)]);
      }
      refresh();
      const wineLine = formatWineTitle({ producer: wine.producer, wineName: wine.wine_name, region: wine.region, vintage: wine.vintage });
      showAlert({
        title: 'Wine Archived',
        body: `${wineLine}\n\n${archived} bottle${archived === 1 ? ' has' : 's have'} been moved from your cellar to your archive.`,
        buttons: whole
          ? [
            // The whole row is now the archive record, so this card shows it.
            { text: 'View In Archive' },
            { text: 'Done', style: 'cancel', onPress: () => router.back() },
          ]
          : [
            { text: 'View In Archive', onPress: () => void openArchiveCopy(archivedWineId) },
            { text: 'Done', style: 'cancel' },
          ],
      });
    } catch (err) {
      if (fromTappedSlot) await restoreTappedSlot();
      refresh();
      showAlert({ title: 'Could not archive', body: errorText(err) });
    } finally {
      setWorking(false);
    }
  }

  // A part-archive's new copy isn't in the archive cache until the refetch
  // lands; seeded first, its card opens straight away instead of flashing
  // "Wine not found".
  async function openArchiveCopy(id: string) {
    const copy = await getCellarWineById(id).catch(() => null);
    if (copy && userId) {
      qc.setQueryData<CellarWine[]>(['cellar-archive', userId], (old) => [copy, ...(old ?? []).filter((w) => w.id !== id)]);
    }
    router.push(`/cellar/${id}`);
  }

  // Delete `count` bottles. All of them deletes the row — and the reviews stored
  // on it; fewer frees that many from storage first, then lowers the count. An
  // archived wine's card stands for its whole line in Your Cellar Archive, so
  // every entry of that line goes, as deleting the line from the archive does.
  async function deleteBottles(count: number) {
    if (working) return;
    setWorking(true);
    let freedTapped = false;
    try {
      // Whole-wine delete is decided on a fresh read, not the cached count: if
      // bottles were added meanwhile, only the chosen count goes (owner bug
      // sweep 2026-12-11).
      const wholeLine = !!wine.archived_at || (count >= wine.quantity && await (async () => {
        const now = await getCellarWineById(wine.id);
        if (!now || now.archived_at) throw new Error('This wine is no longer in your cellar. Go back and try again.');
        return count >= now.quantity;
      })());
      if (wholeLine) {
        const ids = new Set(wine.archived_at ? data.archiveLine.map((r) => r.id) : [wine.id]);
        for (const id of ids) await deleteCellarWine(id);
        evictCachedLabel(wine.label_image_path);
        // Gone from the caches at once, so a fresh add can never match it.
        if (userId) {
          for (const key of ['cellar', 'cellar-archive']) {
            qc.setQueryData<CellarWine[]>([key, userId], (old) => (old ?? []).filter((w) => !ids.has(w.id)));
          }
        }
        refresh();
        opts.onDeleted();
        return;
      }
      freedTapped = await freeTappedSlot();
      const fresh = await getCellarWineById(wine.id);
      if (!fresh || fresh.archived_at) throw new Error('This wine is no longer in your cellar. Go back and try again.');
      if (count >= fresh.quantity) throw new Error('The number of bottles has changed. Please try again.');
      // Free the leaving bottles' storage BEFORE lowering the count (see releaseLeavingBottles).
      await releaseLeavingBottles(wine.id, fresh.quantity, count);
      await updateCellarWine(wine.id, { quantity: fresh.quantity - count });
      refresh();
    } catch (err) {
      if (freedTapped) await restoreTappedSlot();
      refresh();
      showAlert({ title: 'Could not delete', body: errorText(err) });
    } finally {
      setWorking(false);
    }
  }

  // Add bottles to Your Full Cellar List (unplaced), a bin (flagged to place there)
  // or an alt cellar (placed there), then open that bin or cellar.
  async function addBottles(dest: { kind: 'list' | 'bin' | 'location'; id: string | null }, count: number) {
    const fresh = await getCellarWineById(wine.id);
    if (!fresh) throw new Error('This wine is no longer in your cellar.');
    await updateCellarWine(wine.id, {
      quantity: fresh.quantity + count,
      ...(dest.kind === 'bin' ? { awaiting_placement: true, awaiting_placement_unit_id: dest.id } : {}),
    });
    if (dest.kind === 'location' && dest.id) await addLocationPlacement(wine.id, dest.id, null, count);
    // The bin files only these, not other loose bottles (owner bug sweep 2026-12-11).
    if (dest.kind === 'bin' && dest.id) noteAwaitingForBin(wine.id, dest.id, count);
    refresh();
    if (dest.kind === 'bin') router.push(`/cellar/bin/${dest.id}?highlight=${wine.id}`);
    if (dest.kind === 'location') router.push(`/cellar/storage-location/${dest.id}?highlight=${wine.id}`);
  }

  // Move home bottles (never external ones, never ones already there). An alt
  // cellar takes them directly; a rack, fridge or bin gets them loose and
  // flagged, then its screen places them; Your Full Cellar List unplaces them.
  async function move(dest: MoveDestination, requested: number) {
    if (moving) return;
    const n = Math.min(requested, data.movableTo(dest));
    if (n <= 0) return;
    setMoving(true);
    try {
      // One server step per move (mig 179): the database re-reads the wine and
      // refuses an archived one, so no separate fetch first (owner, 2026-12-16:
      // moves must be instant).
      let ready = n;
      if (dest.kind === 'location' && dest.id) {
        await moveBottlesToLocation(wine, dest.id, n);
      } else if (dest.kind === 'list') {
        // Clears the awaiting flag itself when every bottle moved.
        await releaseHomeBottles(wine.id, n, data.externalIds);
      } else if (dest.id) {
        // A rack or fridge only takes as many as it has free slots for; the
        // rest stay where they are.
        const sending = dest.kind === 'rack'
          ? await confirmRackRoom(await rackRoomFor(dest.id, wine.bottle_size_ml ?? 750), n, 'stay where they are')
          : n;
        if (sending === 0) return;
        // Frees them and flags them awaiting placement there, in one step.
        ready = await loosenBottlesFor(wine.id, wine.quantity, sending, data.externalIds, { kind: dest.kind, id: dest.id });
        // The bin files only the bottles sent, not every loose one (owner bug sweep 2026-12-11).
        if (dest.kind === 'bin') noteAwaitingForBin(wine.id, dest.id, ready);
      }
      refresh();
      // The card's own split is fetched fresh before the card confirms, so it
      // never shows the old numbers (owner, 2026-12-07). A move to a storage
      // screen leaves the card, so that one doesn't wait.
      const split = qc.refetchQueries({ queryKey: ['placements', wine.id] }).catch(() => {});
      if (dest.kind === 'list') await split;
      if (dest.kind === 'rack') router.push(`/cellar/rack/${dest.id}?placeWine=${wine.id}&placeLimit=${ready}`);
      else if (dest.kind === 'bin') router.push(`/cellar/bin/${dest.id}?highlight=${wine.id}`);
      else if (dest.kind === 'location') router.push(`/cellar/storage-location/${dest.id}?highlight=${wine.id}`);
      else showAlert({ title: 'Moved', body: `${n} ${n === 1 ? 'bottle is' : 'bottles are'} now in your Full Cellar List, not yet placed.` });
    } catch (err) {
      refresh();
      showAlert({ title: 'Could not move bottles', body: errorText(err) });
    } finally {
      setMoving(false);
    }
  }

  // Add Bottles → "Add New Location": set the storage up first. A new rack or
  // fridge carries the wine, so its grid asks where to place the new bottles.
  function addToNewLocation() {
    const newRack = (type: 'rack' | 'fridge') => {
      const store = useRackStore.getState();
      store.setPendingWineId(wine.id);
      store.setPendingAddMode(true);
      store.setPendingStorageType(type);
      router.push('/cellar/rack/new');
    };
    showAlert({
      title: 'What Kind of Storage Location?',
      body: 'Set up the new location, then place your bottles in it.',
      buttons: [
        { text: 'Rack', onPress: () => newRack('rack') },
        { text: 'Fridge', onPress: () => newRack('fridge') },
        { text: 'Bin (diamonds)', onPress: () => router.push('/cellar/bin/new') },
        { text: 'Alt Cellar', onPress: () => router.push('/cellar/storage-location/new') },
        { text: 'Cancel', style: 'cancel' as const },
      ],
    });
  }

  return {
    working,
    moving,
    archive,
    deleteBottles,
    addBottles,
    move,
    openPlaceMenu: () => place.openPlaceMenu(wine, data.placements, addToNewLocation),
    addToNewLocation,
    chooseArchiveFilter,
    placeSheet: place.placeSheet,
    packagingLocationId: place.packaging?.locationId ?? null,
    closePackaging: place.closePackaging,
  };
}

export type BottleActions = ReturnType<typeof useBottleActions>;
