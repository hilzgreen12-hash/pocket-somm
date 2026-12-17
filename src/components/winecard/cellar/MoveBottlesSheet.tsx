import { useEffect, useRef, useState } from 'react';
import { View, Text, TouchableOpacity, Modal, ActivityIndicator } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { showAlert } from '../../AppAlert';
import { StoragePickerSheet } from './StoragePicker';
import { s } from './styles';
import { colors, spacing } from '../../../constants/theme';
import type { CellarWine } from '../../../types/wine';
import type { MoveDestination, WineCardData } from './useWineCardData';
import type { BottleActions } from './useBottleActions';
import { wineNameParts } from '../../../utils/wineHeader';

// Cellar tab → "Move Bottles": "Moving Wine", the wine, where it is now, how
// many bottles (only when there's more than one to move), then the home places
// it can go; a gold tick box holds the bottles in the Full Cellar List unplaced
// instead. One pop-up — no second "How many?" step. A spinner shows while the
// move saves (owner, 2026-12-16). Only home bottles not already there can move.
export function MoveBottlesSheet({ visible, wine, data, actions, onClose }: {
  visible: boolean;
  wine: CellarWine;
  data: WineCardData;
  actions: BottleActions;
  onClose: () => void;
}) {
  const [hold, setHold] = useState(false);
  const title = [...wineNameParts(wine.producer, wine.wine_name), wine.vintage].filter(Boolean).join(' · ');
  const maxCount = data.homeBottles;
  const [count, setCount] = useState(maxCount);
  useEffect(() => { if (visible) { setHold(false); setCount(maxCount); } }, [visible, maxCount]);

  // Where the home bottles are now (external stock never moves from here).
  const from = data.archiveSources
    .filter((src) => !(src.unit?.kind === 'location' && src.unit.id && data.externalIds.has(src.unit.id)))
    .map((src) => (src.unit || src.label === 'a wine bin' ? src.label : 'Full Cellar List (unplaced)'));
  const fromLine = from.length ? `From ${[...new Set(from)].join(', ')}` : undefined;

  // The spinner waits for the picker / count prompt to finish closing (iOS
  // can't present one modal while another is dismissing).
  // Shown only for a move still running after 600ms, and then kept up for at
  // least 400ms — a quick one-step move never flashes it, and it is never
  // shown and hidden within one fade (which can leave an iOS modal stuck).
  const [spin, setSpin] = useState(false);
  const spinShownAt = useRef(0);
  useEffect(() => {
    if (actions.moving) {
      const t = setTimeout(() => { spinShownAt.current = Date.now(); setSpin(true); }, 600);
      return () => clearTimeout(t);
    }
    if (!spin) return;
    const left = Math.max(0, 400 - (Date.now() - spinShownAt.current));
    const t = setTimeout(() => setSpin(false), left);
    return () => clearTimeout(t);
  }, [actions.moving]); // eslint-disable-line react-hooks/exhaustive-deps

  function pick(d: MoveDestination) {
    onClose();
    const movable = data.movableTo(d);
    if (movable === 0) {
      showAlert({ title: 'Nothing to move', body: d.kind === 'list'
        ? 'All of the bottles kept at home are already in your Full Cellar List, not yet placed.'
        : `All of the bottles kept at home are already in ${d.name}.` });
      return;
    }
    // The count chosen on this pop-up, never more than can go there.
    void actions.move(d, Math.max(1, Math.min(count, movable)));
  }

  const canHold = data.movableTo({ kind: 'list', id: null, name: 'your Full Cellar List' }) > 0;

  return (
    <>
      <StoragePickerSheet
        visible={visible}
        title="Moving Wine"
        subtitle={title}
        note={fromLine}
        // Only places these bottles can actually move to — not the one they
        // are all already in (owner, 2026-12-07).
        racks={data.racks.filter((r) => data.movableTo({ kind: 'rack', id: r.id, name: r.name }) > 0)}
        bins={data.bins.filter((b) => data.movableTo({ kind: 'bin', id: b.id, name: b.name }) > 0)}
        homeLocations={data.homeLocations.filter((l) => data.movableTo({ kind: 'location', id: l.id, name: l.name }) > 0)}
        header={maxCount > 1 ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginTop: spacing.sm }}>
            <Text style={[s.destName, { flex: 0 }]}>How many bottles?</Text>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: spacing.md }}>
              <TouchableOpacity onPress={() => setCount((c) => Math.max(1, c - 1))} disabled={count <= 1} hitSlop={10} accessibilityLabel="One fewer bottle">
                <Ionicons name="remove-circle-outline" size={28} color={count <= 1 ? colors.textMuted : colors.gold} />
              </TouchableOpacity>
              <Text style={[s.cnTitle, { minWidth: 28, textAlign: 'center' }]}>{count}</Text>
              <TouchableOpacity onPress={() => setCount((c) => Math.min(maxCount, c + 1))} disabled={count >= maxCount} hitSlop={10} accessibilityLabel="One more bottle">
                <Ionicons name="add-circle-outline" size={28} color={count >= maxCount ? colors.textMuted : colors.gold} />
              </TouchableOpacity>
            </View>
          </View>
        ) : null}
        onPick={pick}
        onClose={onClose}
      >
        {canHold ? (
          <TouchableOpacity
            style={[s.destRow, { borderBottomWidth: 0 }]}
            activeOpacity={0.7}
            accessibilityRole="checkbox"
            accessibilityState={{ checked: hold }}
            onPress={() => {
              // The tick shows, then the bottles go to the Full Cellar List.
              setHold(true);
              setTimeout(() => pick({ kind: 'list', id: null, name: 'your Full Cellar List' }), 250);
            }}
          >
            <View style={{ width: 22, height: 22, borderRadius: 4, borderWidth: 1.5, borderColor: colors.gold, alignItems: 'center', justifyContent: 'center' }}>
              {hold ? <Ionicons name="checkmark" size={16} color={colors.gold} /> : null}
            </View>
            <Text style={[s.destName, { color: colors.gold }]}>Hold in Full Cellar List unplaced</Text>
          </TouchableOpacity>
        ) : null}
      </StoragePickerSheet>
      <Modal visible={spin} transparent animationType="fade" onRequestClose={() => {}}>
        <View style={s.cnOverlay}>
          <View style={[s.cnSheet, { alignItems: 'center', paddingVertical: spacing.xl }]}>
            <ActivityIndicator size="large" color={colors.gold} />
            <Text style={[s.cnTitle, { marginTop: spacing.md, textAlign: 'center' }]}>Moving Wine</Text>
            <Text style={[s.cnBody, { textAlign: 'center', marginBottom: 0 }]}>{title}</Text>
          </View>
        </View>
      </Modal>
    </>
  );
}
