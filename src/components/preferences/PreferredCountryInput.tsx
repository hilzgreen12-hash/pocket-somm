import { TextInput, StyleSheet } from 'react-native';
import { colors } from '../../constants/theme';
import { fonts } from '../../constants/fonts';

interface Props {
  value: string;
  onChange: (text: string) => void;
  placeholder?: string;
}

// Free-text "preferred country of origin" for the wine picks — deliberately an
// input rather than a picker so any country (or a loose phrase like "somewhere
// Italian") is allowed. Mirrors FoodPairingInput's look: gold once it has
// content so the entry is acknowledged immediately.
export function PreferredCountryInput({ value, onChange, placeholder = 'e.g. France, Burgundy, Piedmont…' }: Props) {
  const confirmed = value.trim().length > 0;
  return (
    <TextInput
      style={[styles.input, confirmed && styles.inputConfirmed]}
      value={value}
      onChangeText={onChange}
      placeholder={placeholder}
      placeholderTextColor="rgba(255,255,255,0.25)"
      autoCapitalize="words"
      autoCorrect={false}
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
