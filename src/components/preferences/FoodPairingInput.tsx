import { TextInput, StyleSheet } from 'react-native';
import { colors } from '../../constants/theme';
import { fonts } from '../../constants/fonts';

interface Props {
  value: string;
  onChange: (text: string) => void;
}

export function FoodPairingInput({ value, onChange }: Props) {
  // Gold as soon as the field has content, so the user sees their entry
  // acknowledged immediately — even while typing, before they tap away —
  // mirroring how the other preference inputs confirm a selection.
  const confirmed = value.trim().length > 0;
  return (
    <TextInput
      style={[styles.input, confirmed && styles.inputConfirmed]}
      value={value}
      onChangeText={onChange}
      placeholder="e.g. rack of lamb, truffle risotto, grilled sea bass…"
      placeholderTextColor="rgba(255,255,255,0.25)"
      multiline
      // Grow with the text instead of scrolling inside a one-line box — on
      // Android the wrapped text scrolled up out of sight under the question
      // (owner, 2026-12-15).
      scrollEnabled={false}
    />
  );
}

const styles = StyleSheet.create({
  input: {
    paddingVertical: 6,
    fontSize: 17,
    lineHeight: 23,
    fontFamily: fonts.bodyRegular,
    color: '#FFFFFF',
    minHeight: 44,
    textAlignVertical: 'top',
    alignSelf: 'stretch',
    textAlign: 'center',
  },
  inputConfirmed: {
    color: colors.gold,
  },
});
