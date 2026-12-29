import { Fragment, type ComponentProps, type ReactNode } from 'react';
import { Modal, View, Text, TouchableOpacity, StyleSheet, ScrollView, Platform } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';

// "Idea B" buttons (owner, 2026-12-16): every option has a gold icon and, where
// it helps, a short line saying what happens. Used on the Cellar tab, Home's
// "How Should Vinster Search?" and the rack/fridge thumbnail options.

export type IconName = ComponentProps<typeof Ionicons>['name'];
const ROSE = '#E8A0A0';

export function IconBadge({ name, size = 36, danger }: { name: IconName; size?: number; danger?: boolean }) {
  const tint = danger ? ROSE : colors.gold;
  return (
    <View style={[s.badge, { width: size, height: size, borderRadius: size / 2, borderColor: danger ? 'rgba(232,160,160,0.7)' : 'rgba(224,184,74,0.6)', backgroundColor: danger ? 'rgba(232,160,160,0.14)' : 'rgba(224,184,74,0.16)' }]}>
      <Ionicons name={name} size={Math.round(size * 0.5)} color={tint} />
    </View>
  );
}

// A full-width card row: icon, title, optional help line, chevron.
export function IconRow({ icon, title, subtitle, onPress, onLongPress, danger, disabled, large }: {
  icon: IconName; title: string; subtitle?: string; onPress: () => void; onLongPress?: () => void; danger?: boolean; disabled?: boolean;
  large?: boolean; // a headline row (bigger icon and title), e.g. Pair's two choices
}) {
  return (
    <TouchableOpacity style={[s.row, large && s.rowLarge, disabled && { opacity: 0.5 }]} onPress={onPress} onLongPress={onLongPress} delayLongPress={400} disabled={disabled} activeOpacity={0.75} accessibilityRole="button" accessibilityLabel={title}>
      <IconBadge name={icon} danger={danger} size={large ? 44 : 36} />
      <View style={s.rowText}>
        <Text style={[s.rowTitle, large && s.rowTitleLarge, danger && { color: '#F2C2C2' }]}>{title}</Text>
        {subtitle ? <Text style={s.rowSub}>{subtitle}</Text> : null}
      </View>
      <Text style={[s.chev, danger && { color: ROSE }]}>›</Text>
    </TouchableOpacity>
  );
}

// A big square tile for a screen's headline actions (Add Wines, Voice Command).
export function IconTile({ icon, title, subtitle, onPress, onLongPress }: { icon: IconName; title: string; subtitle?: string; onPress: () => void; onLongPress?: () => void }) {
  return (
    <TouchableOpacity style={s.tile} onPress={onPress} onLongPress={onLongPress} activeOpacity={0.8} accessibilityRole="button" accessibilityLabel={title}>
      <IconBadge name={icon} />
      <Text style={s.tileTitle}>{title}</Text>
      {subtitle ? <Text style={s.tileSub}>{subtitle}</Text> : null}
    </TouchableOpacity>
  );
}

// A round icon with a short label under it (tools).
export function IconTool({ icon, label, onPress, width }: { icon: IconName; label: string; onPress: () => void; width?: number }) {
  return (
    <TouchableOpacity style={[s.tool, width ? { width } : null]} onPress={onPress} activeOpacity={0.75} accessibilityRole="button" accessibilityLabel={label}>
      <IconBadge name={icon} size={46} />
      <Text style={s.toolLabel} numberOfLines={2}>{label}</Text>
    </TouchableOpacity>
  );
}

export type SheetOption = { icon: IconName; title: string; subtitle?: string; danger?: boolean; onPress: () => void };

// A pop-up of grouped icon rows. Picking an option closes the sheet first and
// runs the action once it has gone (iOS swallows a screen or picker opened
// while a modal is still dismissing).
export function OptionSheet({ visible, title, groups, onClose, showCancel = true, children }: {
  visible: boolean; title: string; groups: SheetOption[][]; onClose: () => void; showCancel?: boolean; children?: ReactNode;
}) {
  const pick = (o: SheetOption) => {
    onClose();
    if (Platform.OS === 'ios') setTimeout(o.onPress, 400); else o.onPress();
  };
  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <TouchableOpacity style={s.overlay} activeOpacity={1} onPress={onClose}>
        <TouchableOpacity activeOpacity={1} style={s.sheet} onPress={() => {}}>
          <TouchableOpacity style={s.close} onPress={onClose} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }} accessibilityLabel="Close">
            <Text style={s.closeText}>✕</Text>
          </TouchableOpacity>
          <Text style={s.title}>{title}</Text>
          <ScrollView style={{ marginTop: spacing.md }} bounces={false}>
            {groups.filter((g) => g.length).map((g, gi) => (
              <View key={gi} style={[s.group, gi > 0 && { marginTop: spacing.sm }, g.every((o) => o.danger) && { borderColor: 'rgba(232,160,160,0.45)' }]}>
                {g.map((o, i) => (
                  <Fragment key={o.title}>
                    {i > 0 ? <View style={s.groupRule} /> : null}
                    <TouchableOpacity style={s.groupRow} onPress={() => pick(o)} activeOpacity={0.7} accessibilityRole="button" accessibilityLabel={o.title}>
                      <IconBadge name={o.icon} danger={o.danger} />
                      <View style={s.rowText}>
                        <Text style={[s.rowTitle, o.danger && { color: '#F2C2C2' }]}>{o.title}</Text>
                        {o.subtitle ? <Text style={s.rowSub}>{o.subtitle}</Text> : null}
                      </View>
                      <Text style={[s.chev, o.danger && { color: ROSE }]}>›</Text>
                    </TouchableOpacity>
                  </Fragment>
                ))}
              </View>
            ))}
            {children}
          </ScrollView>
          {showCancel ? (
            <TouchableOpacity onPress={onClose} style={s.cancel}><Text style={s.cancelText}>Cancel</Text></TouchableOpacity>
          ) : null}
        </TouchableOpacity>
      </TouchableOpacity>
    </Modal>
  );
}

const s = StyleSheet.create({
  badge: { borderWidth: 1, alignItems: 'center', justifyContent: 'center', flexShrink: 0 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 12, paddingVertical: 10, paddingHorizontal: 12, borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.16)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)' },
  rowText: { flex: 1 },
  rowLarge: { paddingVertical: 14, borderColor: 'rgba(224,184,74,0.45)', backgroundColor: 'rgba(0,0,0,0.18)' },
  rowTitleLarge: { fontSize: 19, lineHeight: 23 },
  rowTitle: { fontFamily: fonts.headingBold, fontSize: 18, color: colors.text, lineHeight: 21 },
  rowSub: { fontFamily: fonts.bodyRegular, fontSize: 12, color: 'rgba(255,255,255,0.75)', marginTop: 2 },
  chev: { fontSize: 24, color: colors.gold, marginLeft: 4 },
  tile: { flex: 1, borderRadius: 16, backgroundColor: 'rgba(0,0,0,0.18)', borderWidth: 1, borderColor: 'rgba(224,184,74,0.45)', padding: 12, gap: 6 },
  tileTitle: { fontFamily: fonts.headingBold, fontSize: 19, color: colors.text },
  tileSub: { fontFamily: fonts.bodyRegular, fontSize: 12, color: 'rgba(255,255,255,0.75)', lineHeight: 16 },
  tool: { width: 74, alignItems: 'center', gap: 5 },
  toolLabel: { fontFamily: fonts.bodySemibold, fontSize: 11, color: colors.text, textAlign: 'center' },
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.6)', justifyContent: 'center', paddingHorizontal: 20 },
  sheet: { backgroundColor: colors.background, borderRadius: 18, borderWidth: 1, borderColor: 'rgba(224,184,74,0.55)', paddingTop: 24, paddingHorizontal: 18, paddingBottom: 16, maxHeight: '85%' },
  close: { position: 'absolute', top: 12, right: 14, zIndex: 2, padding: 4 },
  closeText: { fontSize: 20, color: colors.text },
  title: { fontFamily: fonts.headingBold, fontSize: 23, color: colors.text, textAlign: 'center', lineHeight: 28, paddingHorizontal: spacing.lg },
  group: { borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.14)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)', overflow: 'hidden' },
  groupRow: { flexDirection: 'row', alignItems: 'center', gap: 12, paddingVertical: 10, paddingHorizontal: 12 },
  groupRule: { height: 1, backgroundColor: 'rgba(255,255,255,0.1)' },
  cancel: { alignItems: 'center', paddingTop: spacing.md },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 16, color: colors.text },
});
