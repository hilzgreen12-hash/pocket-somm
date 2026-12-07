import { InputAccessoryView, View, TouchableOpacity, Text, Keyboard, Platform, StyleSheet } from 'react-native';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';

// iPhone number pads have no return key, so a number field couldn't be closed
// (owner, 2026-12-07). One "Done" bar, mounted once at the root; number fields
// opt in with inputAccessoryViewID={NUMPAD_DONE_ID}. Android has its own key.
export const NUMPAD_DONE_ID = 'numpadDone';

export function NumpadDoneBar() {
  if (Platform.OS !== 'ios') return null;
  return (
    <InputAccessoryView nativeID={NUMPAD_DONE_ID}>
      <View style={styles.bar}>
        <TouchableOpacity onPress={() => Keyboard.dismiss()} hitSlop={{ top: 8, bottom: 8, left: 16, right: 16 }} accessibilityRole="button">
          <Text style={styles.done}>Done</Text>
        </TouchableOpacity>
      </View>
    </InputAccessoryView>
  );
}

const styles = StyleSheet.create({
  bar: { flexDirection: 'row', justifyContent: 'flex-end', paddingHorizontal: spacing.lg, paddingVertical: spacing.sm, backgroundColor: colors.surface, borderTopWidth: 1, borderTopColor: colors.border },
  done: { fontFamily: fonts.headingSemibold, fontSize: 17, color: colors.gold },
});
