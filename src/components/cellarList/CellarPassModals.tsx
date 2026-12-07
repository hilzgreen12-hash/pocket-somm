import { useEffect, useState } from 'react';
import { Modal, View, Text, TextInput, TouchableOpacity, ScrollView, StyleSheet, ActivityIndicator } from 'react-native';
import { KeyboardAvoidingView } from 'react-native-keyboard-controller';
import { showAlert } from '../AppAlert';
import { requestCellarPass, CELLAR_PASS_WINES_PER_DAY, type CellarPass } from '../../api/cellarPass';
import { colors, spacing } from '../../constants/theme';
import { fonts } from '../../constants/fonts';

// ---- Request a Cellar Pass -------------------------------------------------

export function CellarPassRequestModal({ visible, defaults, onClose, onSent }: {
  visible: boolean;
  defaults: { cellarName: string | null; wines: number; bottles: number };
  onClose: () => void;
  onSent: (pass: CellarPass) => void;
}) {
  const [cellarName, setCellarName] = useState('');
  const [wines, setWines] = useState('');
  const [bottles, setBottles] = useState('');
  const [note, setNote] = useState('');
  const [sending, setSending] = useState(false);

  useEffect(() => {
    if (!visible) return;
    setCellarName(defaults.cellarName ?? '');
    setWines(defaults.wines > 0 ? String(defaults.wines) : '');
    setBottles(defaults.bottles > 0 ? String(defaults.bottles) : '');
    setNote('');
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [visible]);

  const wineCount = parseInt(wines, 10);
  const bottleCount = parseInt(bottles, 10);
  const ready = wineCount > 0 && bottleCount > 0 && !sending;

  async function send() {
    if (!ready) return;
    setSending(true);
    try {
      const { pass, existing } = await requestCellarPass({
        cellarName: cellarName.trim() || null,
        wineCount,
        bottleCount,
        note: note.trim() || null,
      });
      onSent(pass);
      onClose();
      showAlert(existing
        ? { title: 'You already have a Cellar Pass', body: pass.status === 'approved' ? 'Your Cellar Pass is approved — start it from Your Full Cellar List.' : "Your earlier request is still being reviewed. We'll let you know in Your Full Cellar List once it's approved." }
        : { title: 'Request sent', body: "We'll review your Cellar Pass request and let you know in Your Full Cellar List once it's approved." });
    } catch (e) {
      showAlert({ title: 'Could not send your request', body: e instanceof Error ? e.message : 'Please try again.' });
    } finally {
      setSending(false);
    }
  }

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <KeyboardAvoidingView behavior="padding" style={styles.overlay}>
        <View style={styles.sheet}>
          <ScrollView keyboardShouldPersistTaps="handled" showsVerticalScrollIndicator={false}>
            <Text style={styles.title}>Request a Cellar Pass</Text>
            <Text style={styles.body}>
              A Cellar Pass lets Vinster fill in critic scores, market values, drinking windows, tasting notes and label images for every wine in your imported cellar, in one go. Tell us about your cellar and we'll review your request.
            </Text>

            <Text style={styles.label}>Cellar Name</Text>
            <TextInput style={styles.input} value={cellarName} onChangeText={setCellarName} placeholder="e.g. Large Wine Rack" placeholderTextColor={colors.textMuted} maxLength={200} />

            <View style={styles.pair}>
              <View style={styles.pairItem}>
                <Text style={styles.label}>How Many Wines?</Text>
                <TextInput style={styles.input} value={wines} onChangeText={(t) => setWines(t.replace(/[^0-9]/g, ''))} keyboardType="number-pad" inputAccessoryViewID="numpadDone" maxLength={6} />
              </View>
              <View style={styles.pairItem}>
                <Text style={styles.label}>How Many Bottles?</Text>
                <TextInput style={styles.input} value={bottles} onChangeText={(t) => setBottles(t.replace(/[^0-9]/g, ''))} keyboardType="number-pad" inputAccessoryViewID="numpadDone" maxLength={7} />
              </View>
            </View>

            <Text style={styles.label}>Anything We Should Know? (Optional)</Text>
            <TextInput style={[styles.input, styles.noteInput]} value={note} onChangeText={setNote} multiline maxLength={1000} textAlignVertical="top" />

            <View style={styles.reminder}>
              <Text style={styles.reminderTitle}>Purchase Prices</Text>
              <Text style={styles.reminderBody}>
                Please include purchase prices wherever possible. Vinster can look up what your wines are worth today, but only you know what you paid — with both, your Cellar Statistics can show how your cellar has grown in value. You can add them at any time with Import Purchase Price Document in Your Full Cellar List.
              </Text>
            </View>

            <TouchableOpacity style={[styles.btn, !ready && styles.btnDisabled]} disabled={!ready} onPress={send} activeOpacity={0.85}>
              {sending ? <ActivityIndicator color={colors.gold} /> : <Text style={styles.btnText}>Send Request</Text>}
            </TouchableOpacity>
            <TouchableOpacity style={styles.cancel} onPress={onClose} hitSlop={{ top: 8, bottom: 8, left: 16, right: 16 }}>
              <Text style={styles.cancelText}>Cancel</Text>
            </TouchableOpacity>
          </ScrollView>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

// ---- Cellar Pass Terms (accepted before the first run) ----------------------

const days = (wines: number) => Math.max(1, Math.ceil(wines / CELLAR_PASS_WINES_PER_DAY));

export function cellarPassTerms(wineCount: number): string[] {
  return [
    "Your Cellar Pass fills in critic scores, market values, drinking windows, tasting notes, Inside Line notes and label images for the imported wines in your cellar that don't have them yet.",
    `Each Cellar Pass fills up to ${CELLAR_PASS_WINES_PER_DAY} wines a day, so a large cellar takes several days — yours, at ${wineCount} wines, will take around ${days(wineCount)} ${days(wineCount) === 1 ? 'day' : 'days'}. Come back each day and tap Continue Cellar Pass. Vinster may also pause your Pass for the day when it is busy, so scans and wine cards keep working for everyone.`,
    'Keep Vinster open on Your Full Cellar List while your Pass runs. If you leave, it stops safely — tap Update beside your imported wines, then Continue Cellar Pass, to carry on where you left off.',
    'Vinster only fills blanks. Anything you or your import already supplied — names, regions, prices, notes — is never changed.',
    "Market values come from Wine-Searcher where it lists your wine; otherwise they are Vinster's own estimate, as on any wine card. Values and scores are a guide, not a valuation for insurance or sale.",
    'Label images are found on the web. They show the wine, but may not show your exact bottle or vintage.',
    "Wines Vinster can't identify are left as they are. Vinster never invents details for a wine it doesn't recognise.",
    "Purchase prices aren't looked up. Please add what you paid wherever possible.",
    'Each imported wine is filled once per Pass. Your Cellar Pass ends when every imported wine has been tried.',
  ];
}

export function CellarPassTermsModal({ visible, wineCount, onAccept, onCancel }: {
  visible: boolean;
  wineCount: number;
  onAccept: () => Promise<void> | void;
  onCancel: () => void;
}) {
  const [busy, setBusy] = useState(false);
  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onCancel}>
      <View style={styles.overlay}>
        <View style={styles.sheet}>
          <ScrollView showsVerticalScrollIndicator={false}>
            <Text style={styles.title}>Cellar Pass Terms</Text>
            <Text style={styles.body}>Your Cellar Pass has been approved. Before it starts, please read and accept these terms.</Text>
            {cellarPassTerms(wineCount).map((t, i) => (
              <View key={i} style={styles.termRow}>
                <Text style={styles.termNum}>{i + 1}.</Text>
                <Text style={styles.termText}>{t}</Text>
              </View>
            ))}
            <TouchableOpacity
              style={[styles.btn, busy && styles.btnDisabled]}
              disabled={busy}
              onPress={async () => { setBusy(true); try { await onAccept(); } finally { setBusy(false); } }}
              activeOpacity={0.85}
            >
              {busy ? <ActivityIndicator color={colors.gold} /> : <Text style={styles.btnText}>Accept and Start</Text>}
            </TouchableOpacity>
            <TouchableOpacity style={styles.cancel} onPress={onCancel} hitSlop={{ top: 8, bottom: 8, left: 16, right: 16 }}>
              <Text style={styles.cancelText}>Not Now</Text>
            </TouchableOpacity>
          </ScrollView>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.7)', justifyContent: 'center', paddingHorizontal: spacing.lg, paddingTop: 64, paddingBottom: 40 },
  sheet: { maxHeight: '100%', backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.gold, padding: spacing.lg },
  title: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, textAlign: 'center', letterSpacing: 0.5, marginBottom: spacing.sm },
  body: { fontFamily: fonts.bodyRegular, fontSize: 15, lineHeight: 21, color: colors.text, textAlign: 'center', marginBottom: spacing.md },
  label: { fontFamily: fonts.bodySemibold, fontSize: 13, color: colors.gold, textTransform: 'uppercase', letterSpacing: 0.5, marginTop: spacing.sm, marginBottom: spacing.xs },
  input: { borderWidth: 1, borderColor: colors.border, borderRadius: 10, paddingHorizontal: spacing.md, paddingVertical: spacing.sm, fontSize: 16, fontFamily: fonts.bodyRegular, color: colors.text, backgroundColor: colors.surface },
  noteInput: { minHeight: 80 },
  pair: { flexDirection: 'row', gap: spacing.md },
  pairItem: { flex: 1 },
  reminder: { marginTop: spacing.lg, borderWidth: 1, borderColor: colors.gold, borderRadius: 12, padding: spacing.md },
  reminderTitle: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold, textAlign: 'center', marginBottom: spacing.xs },
  reminderBody: { fontFamily: fonts.bodyRegular, fontSize: 14, lineHeight: 20, color: colors.text, textAlign: 'center' },
  termRow: { flexDirection: 'row', gap: spacing.sm, marginBottom: spacing.sm },
  termNum: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.gold, width: 20 },
  termText: { flex: 1, fontFamily: fonts.bodyRegular, fontSize: 14, lineHeight: 20, color: colors.text },
  btn: { marginTop: spacing.lg, borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, alignItems: 'center', minHeight: 42, justifyContent: 'center' },
  btnDisabled: { opacity: 0.5 },
  btnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  cancel: { alignSelf: 'center', marginTop: spacing.md },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 15, color: '#FFFFFF', textDecorationLine: 'underline' },
});
