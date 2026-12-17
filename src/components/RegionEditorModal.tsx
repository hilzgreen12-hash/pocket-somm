import { useEffect, useState } from 'react';
import { Modal, View, Text, TextInput, TouchableOpacity, FlatList, StyleSheet, ActivityIndicator } from 'react-native';
import { KeyboardAvoidingView } from 'react-native-keyboard-controller';
import { updateCellarWine } from '../api/cellar';
import { bottleSizeCl } from './BottleSizePicker';
import { showAlert } from './AppAlert';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';
import type { CellarWine } from '../types/wine';

// "Producer Wine Name", without the producer twice when the wine's name already
// starts with it.
function fullWineName(w: { producer?: string | null; wine_name?: string | null }): string {
  const producer = (w.producer ?? '').trim();
  const name = (w.wine_name ?? '').trim();
  if (!producer) return name;
  if (!name || name.toLowerCase().startsWith(producer.toLowerCase())) return name || producer;
  return `${producer} ${name}`;
}

// Cellar Statistics → Region of Origin → "View Wines to Update": the wines
// Vinster can't place in a region yet, each with a region to type in — the
// same sheet as Drinking Window's "View Wines to Update" (owner, 2026-12-17).
export function RegionEditorModal({ visible, wines, onClose, onSaved }: {
  visible: boolean;
  wines: CellarWine[];
  onClose: () => void;
  onSaved: () => void;
}) {
  const [values, setValues] = useState<Record<string, string>>({});
  const [saving, setSaving] = useState(false);
  useEffect(() => { if (!visible) setValues({}); }, [visible]);

  const toSave = Object.entries(values)
    .map(([id, region]) => ({ id, region: region.trim() }))
    .filter((e) => e.region.length > 0);

  async function handleSave() {
    if (saving) return;
    if (toSave.length === 0) { onClose(); return; }
    setSaving(true);
    let anySaved = false;
    try {
      for (const e of toSave) {
        await updateCellarWine(e.id, { region: e.region });
        anySaved = true;
      }
      setValues({});
      onSaved();
    } catch (err) {
      if (anySaved) onSaved();
      showAlert({ title: 'Could not save', body: err instanceof Error ? err.message : 'Please try again.' });
    } finally {
      setSaving(false);
    }
  }

  function close() { setValues({}); onClose(); }

  const renderRow = ({ item: w }: { item: CellarWine }) => (
    <View style={styles.row}>
      <View style={styles.rowMain}>
        {/* The full name, never cut short. */}
        <Text style={styles.rowName}>{fullWineName(w)}</Text>
        <Text style={styles.rowMeta} numberOfLines={1}>
          {[w.vintage, w.region].filter(Boolean).join(' · ')}  ·  {bottleSizeCl(w.bottle_size_ml ?? 750)}cl
        </Text>
      </View>
      <View style={styles.inputWrap}>
        <TextInput
          style={styles.input}
          value={values[w.id] ?? ''}
          onChangeText={(t) => setValues((v) => ({ ...v, [w.id]: t }))}
          placeholder="Region"
          placeholderTextColor={colors.textMuted}
          autoCapitalize="words"
          returnKeyType="done"
        />
      </View>
    </View>
  );

  return (
    <Modal visible={visible} transparent animationType="slide" onRequestClose={close}>
      <KeyboardAvoidingView style={styles.overlay} behavior="padding">
        <View style={styles.sheet}>
          <Text style={styles.title}>Add Regions</Text>
          <Text style={styles.subtitle}>Enter each wine's region — e.g. Pauillac, Bordeaux — this places it in your Region of Origin.</Text>
          <FlatList
            style={styles.list}
            data={wines}
            keyExtractor={(w) => w.id}
            renderItem={renderRow}
            extraData={values}
            keyboardShouldPersistTaps="handled"
            contentContainerStyle={{ paddingBottom: spacing.md }}
          />
          <TouchableOpacity style={[styles.saveBtn, (saving || toSave.length === 0) && { opacity: 0.5 }]} onPress={handleSave} disabled={saving} activeOpacity={0.85}>
            {saving ? <ActivityIndicator color={colors.gold} /> : <Text style={styles.saveBtnText}>Save Updates</Text>}
          </TouchableOpacity>
          <TouchableOpacity style={[styles.cancelBtn, saving && { opacity: 0.5 }]} onPress={close} disabled={saving}><Text style={styles.cancelText}>Close</Text></TouchableOpacity>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

// Same look as DrinkingWindowEditorModal.
const styles = StyleSheet.create({
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.6)', justifyContent: 'flex-end' },
  sheet: { backgroundColor: colors.background, borderTopLeftRadius: 20, borderTopRightRadius: 20, borderTopWidth: 1, borderColor: colors.border, paddingHorizontal: spacing.xl, paddingTop: spacing.xl, paddingBottom: spacing.lg, maxHeight: '86%' },
  title: { fontSize: 22, fontFamily: fonts.headingBold, color: colors.text, textAlign: 'center' },
  subtitle: { fontSize: 14, fontFamily: fonts.bodyRegular, color: colors.textMuted, textAlign: 'center', marginTop: 4, marginBottom: spacing.sm, lineHeight: 20 },
  altLinkWrap: { alignItems: 'center', marginBottom: spacing.md },
  altLink: { fontSize: 15, fontFamily: fonts.headingSemibold, color: colors.gold, textDecorationLine: 'underline', textAlign: 'center' },
  list: { flexGrow: 0 },
  row: { flexDirection: 'row', alignItems: 'center', gap: spacing.md, paddingVertical: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border },
  rowMain: { flex: 1, minWidth: 0 },
  // Same face and size as the blurb under the title.
  rowName: { fontSize: 14, fontFamily: fonts.bodyRegular, color: colors.textMuted, lineHeight: 20 },
  rowMeta: { fontSize: 12, fontFamily: fonts.bodyRegular, color: colors.textMuted, marginTop: 2 },
  inputWrap: { width: 150, flexShrink: 0, flexDirection: 'row', alignItems: 'center', borderWidth: 1, borderColor: colors.border, borderRadius: 10, paddingHorizontal: spacing.sm, backgroundColor: colors.surface },
  input: { flex: 1, minWidth: 0, fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, paddingVertical: 6, textAlign: 'center' },
  saveBtn: { borderWidth: 1, borderColor: colors.gold, backgroundColor: 'transparent', borderRadius: 14, paddingVertical: spacing.md, alignItems: 'center', marginTop: spacing.lg },
  saveBtnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  cancelBtn: { alignItems: 'center', paddingVertical: spacing.md },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.textMuted },
});
