import { useEffect, useRef, useState } from 'react';
import { Modal, ScrollView, StyleSheet, Text, TouchableOpacity, View } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { colors, spacing } from '../../../constants/theme';
import { fonts } from '../../../constants/fonts';
import { sheet } from '../styles';
import type { WineRack, StorageLocation } from '../../../types/wine';

export type Destination =
  | { kind: 'thisRack' }
  | { kind: 'rack'; id: string; name: string }
  | { kind: 'bin'; id: string; name: string }
  | { kind: 'location'; id: string; name: string }
  | { kind: 'cellarList' };

// Where a placed wine's bottles can go ("Move to Another Location") or where
// more of them can be added ("Add More Bottles"). Racks/fridges, bins and alt
// cellars are one list. Moves never offer an external cellar — storage only
// ever moves external → home — but new bottles may be added to one.
// A move uses the wine card's Move pop-up layout (owner, 2026-12-16): "Moving
// Wine", the wine, "From <this rack>", How many bottles? (only when more than
// one is here), the places, and a gold tick box to hold them in the Full Cellar
// List unplaced. Moving to another slot in this rack is the long press, not here.
export function DestinationPickerModal({ mode, wineName, rackId, racks, bins, locations, fromName, maxCount = 1, onPick, onClose }: {
  mode: 'move' | 'addMore' | null;
  wineName: string;
  rackId: string;
  racks: WineRack[];
  bins: WineRack[];
  locations: StorageLocation[];
  // Move only: where the bottles are now, and how many of the wine are here.
  fromName?: string;
  maxCount?: number;
  onPick: (dest: Destination, count: number) => void;
  onClose: () => void;
}) {
  const isMove = mode === 'move';
  const [count, setCount] = useState(maxCount);
  const [hold, setHold] = useState(false);
  // One pick per opening (bug check, 2026-12-17): the Hold row picks after a
  // short delay so its tick shows; a Cancel or another tap in that gap used to
  // run a second move, or the move after Cancel. The first pick wins, closing
  // cancels a pending one, and the delayed pick uses the current handler.
  const picked = useRef(false);
  const holdTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const onPickRef = useRef(onPick);
  onPickRef.current = onPick;
  const cancelHold = () => { if (holdTimer.current) { clearTimeout(holdTimer.current); holdTimer.current = null; } };
  useEffect(() => {
    cancelHold();
    picked.current = false;
    if (mode) { setCount(maxCount); setHold(false); }
  }, [mode, maxCount]);
  useEffect(() => cancelHold, []);
  const pick = (dest: Destination, n: number) => {
    if (picked.current) return;
    picked.current = true;
    onPickRef.current(dest, n);
  };
  const close = () => { cancelHold(); picked.current = true; onClose(); };
  const row = (key: string, name: string, type: string, dest: Destination, extra?: object) => (
    <TouchableOpacity key={key} style={[styles.row, extra]} activeOpacity={0.7} onPress={() => pick(dest, isMove ? count : 1)}>
      <Text style={styles.name} numberOfLines={1}>{name}</Text>
      <Text style={styles.type}>{type}</Text>
    </TouchableOpacity>
  );
  return (
    <Modal visible={mode !== null} transparent animationType="fade" onRequestClose={close}>
      <View style={sheet.overlay}>
        <View style={sheet.sheet}>
          <Text style={sheet.title} numberOfLines={2}>{isMove ? 'Moving Wine' : 'Add More Bottles to'}</Text>
          <Text style={sheet.body} numberOfLines={2}>{wineName}</Text>
          {isMove && fromName ? <Text style={[sheet.body, styles.from]}>From {fromName}</Text> : null}
          {isMove && maxCount > 1 ? (
            <View style={styles.countRow}>
              <Text style={styles.name}>How many bottles?</Text>
              <View style={styles.stepper}>
                <TouchableOpacity onPress={() => setCount((c) => Math.max(1, c - 1))} disabled={count <= 1} hitSlop={10} accessibilityLabel="One fewer bottle">
                  <Ionicons name="remove-circle-outline" size={28} color={count <= 1 ? colors.textMuted : colors.gold} />
                </TouchableOpacity>
                <Text style={styles.count}>{count}</Text>
                <TouchableOpacity onPress={() => setCount((c) => Math.min(maxCount, c + 1))} disabled={count >= maxCount} hitSlop={10} accessibilityLabel="One more bottle">
                  <Ionicons name="add-circle-outline" size={28} color={count >= maxCount ? colors.textMuted : colors.gold} />
                </TouchableOpacity>
              </View>
            </View>
          ) : null}
          <ScrollView style={styles.list}>
            {isMove ? null : row('this', 'This Rack', 'Tap slots', { kind: 'thisRack' })}
            {racks.filter((r) => r.id !== rackId).map((r) =>
              row(r.id, r.name, r.storage_type === 'fridge' ? 'Fridge' : 'Rack', { kind: 'rack', id: r.id, name: r.name }))}
            {bins.map((b) => row(b.id, b.name, 'Bin', { kind: 'bin', id: b.id, name: b.name }))}
            {locations.filter((l) => !isMove || !l.is_external).map((l) =>
              row(l.id, l.name, 'Alt Cellar', { kind: 'location', id: l.id, name: l.name }))}
            {isMove ? (
              <TouchableOpacity
                style={[styles.row, styles.holdRow]}
                activeOpacity={0.7}
                accessibilityRole="checkbox"
                accessibilityState={{ checked: hold }}
                onPress={() => {
                  if (picked.current || holdTimer.current) return;
                  setHold(true);
                  const n = count;
                  holdTimer.current = setTimeout(() => { holdTimer.current = null; pick({ kind: 'cellarList' }, n); }, 250);
                }}
              >
                <View style={styles.box}>{hold ? <Ionicons name="checkmark" size={16} color={colors.gold} /> : null}</View>
                <Text style={[styles.name, { color: colors.gold }]}>Hold in Full Cellar List unplaced</Text>
              </TouchableOpacity>
            ) : row('list', 'Full Cellar List (unplaced)', 'Loose', { kind: 'cellarList' })}
          </ScrollView>
          <TouchableOpacity onPress={close} style={sheet.cancel}>
            <Text style={sheet.cancelText}>Cancel</Text>
          </TouchableOpacity>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  list: { maxHeight: 360, alignSelf: 'stretch' },
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingVertical: spacing.md, paddingHorizontal: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border, gap: spacing.md },
  from: { marginTop: 0 },
  countRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', alignSelf: 'stretch', paddingHorizontal: spacing.sm, marginTop: spacing.sm },
  stepper: { flexDirection: 'row', alignItems: 'center', gap: spacing.md },
  count: { fontFamily: fonts.headingSemibold, fontSize: 20, color: colors.text, minWidth: 28, textAlign: 'center' },
  holdRow: { justifyContent: 'flex-start', borderBottomWidth: 0 },
  box: { width: 22, height: 22, borderRadius: 4, borderWidth: 1.5, borderColor: colors.gold, alignItems: 'center', justifyContent: 'center' },
  name: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.text, flexShrink: 1 },
  type: { fontFamily: fonts.bodySemibold, fontSize: 11, color: colors.gold, textTransform: 'uppercase', letterSpacing: 0.6 },
});
