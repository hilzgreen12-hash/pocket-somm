import { Modal, View, Text, TouchableOpacity, ScrollView, StyleSheet } from 'react-native';
import { CELLAR_PASS_MIN_WINES, CELLAR_PASS_WINES_PER_DAY, cellarPassNumbers, type CellarPass } from '../../api/cellarPass';
import { colors, spacing } from '../../constants/theme';
import { fonts } from '../../constants/fonts';

// "X Wines Imported · X Require Intelligence · Update" (owner, 2026-12-07):
// the one place that explains how imported wines get their intel — wine by
// wine as they're opened, or all at once with a Cellar Pass — and holds the
// Cellar Pass actions (request, start, continue). Replaces the separate
// "intel when opened · Why?" and "Cellar Pass · N to go" lines.

// The per-account lookup allowance (wine-intelligence HOURLY_LIMIT / DAILY_LIMIT).
const LOOKUPS_PER_HOUR = 40;
const LOOKUPS_PER_DAY = 150;

const winesWord = (n: number) => (n === 1 ? 'wine' : 'wines');

export type ImportPassAction = 'request' | 'start' | 'continue';

export function ImportIntelModal({ visible, imported, needIntel, pass, canUsePass, onAction, onClose }: {
  visible: boolean;
  imported: number;
  needIntel: number;
  pass: CellarPass | null;
  // The user's own cellar and allowed to edit it — a Cellar Pass is per account.
  canUsePass: boolean;
  onAction: (action: ImportPassAction) => void;
  onClose: () => void;
}) {
  const done = Math.max(0, imported - needIntel);
  const passDays = Math.max(1, Math.ceil(needIntel / CELLAR_PASS_WINES_PER_DAY));
  const passOpen = pass && (pass.status === 'requested' || pass.status === 'approved');
  const bigEnough = imported > CELLAR_PASS_MIN_WINES;
  // An approved Pass shows its numbers: approved, used, to go, and today's share.
  const nums = canUsePass && pass?.status === 'approved' ? cellarPassNumbers(pass) : null;

  // What the Cellar Pass section can offer right now.
  let passStatus: string | null = null;
  let passButton: { label: string; action: ImportPassAction } | null = null;
  if (canUsePass && needIntel > 0) {
    if (pass?.status === 'approved') {
      if (pass.terms_accepted_at) {
        passStatus = 'If your Cellar Pass pauses, tap Continue Cellar Pass and it carries on where it left off.';
        passButton = { label: 'Continue Cellar Pass', action: 'continue' };
      } else {
        passStatus = 'Your Cellar Pass has been approved. Read and accept the terms to start it.';
        passButton = { label: 'Start Cellar Pass', action: 'start' };
      }
    } else if (pass?.status === 'requested') {
      passStatus = "Your Cellar Pass request is being reviewed. We'll let you know here once it's approved.";
    } else if (bigEnough && !passOpen) {
      passButton = { label: 'Request a Cellar Pass', action: 'request' };
    } else if (!bigEnough) {
      passStatus = `A Cellar Pass is for imports of more than ${CELLAR_PASS_MIN_WINES} wines. Yours will fill as you open each wine.`;
    }
  }

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <View style={styles.overlay}>
        <View style={styles.sheet}>
          <ScrollView showsVerticalScrollIndicator={false}>
            <Text style={styles.title}>Your Imported Wines</Text>

            <View style={styles.stats}>
              <Stat value={imported} label="Imported" />
              <Stat value={done} label="With Intelligence" />
              <Stat value={needIntel} label="Require Intelligence" />
            </View>

            <Text style={styles.body}>
              Intelligence is the critic score, market value, drinking window, tasting notes, Inside Line and label image Vinster adds to each wine. Your import brings in the wines; Vinster then looks each one up.
            </Text>

            <Text style={styles.heading}>Wine by Wine</Text>
            <Text style={styles.body}>
              Open any imported wine from Your Full Cellar List and Vinster fills its intelligence there and then. Nothing else to do.
            </Text>

            <Text style={styles.heading}>Why Not All at Once?</Text>
            <Text style={styles.body}>
              Every lookup is a paid search for market prices and scores. To keep Vinster free, each account can make up to {LOOKUPS_PER_HOUR} new lookups an hour and {LOOKUPS_PER_DAY} a day, across scans, searches and wine cards. Wines Vinster has already looked up don't count again.
            </Text>

            {canUsePass ? (
              <>
                <Text style={styles.heading}>Cellar Pass</Text>
                <Text style={styles.body}>
                  For large imports, a Cellar Pass fills every imported wine in one go.
                </Text>
                <Step n={1} text={`Request a Cellar Pass (for imports of more than ${CELLAR_PASS_MIN_WINES} wines) and tell us about your cellar.`} />
                <Step n={2} text="We review your request and let you know here once it's approved." />
                <Step n={3} text="Accept the terms and start it. Keep Vinster open on Your Full Cellar List while it runs." />
                <Step n={4} text={`Each Cellar Pass fills up to ${CELLAR_PASS_WINES_PER_DAY} wines a day${needIntel > 0 ? `, so your ${needIntel} ${winesWord(needIntel)} will take around ${passDays} ${passDays === 1 ? 'day' : 'days'}` : ''}. Come back each day and tap Continue Cellar Pass; it carries on where it left off.`} />
                <Text style={styles.body}>
                  Vinster only fills blanks. It never changes what you or your import supplied, and never invents details for a wine it doesn't recognise. Purchase prices aren't looked up, so please add what you paid.
                </Text>
                {nums ? (
                  <View style={styles.passBox}>
                    <Text style={styles.passBoxTitle}>Your Cellar Pass</Text>
                    <View style={styles.statsInBox}>
                      <Stat value={nums.approved} label="Approved" />
                      <Stat value={nums.used} label="Used" />
                      <Stat value={nums.toGo} label="To Go" />
                    </View>
                    <Text style={styles.passToday}>
                      Today: {nums.usedToday} of {CELLAR_PASS_WINES_PER_DAY} used · {nums.leftToday} left today
                    </Text>
                  </View>
                ) : null}
                {passStatus ? <Text style={styles.status}>{passStatus}</Text> : null}
                {passButton ? (
                  <TouchableOpacity style={styles.btn} onPress={() => onAction(passButton!.action)} activeOpacity={0.85}>
                    <Text style={styles.btnText}>{passButton.label}</Text>
                  </TouchableOpacity>
                ) : null}
              </>
            ) : null}

            <TouchableOpacity style={styles.cancel} onPress={onClose} hitSlop={{ top: 8, bottom: 8, left: 16, right: 16 }}>
              <Text style={styles.cancelText}>Close</Text>
            </TouchableOpacity>
          </ScrollView>
        </View>
      </View>
    </Modal>
  );
}

function Stat({ value, label }: { value: number; label: string }) {
  return (
    <View style={styles.stat}>
      <Text style={styles.statValue}>{value}</Text>
      <Text style={styles.statLabel}>{label}</Text>
    </View>
  );
}

function Step({ n, text }: { n: number; text: string }) {
  return (
    <View style={styles.stepRow}>
      <Text style={styles.stepNum}>{n}.</Text>
      <Text style={styles.stepText}>{text}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.7)', justifyContent: 'center', paddingHorizontal: spacing.lg, paddingTop: 64, paddingBottom: 40 },
  sheet: { maxHeight: '100%', backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.gold, padding: spacing.lg },
  title: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, textAlign: 'center', letterSpacing: 0.5, marginBottom: spacing.md },
  stats: { flexDirection: 'row', borderTopWidth: 1, borderBottomWidth: 1, borderColor: colors.border, paddingVertical: spacing.sm, marginBottom: spacing.md },
  stat: { flex: 1, alignItems: 'center' },
  statValue: { fontFamily: fonts.headingBold, fontSize: 22, color: colors.gold },
  statLabel: { fontFamily: fonts.bodyRegular, fontSize: 12, color: colors.text, textAlign: 'center', marginTop: 2 },
  heading: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold, marginTop: spacing.sm, marginBottom: spacing.xs },
  body: { fontFamily: fonts.bodyRegular, fontSize: 14, lineHeight: 20, color: colors.text, marginBottom: spacing.sm },
  stepRow: { flexDirection: 'row', gap: spacing.sm, marginBottom: spacing.xs },
  stepNum: { fontFamily: fonts.bodySemibold, fontSize: 14, color: colors.gold, width: 18 },
  stepText: { flex: 1, fontFamily: fonts.bodyRegular, fontSize: 14, lineHeight: 20, color: colors.text },
  passBox: { marginTop: spacing.md, borderWidth: 1, borderColor: colors.gold, borderRadius: 12, padding: spacing.md },
  passBoxTitle: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold, textAlign: 'center', marginBottom: spacing.xs },
  statsInBox: { flexDirection: 'row', marginBottom: spacing.xs },
  passToday: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.text, textAlign: 'center' },
  status: { fontFamily: fonts.bodyItalic, fontSize: 14, lineHeight: 20, color: colors.text, textAlign: 'center', marginTop: spacing.sm },
  btn: { marginTop: spacing.md, borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, alignItems: 'center', minHeight: 42, justifyContent: 'center' },
  btnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  cancel: { alignSelf: 'center', marginTop: spacing.md },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 15, color: '#FFFFFF', textDecorationLine: 'underline' },
});
