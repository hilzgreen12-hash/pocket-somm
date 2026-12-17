import { useEffect, useState } from 'react';
import { Modal, View, Text, TextInput, TouchableOpacity, ScrollView, StyleSheet, Platform, Pressable, Keyboard } from 'react-native';
import { KeyboardAvoidingView } from 'react-native-keyboard-controller';
import { Ionicons } from '@expo/vector-icons';
import { colors, spacing } from '../../../constants/theme';
import { fonts } from '../../../constants/fonts';
import { wineHeaderLine } from '../../../utils/wineHeader';
import { noteAwaitingForBin } from '../../../services/binMoves';
import { router } from 'expo-router';
import { useQueryClient } from '@tanstack/react-query';
import { invalidateCellarViews } from '../../../hooks/useCellar';
import { updateCellarWine } from '../../../api/cellar';
import { fetchPlacementsForWine, placedCount, addLocationPlacement, type CellarPlacement } from '../../../api/placements';
import { addWinesToFilter, type CustomFilter } from '../../../api/customFilters';
import { showAlert } from '../../AppAlert';
import type { CellarWine, StorageLocation, WineRack } from '../../../types/wine';

const errorText = (err: unknown) => (err instanceof Error ? err.message : 'Please try again.');

export type PlaceDestinations = {
  racks: WineRack[];
  bins?: WineRack[];                  // wine bins (diamonds)
  homeLocations: StorageLocation[];   // alt cellars at home — never external ones
  locations: CustomFilter[];          // Cellar List Location filters (tags)
};

// "Add to Location", shared by the wine card and the Cellar List's long-press
// pop-up: place a wine's loose bottles in a rack, fridge or bin, file them in a
// home alt cellar, or tag a Location filter.
export function usePlaceInLocation(dest: PlaceDestinations) {
  const qc = useQueryClient();
  // A wine just filed into an alt cellar → "How is this wine packaged?"
  const [packaging, setPackaging] = useState<{ wineId: string; locationId: string } | null>(null);

  const refresh = () => {
    invalidateCellarViews(qc);
    void qc.invalidateQueries({ queryKey: ['cellar-locations'] });
  };

  // Loose bottles, from a fresh read — a stale count would let a rack offer more
  // slots than there are bottles to place.
  async function looseNow(wine: CellarWine, known: CellarPlacement[]): Promise<number> {
    const pls = await fetchPlacementsForWine(wine.id).catch(() => known);
    return Math.max(0, (wine.quantity ?? 0) - placedCount(pls));
  }

  // A rack or fridge opens its grid in select-slots mode, capped at the loose count.
  async function placeInRack(wine: CellarWine, known: CellarPlacement[], rackId: string, count?: number) {
    const loose = await looseNow(wine, known);
    if (loose <= 0) {
      showAlert({ title: 'All placed', body: 'Every bottle of this wine is already placed in your cellar.' });
      return;
    }
    router.push(`/cellar/rack/${rackId}?placeWine=${wine.id}&placeLimit=${Math.min(loose, count ?? loose)}`);
  }

  // A bin works as Move Bottles → bin does: the loose bottles are flagged to
  // wait for this bin, and its screen asks which diamond they go in.
  async function placeInBin(wine: CellarWine, known: CellarPlacement[], binId: string, count?: number) {
    try {
      const loose = await looseNow(wine, known);
      if (loose <= 0) {
        showAlert({ title: 'All placed', body: 'Every bottle of this wine is already placed in your cellar.' });
        return;
      }
      await updateCellarWine(wine.id, { awaiting_placement: true, awaiting_placement_unit_id: binId });
      // Only the bottles chosen get filed in the bin.
      if (count != null && count < loose) noteAwaitingForBin(wine.id, binId, count);
      refresh();
      router.push(`/cellar/bin/${binId}?highlight=${wine.id}`);
    } catch (err) {
      showAlert({ title: 'Could not add to location', body: errorText(err) });
    }
  }

  // Bottles already in racks, bins or other cellars stay where they are.
  async function fileInLocation(wine: CellarWine, known: CellarPlacement[], locationId: string, count?: number) {
    try {
      const loose = await looseNow(wine, known);
      if (loose <= 0) {
        showAlert({ title: 'Already placed', body: 'Every bottle of this wine is already filed in your storage.' });
        return;
      }
      const n = Math.min(loose, count ?? loose);
      await addLocationPlacement(wine.id, locationId, null, n);
      if (wine.awaiting_placement && n >= loose) await updateCellarWine(wine.id, { awaiting_placement: false, awaiting_placement_unit_id: null });
      refresh();
      setPackaging({ wineId: wine.id, locationId });
    } catch (err) {
      showAlert({ title: 'Could not add to location', body: errorText(err) });
    }
  }

  // A Location filter is a tag — no physical placement.
  async function tagWithFilter(wine: CellarWine, filterId: string) {
    try {
      await addWinesToFilter(filterId, [wine.id]);
      void qc.invalidateQueries({ queryKey: ['cellar-locations'] });
      showAlert({ title: 'Added to location', body: `Filed under ${dest.locations.find((l) => l.id === filterId)?.name ?? 'the location'}.` });
    } catch (err) {
      showAlert({ title: 'Could not add to location', body: errorText(err) });
    }
  }

  // "Add To Location" pop-up (owner, 2026-12-16): the wine and vintage, "How
  // many bottles should Vinster move?" when more than one is loose, then the
  // home storage list. `known` is the wine's placements as last loaded, used if
  // the fresh read fails. `onAddNew` (the wine card) offers "+ Add New Location"
  // — the same way in as Add Bottles — so it's never a dead end (2026-12-07).
  const [menu, setMenu] = useState<{ wine: CellarWine; known: CellarPlacement[]; loose: number; onAddNew?: () => void } | null>(null);
  const [countText, setCountText] = useState('1');
  useEffect(() => { if (menu) setCountText(String(Math.max(1, menu.loose))); }, [menu]);

  function openPlaceMenu(wine: CellarWine, known: CellarPlacement[], onAddNew?: () => void) {
    const any = dest.racks.length + (dest.bins ?? []).length + dest.homeLocations.length + dest.locations.length;
    const addNew = onAddNew ? [{ text: '+Add a New Location', style: 'gold' as const, onPress: () => setTimeout(onAddNew, 250) }] : [];
    if (any === 0) {
      showAlert({
        title: 'No locations yet',
        body: onAddNew
          ? 'Set up a rack, fridge, bin or alt cellar, then place your bottles in it.'
          : 'Create a rack, fridge or home storage location first, then you can add wines to it.',
        buttons: onAddNew ? [...addNew, { text: 'Cancel', style: 'cancel' as const }] : undefined,
      });
      return;
    }
    setMenu({ wine, known, loose: Math.max(0, (wine.quantity ?? 0) - placedCount(known)), onAddNew });
  }

  // Close the pop-up, then act (iOS swallows a screen opened while a modal closes).
  function choose(run: (count: number | undefined) => void) {
    const m = menu;
    if (!m) return;
    const count = m.loose > 1 ? Math.max(1, Math.min(m.loose, parseInt(countText, 10) || 1)) : undefined;
    setMenu(null);
    if (Platform.OS === 'ios') setTimeout(() => run(count), 400); else run(count);
  }

  const count = Math.max(1, parseInt(countText, 10) || 1);
  const max = menu?.loose ?? 1;
  const row = (key: string, name: string, type: string, onPress: () => void, gold?: boolean) => (
    <TouchableOpacity key={key} style={ps.row} onPress={onPress} activeOpacity={0.7}>
      <Text style={[ps.name, gold && { color: colors.gold }]} numberOfLines={1}>{name}</Text>
      {type ? <Text style={ps.type}>{type}</Text> : null}
    </TouchableOpacity>
  );
  const placeSheet = (
    <Modal visible={!!menu} transparent animationType="fade" onRequestClose={() => setMenu(null)}>
      {/* iPhone keyboard (bug check, 2026-12-17): the sheet rises above it, and a
          tap outside the sheet closes the number pad (it has no Done key). */}
      <KeyboardAvoidingView behavior="padding" style={ps.overlay}>
        <Pressable style={StyleSheet.absoluteFill} onPress={Keyboard.dismiss} accessible={false} />
        <View style={ps.sheet}>
          <Text style={ps.title}>Add To Location</Text>
          {menu ? <Text style={ps.wine}>{wineHeaderLine(menu.wine.producer, menu.wine.wine_name, menu.wine.vintage) || menu.wine.wine_name}</Text> : null}
          {menu && menu.loose > 1 ? (
            <View style={ps.countBlock}>
              <Text style={ps.countLabel}>How many bottles should Vinster move?</Text>
              <View style={ps.stepper}>
                <TouchableOpacity onPress={() => setCountText(String(Math.max(1, count - 1)))} disabled={count <= 1} hitSlop={10} accessibilityLabel="One fewer bottle">
                  <Ionicons name="remove-circle-outline" size={30} color={count <= 1 ? 'rgba(255,255,255,0.4)' : colors.gold} />
                </TouchableOpacity>
                <TextInput
                  style={ps.countInput}
                  value={countText}
                  onChangeText={(t) => setCountText(t.replace(/[^0-9]/g, '').slice(0, 3))}
                  onBlur={() => setCountText(String(Math.max(1, Math.min(max, count))))}
                  keyboardType="number-pad"
                  returnKeyType="done"
                  selectTextOnFocus
                  accessibilityLabel="Number of bottles"
                />
                <TouchableOpacity onPress={() => setCountText(String(Math.min(max, count + 1)))} disabled={count >= max} hitSlop={10} accessibilityLabel="One more bottle">
                  <Ionicons name="add-circle-outline" size={30} color={count >= max ? 'rgba(255,255,255,0.4)' : colors.gold} />
                </TouchableOpacity>
              </View>
              <Text style={ps.countHint}>{max} not yet placed</Text>
            </View>
          ) : null}
          <ScrollView style={ps.list} keyboardShouldPersistTaps="handled">
            {menu ? [
              ...dest.racks.map((r) => row(`r-${r.id}`, r.name, r.storage_type === 'fridge' ? 'Fridge' : 'Rack', () => choose((n) => void placeInRack(menu.wine, menu.known, r.id, n)))),
              ...(dest.bins ?? []).map((b) => row(`b-${b.id}`, b.name, 'Bin', () => choose((n) => void placeInBin(menu.wine, menu.known, b.id, n)))),
              ...dest.homeLocations.map((l) => row(`l-${l.id}`, l.name, 'Alt Cellar', () => choose((n) => void fileInLocation(menu.wine, menu.known, l.id, n)))),
              ...dest.locations.map((l) => row(`t-${l.id}`, l.name, 'Location tag', () => choose(() => void tagWithFilter(menu.wine, l.id)))),
              // A line, then "+Add a New Location" last, above Cancel (owner, 2026-12-16).
              ...(menu.onAddNew ? [
                <View key="sep" style={ps.sep} />,
                row('new', '+Add a New Location', '', () => { const go = menu.onAddNew!; setMenu(null); setTimeout(go, 400); }, true),
              ] : []),
            ] : null}
          </ScrollView>
          <TouchableOpacity style={ps.cancel} onPress={() => setMenu(null)}><Text style={ps.cancelText}>Cancel</Text></TouchableOpacity>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );

  return { openPlaceMenu, placeSheet, packaging, closePackaging: () => setPackaging(null) };
}

const ps = StyleSheet.create({
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.6)', justifyContent: 'center', paddingHorizontal: spacing.xl },
  sheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: 'rgba(224,184,74,0.55)', padding: spacing.lg, maxHeight: '85%' },
  title: { fontFamily: fonts.headingBold, fontSize: 22, color: colors.text, textAlign: 'center' },
  wine: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.text, textAlign: 'center', marginTop: spacing.xs },
  countBlock: { alignItems: 'center', marginTop: spacing.md },
  countLabel: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.text, textAlign: 'center' },
  stepper: { flexDirection: 'row', alignItems: 'center', gap: spacing.md, marginTop: spacing.sm },
  countInput: { minWidth: 64, borderWidth: 1, borderColor: colors.gold, borderRadius: 10, paddingVertical: 6, paddingHorizontal: spacing.sm, fontFamily: fonts.headingSemibold, fontSize: 20, color: colors.text, textAlign: 'center', backgroundColor: colors.surface },
  countHint: { fontFamily: fonts.bodyRegular, fontSize: 12, color: 'rgba(255,255,255,0.7)', marginTop: 4 },
  list: { marginTop: spacing.md, maxHeight: 320 },
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingVertical: spacing.md, paddingHorizontal: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border, gap: spacing.md },
  name: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.text, flexShrink: 1 },
  type: { fontFamily: fonts.bodySemibold, fontSize: 11, color: colors.gold, textTransform: 'uppercase', letterSpacing: 0.6 },
  cancel: { alignItems: 'center', paddingTop: spacing.md },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 16, color: colors.text },
  sep: { height: 1, backgroundColor: colors.divider, marginVertical: spacing.sm },
});
