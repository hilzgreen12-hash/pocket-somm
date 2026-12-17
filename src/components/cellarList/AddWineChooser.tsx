import type { ComponentProps } from 'react';
import { Ionicons } from '@expo/vector-icons';
import { IconBadge } from '../OptionCards';
import { showOptions, type AppAlertOption } from '../AppAlert';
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
    const units: AppAlertOption[] = [
      ...racks.filter((r) => r.storage_type === 'rack' || r.storage_type === 'fridge')
        .map((r) => ({ icon: (r.storage_type === 'fridge' ? 'snow-outline' : 'grid-outline') as AppAlertOption['icon'], title: r.name, subtitle: r.storage_type === 'fridge' ? 'Wine Fridge' : 'Wine Rack', onPress: () => router.push(`/cellar/rack/${r.id}?lineup=1`) })),
      ...bins.map((b) => ({ icon: 'apps-outline' as const, title: b.name, subtitle: 'Wine Bin', onPress: () => router.push(`/cellar/bin/${b.id}?lineup=1` as any) })),
      // External storage is one-way (→ home only), so it isn't offered.
      ...altCellars.filter((l) => !l.is_external)
        .map((l) => ({ icon: 'home-outline' as const, title: l.name, subtitle: 'Alt Cellar', onPress: () => router.push(`/cellar/storage-location/${l.id}?lineup=1` as any) })),
    ];
    // Idea B (owner, 2026-12-17): each place with an icon for its type, then a
    // line and "+Add a New Location" last.
    showOptions({
      title: 'Add a Lineup',
      body: units.length
        ? 'Up to 6 bottles at a time — choose where they go.'
        : 'Up to 6 bottles at a time — create a rack, fridge, bin or alt cellar to add them to.',
      rows: [units, [{ icon: 'add', title: '+Add a New Location', onPress: () => setTimeout(chooseNewGrid, 350) }]],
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
    showOptions({
      title: 'Create A New Location',
      body: 'Which would you like to build for this lineup?',
      rows: [[
        { icon: 'grid-outline', title: 'Wine Rack', onPress: () => build('rack') },
        { icon: 'snow-outline', title: 'Wine Fridge', onPress: () => build('fridge') },
        { icon: 'apps-outline', title: 'Wine Bin', onPress: () => router.push('/cellar/bin/new?lineup=1' as any) },
        { icon: 'home-outline', title: 'Alt Cellar', onPress: () => router.push('/cellar/storage-location/new?lineup=1' as any) },
      ]],
    });
  }

  // The same source chooser as the Cellar tab's "Import Cellar" button.
  function startImport() {
    showOptions({
      title: 'Import Cellar Document',
      body: 'Bring in an existing cellar list.',
      rows: [[
        { icon: 'camera-outline', title: 'Scan Photo', subtitle: 'Photograph a printed list', onPress: () => router.push('/cellar/import-cellar?source=camera') },
        { icon: 'image-outline', title: 'Upload Screenshot', subtitle: 'A screenshot or photo you have', onPress: () => router.push('/cellar/import-cellar?source=library') },
        { icon: 'document-text-outline', title: 'Upload File', subtitle: 'A spreadsheet, CSV or PDF', onPress: () => router.push('/cellar/import-cellar?source=file') },
      ], [
        // Moved here from the Cellar tab (2026-12-16) — it had gone missing
        // (bug check, 2026-12-17): read a delivery note and file its wines home.
        { icon: 'cube-outline', title: 'Delivery Document', subtitle: 'A merchant’s delivery note', onPress: () => router.push('/cellar/import-cellar?source=delivery') },
      ]],
    });
  }

  // Idea B (owner, 2026-12-17): Scan / Upload Label as two tiles, then icon
  // rows in two groups — one wine, several wines — and a close ✕.
  type Pick = { icon: ComponentProps<typeof Ionicons>['name']; title: string; subtitle?: string; run: () => void };
  const tiles: Pick[] = [
    { icon: 'scan-outline', title: 'Scan Label', run: () => router.push(`/label/camera?backTo=${BACK_TO}`) },
    { icon: 'image-outline', title: 'Upload Label', run: () => void uploadLabel() },
  ];
  const groups: Pick[][] = [
    [
      { icon: 'search-outline', title: 'Search / Manual Input', subtitle: 'Type a producer or wine', run: startManualAdd },
      { icon: 'camera-outline', title: 'Add a Lineup', subtitle: 'Up to 6 bottles in one photo', run: startLineup },
    ],
    [
      { icon: 'receipt-outline', title: 'Scan a Receipt/Invoice', subtitle: 'Add every wine you bought', run: () => router.push('/cellar/import-cellar?source=receipt') },
      { icon: 'document-text-outline', title: 'Import Cellar Document', subtitle: 'A list, spreadsheet or delivery note', run: startImport },
    ],
  ];
  const choose = (p: Pick) => { onClose(); p.run(); };

  return (
    <>
      <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
        <TouchableOpacity style={styles.overlay} activeOpacity={1} onPress={onClose}>
          <TouchableOpacity activeOpacity={1} style={styles.sheet} onPress={() => {}}>
            <TouchableOpacity style={styles.closeX} onPress={onClose} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }} accessibilityLabel="Close">
              <Text style={styles.closeXText}>✕</Text>
            </TouchableOpacity>
            <Text style={styles.title}>Add Wine to Your Cellar</Text>
            <Text style={styles.body}>Select how to add to your cellar</Text>
            <View style={styles.row}>
              {tiles.map((t) => (
                <TouchableOpacity key={t.title} style={styles.tile} onPress={() => choose(t)} activeOpacity={0.75} accessibilityRole="button" accessibilityLabel={t.title}>
                  <IconBadge name={t.icon} size={34} />
                  <Text style={styles.tileText}>{t.title}</Text>
                </TouchableOpacity>
              ))}
            </View>
            {groups.map((g, gi) => (
              <View key={gi} style={styles.group}>
                {g.map((p, i) => (
                  <TouchableOpacity key={p.title} style={[styles.groupRow, i > 0 && styles.groupRule]} onPress={() => choose(p)} activeOpacity={0.7} accessibilityRole="button" accessibilityLabel={p.title}>
                    <IconBadge name={p.icon} size={34} />
                    <View style={{ flex: 1 }}>
                      <Text style={styles.rowTitle}>{p.title}</Text>
                      {p.subtitle ? <Text style={styles.rowSub}>{p.subtitle}</Text> : null}
                    </View>
                    <Text style={styles.chev}>›</Text>
                  </TouchableOpacity>
                ))}
              </View>
            ))}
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
  closeX: { position: 'absolute', top: spacing.sm, right: spacing.sm, zIndex: 2, padding: 4 },
  closeXText: { fontFamily: fonts.bodyRegular, fontSize: 18, color: colors.text },
  tile: { flex: 1, borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.14)', borderWidth: 1, borderColor: 'rgba(224,184,74,0.45)', paddingVertical: spacing.sm, alignItems: 'center', gap: 6 },
  tileText: { fontFamily: fonts.headingBold, fontSize: 16, color: colors.text },
  group: { borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.14)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)', overflow: 'hidden', marginTop: spacing.sm },
  groupRow: { flexDirection: 'row', alignItems: 'center', gap: 12, paddingVertical: 9, paddingHorizontal: 12 },
  groupRule: { borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.1)' },
  rowTitle: { fontFamily: fonts.headingBold, fontSize: 17, color: colors.text, lineHeight: 20 },
  rowSub: { fontFamily: fonts.bodyRegular, fontSize: 12, color: 'rgba(255,255,255,0.75)', marginTop: 1 },
  chev: { fontSize: 22, color: colors.gold },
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
