import { parsePriceText } from '../utils/priceInput';
import { useEffect, useRef, useState } from 'react';
import { Modal, View, Text, TextInput, TouchableOpacity, FlatList, StyleSheet, ActivityIndicator } from 'react-native';
import { KeyboardAvoidingView } from 'react-native-keyboard-controller';
import { updateCellarWine, stampPurchasePriceDate } from '../api/cellar';
import { bottleSizeCl } from './BottleSizePicker';
import { CURRENCIES } from '../constants/currency';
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

function symbolFor(code: string): string {
  return CURRENCIES.find((c) => c.code === code.toUpperCase())?.symbol ?? code;
}

type ValueField = 'estimated_value' | 'purchase_price';

interface Props {
  visible: boolean;
  title: string;
  subtitle: string;
  // Which value the user is entering. Estimated value is stamped as a
  // user-supplied source; purchase price just records the price.
  field: ValueField;
  // Which value to PRE-FILL each input from when the sheet opens. Defaults to
  // `field`. Set it to seed from the OTHER value — e.g. "Input Current Values"
  // pre-fills the purchase inputs with each wine's current (estimated) value,
  // while still SAVING to purchase_price.
  seedField?: ValueField;
  // Save pre-filled rows the user left as they were. Only for a sheet whose
  // pre-fill IS the proposal ("Input Current Values"); otherwise an untouched
  // row is not written, so reviewing an estimate doesn't confirm it.
  saveUntouched?: boolean;
  wines: CellarWine[];
  // The user's default currency, for rows with no other value to match.
  currency: string;
  // Optional gold prompt below the blurb to switch to entering the OTHER value
  // (e.g. "Input Current Values" from the purchase-price editor).
  altAction?: { label: string; onPress: () => void };
  onClose: () => void;
  onSaved: () => void;
}

// The currency a row's figure is entered and saved in: that of the wine's other
// value when it has one, so purchase price and current value stay like-for-like
// (Change Since Purchase only compares wines whose two values share a currency),
// else the user's default. Each row shows its own symbol.
function rowCurrency(w: CellarWine, field: ValueField, fallback: string): string {
  if (field === 'estimated_value') return (w.purchase_price != null && w.purchase_price_currency) || fallback;
  return (w.estimated_value != null && w.estimated_value_currency) || fallback;
}

// A list of wines (lineup-input style rows) each with a per-bottle value input,
// so the user can fill in the values Vinster couldn't find — estimated current
// value, or purchase price. Only rows with a positive number the user entered
// or changed are written.
export function WineValueEditorModal({ visible, title, subtitle, field, seedField, saveUntouched, wines, currency, altAction, onClose, onSaved }: Props) {
  const [values, setValues] = useState<Record<string, string>>({});
  const [saving, setSaving] = useState(false);
  // What each input was pre-filled with, to tell the rows the user changed.
  const seededRef = useRef<Record<string, string>>({});

  // Seed each input with the wine's CURRENT value for this field when the sheet
  // opens (empty for "missing value" wines, the existing estimate for a review),
  // so the user can double-check and adjust. Runs only on open, never mid-edit.
  const winesRef = useRef(wines); winesRef.current = wines;
  const fieldRef = useRef(field); fieldRef.current = field;
  const seedFieldRef = useRef(seedField); seedFieldRef.current = seedField;
  useEffect(() => {
    if (!visible) return;
    const from = seedFieldRef.current ?? fieldRef.current;
    // A value seeding a purchase price is rounded to whole units.
    const rounded = from === 'estimated_value' && fieldRef.current === 'purchase_price';
    const init: Record<string, string> = {};
    for (const w of winesRef.current) {
      const cur = from === 'purchase_price' ? w.purchase_price : w.estimated_value;
      if (cur != null) init[w.id] = String(rounded ? Math.round(Number(cur)) : cur);
    }
    seededRef.current = init;
    setValues(init);
    // Re-seed when the value type switches (e.g. "Input Current Values" from the
    // purchase editor) so the inputs reflect the new field, not the old entries.
  }, [visible, field, seedField]);

  function setVal(id: string, text: string) {
    // Keep what's typed (digits, one '.', commas) — commas are interpreted only
    // when saving, so "1,250" isn't turned into a decimal mid-typing.
    const cleaned = text.replace(/[^0-9.,]/g, '').replace(/(\.[\d,]*)\./g, '$1');
    setValues((v) => ({ ...v, [id]: cleaned }));
  }

  const toSave = Object.entries(values)
    .filter(([id, s]) => saveUntouched || s !== seededRef.current[id])
    .map(([id, s]) => ({ id, n: parsePriceText(s) }))
    .filter((e) => Number.isFinite(e.n) && e.n > 0);

  async function handleSave() {
    if (saving) return;
    if (toSave.length === 0) { onClose(); return; }
    setSaving(true);
    let anySaved = false;
    try {
      for (const e of toSave) {
        const w = winesRef.current.find((x) => x.id === e.id);
        if (!w) continue;
        const cur = rowCurrency(w, field, currency);
        if (field === 'estimated_value') {
          await updateCellarWine(e.id, {
            estimated_value: e.n,
            estimated_value_currency: cur,
            estimated_value_source: 'user',
            estimated_value_ws_down: false,
            estimated_value_at: new Date().toISOString(),
            // The user's own figure has no market spread.
            estimated_value_low: null,
            estimated_value_high: null,
            estimated_value_scope: null,
          });
        } else {
          await updateCellarWine(e.id, {
            purchase_price: e.n,
            purchase_price_currency: cur,
            // The user has now confirmed/entered it — no longer an estimate.
            purchase_price_estimated: false,
          });
          void stampPurchasePriceDate(e.id);
        }
        anySaved = true;
      }
      setValues({});
      onSaved();
    } catch (err) {
      // A mid-loop failure still persisted the earlier writes — invalidate so
      // Stats reflects them instead of showing stale pre-edit totals.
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
        <Text style={styles.sym}>{symbolFor(rowCurrency(w, field, currency))}</Text>
        <TextInput
          style={styles.input}
          value={values[w.id] ?? ''}
          onChangeText={(t) => setVal(w.id, t)}
          placeholder="0"
          placeholderTextColor={colors.textMuted}
          keyboardType="decimal-pad" returnKeyType="done"
        />
      </View>
    </View>
  );

  return (
    <Modal visible={visible} transparent animationType="slide" onRequestClose={close}>
      <KeyboardAvoidingView style={styles.overlay} behavior="padding">
        <View style={styles.sheet}>
          <Text style={styles.title}>{title}</Text>
          <Text style={styles.subtitle}>{subtitle}</Text>
          {altAction ? (
            <TouchableOpacity onPress={altAction.onPress} activeOpacity={0.7} style={styles.altLinkWrap}>
              <Text style={styles.altLink}>{altAction.label}</Text>
            </TouchableOpacity>
          ) : null}
          {/* Virtualised: these lists can run to thousands of wines. */}
          <FlatList
            style={styles.list}
            data={wines}
            keyExtractor={(w) => w.id}
            renderItem={renderRow}
            extraData={values}
            keyboardShouldPersistTaps="handled"
            contentContainerStyle={{ paddingBottom: spacing.md }}
          />
          <TouchableOpacity style={[styles.saveBtn, (saving || toSave.length === 0) && { opacity: 0.5 }]} onPress={handleSave} disabled={saving || toSave.length === 0} activeOpacity={0.85}>
            {saving ? <ActivityIndicator color={colors.gold} /> : <Text style={styles.saveBtnText}>Save Updates</Text>}
          </TouchableOpacity>
          <TouchableOpacity style={[styles.cancelBtn, saving && { opacity: 0.5 }]} onPress={close} disabled={saving}><Text style={styles.cancelText}>Close</Text></TouchableOpacity>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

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
  // A fixed width: a growing input pushed the wine's name out of the row.
  inputWrap: { width: 104, flexShrink: 0, flexDirection: 'row', alignItems: 'center', borderWidth: 1, borderColor: colors.border, borderRadius: 10, paddingHorizontal: spacing.sm, backgroundColor: colors.surface },
  sym: { fontSize: 15, fontFamily: fonts.bodySemibold, color: colors.textMuted, marginRight: 2 },
  input: { flex: 1, minWidth: 0, fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, paddingVertical: 6 },
  saveBtn: { borderWidth: 1, borderColor: colors.gold, backgroundColor: 'transparent', borderRadius: 14, paddingVertical: spacing.md, alignItems: 'center', marginTop: spacing.lg },
  saveBtnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  cancelBtn: { alignItems: 'center', paddingVertical: spacing.md },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.textMuted },
});
