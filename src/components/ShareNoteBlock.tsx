import { View, Text, StyleSheet } from 'react-native';
import { share } from '../constants/theme';

// The sharer's own note on a share card — a ruled block with a small label
// ("Review Note", "Lineup Note"…). Same look as the recipe card's Pairing Note.
export function ShareNoteBlock({ note, label = 'Note' }: { note?: string | null; label?: string }) {
  if (!note?.trim()) return null;
  return (
    <View style={styles.block}>
      <Text style={styles.label}>{label}</Text>
      <Text style={styles.note} numberOfLines={8}>{note.trim()}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  block: { marginTop: 40, borderTopWidth: 2, borderColor: share.brand, paddingTop: 28, gap: 10 },
  label: { fontFamily: 'CormorantGaramond_600SemiBold', fontSize: 28, color: share.brand, textTransform: 'uppercase', letterSpacing: 4, textAlign: 'center' },
  note: { fontFamily: 'CormorantGaramond_400Regular', fontSize: 34, lineHeight: 46, color: share.ink, textAlign: 'center' },
});
