import { useState } from 'react';
import { View, Text, TouchableOpacity, StyleSheet, ActivityIndicator, Modal } from 'react-native';
import { router } from 'expo-router';
import { useQuery } from '@tanstack/react-query';
import { useAuth } from '../../hooks/useAuth';
import { getBins } from '../../api/bins';
import { fetchStorageLocations } from '../../api/storageLocations';
import { useLabelStore } from '../../stores/labelStore';
import { useRackStore } from '../../stores/rackStore';
import { readLabelFromLibrary } from '../../services/labelRead';
import { showAlert } from '../AppAlert';
import type { WineRack } from '../../types/wine';
import { colors, spacing } from '../../constants/theme';
import { fontsSpectral as fonts } from '../../constants/fonts';

interface Props {
  visible: boolean;
  racks: WineRack[];   // for "Add a Lineup"
  onClose: () => void;
  // Where a cancelled search / scan / upload returns to — the screen this
  // chooser was opened from (the Cellar tab or Your Full Cellar List).
  backTo?: string;
}

// Add Wine to Your Cellar, in three groups split by rules: Scan / Upload Label
// (side by side) and Search/Manual Input; Add a Lineup; Scan a Receipt/Invoice
// and Import Cellar Document. Every source lands on the same /label/*
// screens, which return to Your Full Cellar List.
export function AddWineChooser({ visible, racks, onClose, backTo = '/cellar/list' }: Props) {
  const BACK_TO = encodeURIComponent(backTo);
  const [readingLabel, setReadingLabel] = useState(false);
  const resetLabelStore = useLabelStore((s) => s.reset);
  // Bins and (home) alt cellars take a lineup too — same query keys as the
  // Cellar tab, so these are usually already cached.
  const userId = useAuth().session?.user.id;
  const { data: bins = [] } = useQuery({ queryKey: ['bins', userId], queryFn: () => getBins(userId!), enabled: !!userId && visible });
  const { data: altCellars = [] } = useQuery({ queryKey: ['storage-locations', userId], queryFn: () => fetchStorageLocations(userId!), enabled: !!userId && visible });

  // A blank Confirm form that returns here when cancelled.
  function startManualAdd() {
    resetLabelStore();
    router.push(`/label/confirm?manual=1&backTo=${BACK_TO}`);
  }

  // Read the photo the same way the label camera does — a wine list can be read
  // as one, and a photo that isn't a readable label says so (with the option to
  // type the wine in) instead of opening a blank form.
  async function uploadLabel() {
    const read = await readLabelFromLibrary({
      setReading: setReadingLabel,
      enterManually: { text: 'Enter Manually', onPress: startManualAdd },
    });
    if (read === 'list') router.push('/scan/wine-list?shared=1');
    else if (read === 'label') router.push(`/label/confirm?via=upload&backTo=${BACK_TO}`);
  }

  // A lineup goes into one home storage unit, picked first (or built new). A
  // rack or fridge then places it slot by slot; a bin or alt cellar takes the
  // wines without exact positions (owner, 2026-12-10).
  function startLineup() {
    const units = [
      ...racks.filter((r) => r.storage_type === 'rack' || r.storage_type === 'fridge')
        .map((r) => ({ name: r.name, go: () => router.push(`/cellar/rack/${r.id}?lineup=1`) })),
      ...bins.map((b) => ({ name: b.name, go: () => router.push(`/cellar/bin/${b.id}?lineup=1` as any) })),
      // External storage is one-way (→ home only), so it isn't offered.
      ...altCellars.filter((l) => !l.is_external)
        .map((l) => ({ name: l.name, go: () => router.push(`/cellar/storage-location/${l.id}?lineup=1` as any) })),
    ];
    showAlert({
      title: 'Add a Lineup',
      body: units.length
        ? "Add up to 6 bottles at a time straight into a wine rack, fridge, bin or alt cellar — select which one you're adding this lineup to below."
        : 'Add up to 6 bottles at a time straight into a wine rack, fridge, bin or alt cellar — create one to add this lineup to.',
      buttons: [
        ...units.map((u) => ({ text: u.name, onPress: u.go })),
        // A line, then "+Add a New Location" last, above Cancel (owner, 2026-12-16).
        ...(units.length ? [{ text: '', separator: true }] : []),
        { text: '+Add a New Location', style: 'gold' as const, onPress: () => setTimeout(chooseNewGrid, 350) },
        { text: 'Cancel', style: 'cancel' as const },
      ],
    });
  }

  // Build a new rack, fridge, bin or alt cellar; once saved it opens into the
  // lineup scan.
  function chooseNewGrid() {
    const build = (type: 'rack' | 'fridge') => {
      const store = useRackStore.getState();
      store.setPendingWineId(null);
      store.setPendingAddMode(false);
      store.reset();
      store.setPendingStorageType(type);
      router.push('/cellar/rack/new?lineup=1');
    };
    showAlert({
      title: 'Create A New Location',
      body: 'Which would you like to build for this lineup?',
      buttons: [
        { text: 'Wine Rack', onPress: () => build('rack') },
        { text: 'Wine Fridge', onPress: () => build('fridge') },
        { text: 'Wine Bin', onPress: () => router.push('/cellar/bin/new?lineup=1' as any) },
        { text: 'Alt Cellar', onPress: () => router.push('/cellar/storage-location/new?lineup=1' as any) },
        { text: 'Cancel', style: 'cancel' },
      ],
    });
  }

  // The same source chooser as the Cellar tab's "Import Cellar" button.
  function startImport() {
    showAlert({
      title: 'Import Cellar Document',
      body: 'Bring in an existing cellar list.',
      buttons: [
        { text: 'Scan Photo', onPress: () => router.push('/cellar/import-cellar?source=camera') },
        { text: 'Upload Screenshot', onPress: () => router.push('/cellar/import-cellar?source=library') },
        { text: 'Upload File', onPress: () => router.push('/cellar/import-cellar?source=file') },
        { text: 'Cancel', style: 'cancel' },
      ],
    });
  }

  type Choice = { label: string; run: () => void };
  // A row of one full-width button, or two smaller ones side by side; 'rule'
  // draws a separator line between groups.
  const rows: (Choice[] | 'rule')[] = [
    [
      { label: 'Scan Label', run: () => router.push(`/label/camera?backTo=${BACK_TO}`) },
      { label: 'Upload Label', run: () => void uploadLabel() },
    ],
    [{ label: 'Search/Manual Input', run: startManualAdd }],
    'rule',
    [{ label: 'Add a Lineup (up to 6 bottles)', run: startLineup }],
    'rule',
    [{ label: 'Scan a Receipt/Invoice', run: () => router.push('/cellar/import-cellar?source=receipt') }],
    [{ label: 'Import Cellar Document', run: startImport }],
  ];

  return (
    <>
      <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
        <TouchableOpacity style={styles.overlay} activeOpacity={1} onPress={onClose}>
          <TouchableOpacity activeOpacity={1} style={styles.sheet} onPress={() => {}}>
            <Text style={styles.title}>Add Wine to Your Cellar</Text>
            <Text style={styles.body}>Select how to add to your cellar</Text>
            {rows.map((row, i) => row === 'rule' ? (
              <View key={`rule-${i}`} style={styles.rule} />
            ) : (
              <View key={row[0].label} style={[styles.row, i > 0 && rows[i - 1] !== 'rule' && { marginTop: spacing.sm }]}>
                {row.map((c) => (
                  <TouchableOpacity key={c.label} style={[styles.btn, row.length > 1 && styles.btnHalf]} onPress={() => { onClose(); c.run(); }}>
                    <Text style={[styles.btnText, row.length > 1 && styles.btnTextHalf]}>{c.label}</Text>
                  </TouchableOpacity>
                ))}
              </View>
            ))}
            <TouchableOpacity onPress={onClose} style={styles.cancel}>
              <Text style={styles.cancelText}>Cancel</Text>
            </TouchableOpacity>
          </TouchableOpacity>
        </TouchableOpacity>
      </Modal>

      {/* Shown while an uploaded label is read (5–15s) — a cue between the
          picker closing and the Confirm screen opening. */}
      {readingLabel && (
        <View style={styles.readingOverlay} pointerEvents="auto">
          <ActivityIndicator size="large" color={colors.gold} />
          <Text style={styles.readingText}>Reading the label…</Text>
        </View>
      )}
    </>
  );
}

const styles = StyleSheet.create({
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'center', alignItems: 'center', paddingHorizontal: spacing.xl },
  sheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.border, padding: spacing.lg, width: '100%' },
  title: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, textAlign: 'center', marginBottom: spacing.md },
  body: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.textMuted, textAlign: 'center', lineHeight: 20, marginBottom: spacing.lg },
  row: { flexDirection: 'row', gap: spacing.sm },
  rule: { height: 1, backgroundColor: colors.divider, marginVertical: spacing.md },
  btn: { flex: 1, borderWidth: 1, borderColor: colors.gold, borderRadius: 10, paddingVertical: spacing.sm, alignItems: 'center' },
  btnHalf: { paddingVertical: 6 },
  btnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  btnTextHalf: { fontSize: 14 },
  cancel: { alignItems: 'center', paddingTop: spacing.md, paddingBottom: 4 },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.textMuted },
  readingOverlay: { ...StyleSheet.absoluteFillObject, backgroundColor: 'rgba(0,0,0,0.7)', justifyContent: 'center', alignItems: 'center', gap: spacing.md },
  readingText: { fontFamily: fonts.bodySemibold, fontSize: 16, color: colors.text, letterSpacing: 0.5 },
});
