import { useEffect, useState } from 'react';
import { Modal, View, Text, TextInput, TouchableOpacity, StyleSheet } from 'react-native';
import { KeyboardAvoidingView } from 'react-native-keyboard-controller';
import { registerShareNoteHost, type ShareNoteRequest } from '../services/shareNote';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';

// The "Add A Note" pop-up before a share — Confirm Note or No Note — with the
// note then shown on the share card. Mounted once in the app root; driven by
// askShareNote(). Same look as the recipe's Pairing Notes pop-up.
export function ShareNoteHost() {
  const [req, setReq] = useState<(ShareNoteRequest & { resolve: (n: string | null | undefined) => void }) | null>(null);
  const [draft, setDraft] = useState('');

  useEffect(() => {
    registerShareNoteHost((p) => { setDraft(''); setReq(p); });
    return () => registerShareNoteHost(null);
  }, []);

  const finish = (note: string | null | undefined) => {
    const r = req;
    setReq(null);
    r?.resolve(note);
  };

  return (
    <Modal visible={!!req} transparent animationType="fade" onRequestClose={() => finish(undefined)}>
      <KeyboardAvoidingView behavior="padding" style={styles.overlay}>
        <View style={styles.sheet}>
          <Text style={styles.title}>{req?.title ?? 'Note'}</Text>
          {req?.name ? <Text style={styles.name} numberOfLines={3}>{req.name}</Text> : null}
          {req?.detail ? <Text style={styles.detail} numberOfLines={2}>{req.detail}</Text> : null}
          <Text style={styles.label}>Add A Note</Text>
          <TextInput
            style={styles.input}
            value={draft}
            onChangeText={setDraft}
            placeholder="A few words for whoever you're sending it to…"
            placeholderTextColor={colors.textMuted}
            multiline
            maxLength={400}
            textAlignVertical="top"
          />
          <TouchableOpacity
            style={[styles.btn, !draft.trim() && { opacity: 0.5 }]}
            disabled={!draft.trim()}
            onPress={() => finish(draft.trim())}
            activeOpacity={0.85}
          >
            <Text style={styles.btnText}>Confirm Note</Text>
          </TouchableOpacity>
          <TouchableOpacity style={[styles.btn, { marginTop: spacing.sm }]} onPress={() => finish(null)} activeOpacity={0.85}>
            <Text style={styles.btnText}>No Note</Text>
          </TouchableOpacity>
          <TouchableOpacity style={styles.cancel} onPress={() => finish(undefined)} hitSlop={{ top: 8, bottom: 8, left: 16, right: 16 }}>
            <Text style={styles.cancelText}>Cancel</Text>
          </TouchableOpacity>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  );
}

const styles = StyleSheet.create({
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.7)', justifyContent: 'center', paddingHorizontal: spacing.xl },
  sheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.gold, padding: spacing.lg },
  title: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, textAlign: 'center', letterSpacing: 0.5, marginBottom: spacing.md },
  name: { fontFamily: fonts.headingSemibold, fontSize: 18, color: colors.gold, textAlign: 'center' },
  detail: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted, textAlign: 'center', marginTop: 4 },
  label: { fontFamily: fonts.bodySemibold, fontSize: 13, color: colors.gold, textTransform: 'uppercase', letterSpacing: 0.5, marginTop: spacing.lg, marginBottom: spacing.xs },
  input: { minHeight: 120, borderWidth: 1, borderColor: colors.border, borderRadius: 10, padding: spacing.md, fontSize: 16, fontFamily: fonts.bodyRegular, color: colors.text, backgroundColor: colors.surface, marginBottom: spacing.md },
  btn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, alignItems: 'center' },
  btnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  cancel: { alignSelf: 'center', marginTop: spacing.md },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 15, color: '#FFFFFF', textDecorationLine: 'underline' },
});
