import { useEffect, useState } from 'react';
import { View, Text, StyleSheet, ActivityIndicator, TouchableOpacity } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { supabase } from '../../src/api/supabase';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';

// Lands here after a Supabase magic-link / verification deep link is opened.
// _layout.tsx owns ALL token redemption via its global Linking handler — this
// screen used to ALSO call verifyOtp, which raced the global handler: a token
// can only be redeemed once, so the loser saw "Token has expired or is
// invalid" for a fraction of a second before the session-check fallback
// rescued it. The screen is now passive: poll for a session and route home,
// otherwise show the error state.
export default function AuthCallbackScreen() {
  const params = useLocalSearchParams<{ error?: string; error_description?: string }>();
  const [status, setStatus] = useState<'verifying' | 'ok' | 'error'>('verifying');
  const [errorMessage, setErrorMessage] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    let cleanup: (() => void) | null = null;
    (async () => {
      if (params.error_description) {
        if (!cancelled) {
          setErrorMessage(String(params.error_description));
          setStatus('error');
        }
        return;
      }
      // _layout's handler may still be verifying the token (a slow network can
      // take seconds), so check once, then wait up to 10s for SIGNED_IN before
      // calling the link dead — 3×200ms showed the error while the real
      // redemption was still in flight (owner bug sweep 2026-12-11).
      const hasSession = async () => {
        // A throw would leave status stuck on 'verifying' (a permanent
        // spinner) — treat a failed read as "no session yet".
        try { return !!(await supabase.auth.getSession()).data.session; } catch { return false; }
      };
      let signedIn = await hasSession();
      if (!signedIn && !cancelled) {
        signedIn = await new Promise<boolean>((resolve) => {
          let done = false;
          let timer: ReturnType<typeof setTimeout> | undefined;
          let poll: ReturnType<typeof setInterval> | undefined;
          let unsubscribe: (() => void) | undefined;
          const finish = (ok: boolean) => {
            if (done) return;
            done = true;
            clearTimeout(timer);
            clearInterval(poll);
            unsubscribe?.();
            resolve(ok);
          };
          const { data } = supabase.auth.onAuthStateChange((event, session) => {
            if (session && (event === 'SIGNED_IN' || event === 'TOKEN_REFRESHED' || event === 'INITIAL_SESSION')) finish(true);
          });
          unsubscribe = () => data.subscription.unsubscribe();
          if (done) unsubscribe();
          // Belt and braces: a session set before we subscribed.
          poll = setInterval(() => { void hasSession().then((ok) => { if (ok) finish(true); }); }, 1000);
          timer = setTimeout(() => { void hasSession().then(finish); }, 10_000);
          if (done) { clearInterval(poll); clearTimeout(timer); }
          cleanup = () => finish(false);
        });
      }
      if (cancelled) return;
      if (signedIn) {
        setStatus('ok');
        setTimeout(() => router.replace('/'), 600);
        return;
      }
      setErrorMessage('Verification link could not be redeemed. Please request a fresh one.');
      setStatus('error');
    })();
    return () => { cancelled = true; cleanup?.(); };
  }, []);

  return (
    <View style={styles.container}>
      {status === 'verifying' && (
        <>
          <ActivityIndicator color={colors.gold} size="large" />
          <Text style={styles.body}>Verifying…</Text>
        </>
      )}
      {status === 'ok' && (
        <>
          <Text style={styles.heading}>You're all set</Text>
          <Text style={styles.body}>Taking you to Vinster…</Text>
        </>
      )}
      {status === 'error' && (
        <>
          <Text style={styles.heading}>Couldn't verify</Text>
          <Text style={styles.body}>{errorMessage ?? 'Please request a fresh link from the sign-in screen.'}</Text>
          <TouchableOpacity style={styles.button} onPress={() => router.replace('/(auth)/sign-in')}>
            <Text style={styles.buttonText}>Back to sign in</Text>
          </TouchableOpacity>
        </>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background, justifyContent: 'center', alignItems: 'center', padding: spacing.xl, gap: spacing.md },
  heading: { fontFamily: fonts.headingBold, fontSize: 26, color: colors.text, textAlign: 'center' },
  body: { fontFamily: fonts.bodyItalic, fontSize: 16, color: colors.textMuted, textAlign: 'center', lineHeight: 22 },
  button: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, paddingHorizontal: spacing.xl, marginTop: spacing.lg },
  buttonText: { fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.gold },
});
