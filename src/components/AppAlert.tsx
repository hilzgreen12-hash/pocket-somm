import { useEffect, useState } from 'react';
import { Modal, View, Text, TouchableOpacity, StyleSheet, Platform, Keyboard, ScrollView } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import type { ComponentProps } from 'react';
import { FullWindowOverlay } from 'react-native-screens';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';

// 'link' = a white underlined text link beneath the buttons (e.g. View Last Result).
type AppAlertButtonStyle = 'default' | 'cancel' | 'destructive' | 'gold' | 'link';

type AppAlertButton = {
  text: string;
  onPress?: () => void;
  style?: AppAlertButtonStyle;
  // A divider line between button groups (renders a rule, not a tappable row).
  separator?: boolean;
};

// Idea B options (owner, 2026-12-17): an icon, a title, an optional help line.
export type AppAlertOption = {
  icon: ComponentProps<typeof Ionicons>['name'];
  title: string;
  subtitle?: string;
  danger?: boolean;
  onPress: () => void;
};

type AppAlertOptions = {
  title: string;
  // Idea B pop-ups: up to two side-by-side tiles, then groups of icon rows.
  // Buttons still render beneath (links, Cancel).
  tiles?: AppAlertOption[];
  rows?: AppAlertOption[][];
  body?: string;
  // An italicised note rendered below the body — for secondary asides (e.g.
  // "this can take a while") that shouldn't read with the same weight as the body.
  note?: string;
  buttons?: AppAlertButton[];
  dismissable?: boolean;
  // Show a close "✕" in the top-right of the sheet (in addition to any buttons).
  showCloseX?: boolean;
};

let setAlertImpl: ((opts: AppAlertOptions | null) => void) | null = null;
// One alert shows at a time; any raised meanwhile wait their turn (a second
// alert used to replace the first before the user had read it).
let current: AppAlertOptions | null = null;
const queue: AppAlertOptions[] = [];

function showNext() {
  current = queue.shift() ?? null;
  setAlertImpl?.(current);
}

// Any connectivity failure — whatever raw wording the underlying fetch / Supabase
// edge-function call produced — surfaces as ONE friendly popup app-wide, instead
// of "scan label: failed to send a request to the edge function" and the like.
const OFFLINE_ALERT: AppAlertOptions = {
  title: 'No Connection',
  body: 'Please move into a wifi zone to complete this function.',
};
const OFFLINE_PATTERNS = [
  'failed to send a request to the edge function',
  'network request failed',
  'failed to fetch',
  'load failed',
  'the internet connection appears to be offline',
  'could not connect to the server',
  'connection appears to be offline',
  'networkerror',
  'timed out',
  'timeout',
  'econnrefused',
  'enotfound',
  'econnreset',
  'econnaborted',
];

function isOfflineText(s: string | null | undefined): boolean {
  const t = (s ?? '').toLowerCase();
  return !!t && OFFLINE_PATTERNS.some((p) => t.includes(p));
}

// An Idea B options pop-up — the rack thumbnail menu's look, app-wide.
export function showOptions(options: AppAlertOptions) {
  showAlert({ buttons: [{ text: 'Cancel', style: 'cancel' }], ...options });
}

export function showAlert(options: AppAlertOptions) {
  // Collapse any raw connectivity error into the single offline popup.
  const opts = (isOfflineText(options.body) || isOfflineText(options.title)) ? OFFLINE_ALERT : options;
  if (!setAlertImpl) {
    if (__DEV__) console.warn('AppAlertHost not mounted; alert dropped:', opts.title);
    return;
  }
  // Several failures while offline still make one "No Connection".
  if (opts === OFFLINE_ALERT && (current === OFFLINE_ALERT || queue.includes(OFFLINE_ALERT))) return;
  if (current) { queue.push(opts); return; }
  current = opts;
  setAlertImpl(opts);
}

function isCancelStyle(s?: AppAlertButtonStyle) {
  return s === 'cancel';
}

export function AppAlertHost() {
  const [opts, setOpts] = useState<AppAlertOptions | null>(null);

  useEffect(() => {
    setAlertImpl = setOpts;
    return () => { setAlertImpl = null; current = null; queue.length = 0; };
  }, []);

  function close() {
    showNext();
  }

  // A button that opens another alert shows it straight away; otherwise the
  // next waiting alert (if any) follows.
  function handleOption(o: AppAlertOption) {
    current = null;
    o.onPress();
    if (!current) showNext();
  }

  function handlePress(btn: AppAlertButton) {
    current = null;
    btn.onPress?.();
    if (!current) showNext();
  }

  const visible = opts !== null;
  const dismissable = opts?.dismissable !== false;
  const rawButtons = opts?.buttons ?? [{ text: 'OK' }];
  // Render primary actions first, cancel as text link at the bottom
  const primary = rawButtons.filter((b) => !isCancelStyle(b.style) && b.style !== 'link');
  const links = rawButtons.filter((b) => b.style === 'link');
  const cancels = rawButtons.filter((b) => isCancelStyle(b.style));

  // iPhone: a React Native Modal is presented by the view controller that holds
  // it — for this root-level host that's the app's root, which can't present a
  // second screen while another Modal (Add Your Wine Review, a review pop-up…)
  // is already up. iOS then silently drops the alert, so e.g. "please add a
  // location" never showed and Save looked broken. FullWindowOverlay draws in
  // its own window above everything instead. Android dialogs stack fine.
  useEffect(() => { if (visible && Platform.OS === 'ios') Keyboard.dismiss(); }, [visible]);

  const content = (
      <TouchableOpacity style={styles.overlay} activeOpacity={1} onPress={dismissable ? close : undefined}>
        <TouchableOpacity activeOpacity={1} style={styles.sheet} onPress={() => {}}>
          {opts?.showCloseX ? (
            <TouchableOpacity style={styles.closeX} onPress={close} hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}>
              <Text style={styles.closeXText}>✕</Text>
            </TouchableOpacity>
          ) : null}
          {opts?.title ? <Text style={styles.title}>{opts.title}</Text> : null}
          {opts?.body ? <Text style={styles.body}>{opts.body}</Text> : null}
          {opts?.note ? <Text style={styles.note}>{opts.note}</Text> : null}

          {opts?.tiles?.length || opts?.rows?.length ? (
            <ScrollView style={styles.optScroll} bounces={false}>
              {opts?.tiles?.length ? (
                <View style={styles.tileRow}>
                  {opts.tiles.map((o) => (
                    <TouchableOpacity key={o.title} style={styles.optTile} onPress={() => handleOption(o)} activeOpacity={0.75} accessibilityRole="button" accessibilityLabel={o.title}>
                      <View style={styles.badge}><Ionicons name={o.icon} size={17} color={colors.gold} /></View>
                      <Text style={styles.optTileTitle}>{o.title}</Text>
                      {o.subtitle ? <Text style={styles.optSub}>{o.subtitle}</Text> : null}
                    </TouchableOpacity>
                  ))}
                </View>
              ) : null}
              {(opts?.rows ?? []).filter((g) => g.length).map((g, gi) => (
                <View key={gi} style={[styles.optGroup, g.every((o) => o.danger) && styles.optGroupDanger]}>
                  {g.map((o, i) => (
                    <TouchableOpacity key={o.title} style={[styles.optRow, i > 0 && styles.optRowRule]} onPress={() => handleOption(o)} activeOpacity={0.7} accessibilityRole="button" accessibilityLabel={o.title}>
                      <View style={[styles.badge, o.danger && styles.badgeDanger]}><Ionicons name={o.icon} size={17} color={o.danger ? '#E8A0A0' : colors.gold} /></View>
                      <View style={{ flex: 1 }}>
                        <Text style={[styles.optTitle, o.danger && { color: '#F2C2C2' }]}>{o.title}</Text>
                        {o.subtitle ? <Text style={styles.optSub}>{o.subtitle}</Text> : null}
                      </View>
                      <Text style={[styles.optChev, o.danger && { color: '#E8A0A0' }]}>›</Text>
                    </TouchableOpacity>
                  ))}
                </View>
              ))}
            </ScrollView>
          ) : null}

          <View style={styles.primaryStack}>
            {primary.map((btn, i) => {
              if (btn.separator) return <View key={i} style={styles.alertSep} />;
              const isDestructive = btn.style === 'destructive';
              return (
                <TouchableOpacity
                  key={i}
                  style={[styles.primaryBtn, isDestructive && styles.primaryBtnDestructive]}
                  onPress={() => handlePress(btn)}
                  activeOpacity={0.8}
                >
                  <Text style={[styles.primaryBtnText, isDestructive && styles.primaryBtnTextDestructive]}>
                    {btn.text}
                  </Text>
                </TouchableOpacity>
              );
            })}
          </View>

          {links.map((btn, i) => (
            <TouchableOpacity key={`link-${i}`} onPress={() => handlePress(btn)} style={styles.cancelBtn}>
              <Text style={styles.linkBtnText}>{btn.text}</Text>
            </TouchableOpacity>
          ))}

          {cancels.map((btn, i) => (
            <TouchableOpacity key={i} onPress={() => handlePress(btn)} style={styles.cancelBtn}>
              <Text style={styles.cancelBtnText}>{btn.text}</Text>
            </TouchableOpacity>
          ))}
        </TouchableOpacity>
      </TouchableOpacity>
  );

  if (Platform.OS === 'ios') {
    return visible ? (
      <FullWindowOverlay>
        <View style={StyleSheet.absoluteFill}>{content}</View>
      </FullWindowOverlay>
    ) : null;
  }
  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={dismissable ? close : undefined}>
      {content}
    </Modal>
  );
}

const styles = StyleSheet.create({
  optScroll: { maxHeight: 520, marginTop: spacing.xs },
  tileRow: { flexDirection: 'row', gap: spacing.sm, marginTop: spacing.sm },
  optTile: { flex: 1, borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.14)', borderWidth: 1, borderColor: 'rgba(224,184,74,0.45)', padding: spacing.sm, alignItems: 'center', gap: 6 },
  optTileTitle: { fontFamily: fonts.headingBold, fontSize: 17, color: colors.text, textAlign: 'center' },
  optGroup: { borderRadius: 14, backgroundColor: 'rgba(0,0,0,0.14)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.12)', overflow: 'hidden', marginTop: spacing.sm },
  optGroupDanger: { borderColor: 'rgba(232,160,160,0.45)' },
  optRow: { flexDirection: 'row', alignItems: 'center', gap: 12, paddingVertical: 9, paddingHorizontal: 12 },
  optRowRule: { borderTopWidth: 1, borderTopColor: 'rgba(255,255,255,0.1)' },
  badge: { width: 34, height: 34, borderRadius: 17, borderWidth: 1, borderColor: 'rgba(224,184,74,0.6)', backgroundColor: 'rgba(224,184,74,0.16)', alignItems: 'center', justifyContent: 'center' },
  badgeDanger: { borderColor: 'rgba(232,160,160,0.7)', backgroundColor: 'rgba(232,160,160,0.14)' },
  optTitle: { fontFamily: fonts.headingBold, fontSize: 17, color: colors.text, lineHeight: 20 },
  optSub: { fontFamily: fonts.bodyRegular, fontSize: 12, color: 'rgba(255,255,255,0.75)', marginTop: 1 },
  optChev: { fontSize: 22, color: colors.gold },
  overlay: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.65)',
    justifyContent: 'center',
    alignItems: 'center',
    paddingHorizontal: spacing.xl,
  },
  sheet: {
    backgroundColor: colors.background,
    borderRadius: 16,
    borderWidth: 1,
    borderColor: colors.border,
    padding: spacing.xl,
    width: '100%',
    maxWidth: 420,
  },
  closeX: { position: 'absolute', top: spacing.sm, right: spacing.sm, zIndex: 10, padding: 4 },
  closeXText: { fontFamily: fonts.bodyRegular, fontSize: 18, color: colors.textMuted },
  title: {
    fontFamily: fonts.headingBold,
    fontSize: 22,
    color: colors.text,
    textAlign: 'center',
    letterSpacing: 0.5,
    marginBottom: spacing.sm,
  },
  body: {
    // Modal body — Inter
    fontFamily: fonts.bodyRegular,
    fontSize: 16,
    color: '#FFFFFF',
    textAlign: 'center',
    lineHeight: 22,
    marginBottom: spacing.lg,
  },
  note: {
    fontFamily: fonts.bodyItalic,
    fontSize: 14,
    color: colors.textMuted,
    textAlign: 'center',
    lineHeight: 20,
    marginTop: -spacing.sm,
    marginBottom: spacing.lg,
  },
  primaryStack: { gap: spacing.sm },
  alertSep: { height: 1, backgroundColor: colors.goldDim, opacity: 0.5, marginVertical: spacing.xs, alignSelf: 'stretch' },
  primaryBtn: {
    borderWidth: 1,
    borderColor: colors.gold,
    borderRadius: 12,
    paddingVertical: spacing.sm,
    alignItems: 'center',
  },
  // "Destructive" buttons (Delete confirms across the app) used to render
  // in red — that read poorly against the warm terracotta background. The
  // user-facing rule now is gold for every delete action.
  primaryBtnDestructive: {
    borderColor: colors.gold,
  },
  primaryBtnText: {
    fontFamily: fonts.headingSemibold,
    fontSize: 16,
    color: colors.gold,
  },
  primaryBtnTextDestructive: {
    color: colors.gold,
  },
  cancelBtn: {
    alignItems: 'center',
    paddingTop: spacing.md,
    paddingBottom: 4,
  },
  linkBtnText: {
    fontFamily: fonts.bodyRegular,
    fontSize: 14,
    color: '#FFFFFF',
    textDecorationLine: 'underline',
  },
  cancelBtnText: {
    // Cancel link in modal — Inter
    fontFamily: fonts.bodyRegular,
    fontSize: 14,
    color: colors.textMuted,
  },
});
