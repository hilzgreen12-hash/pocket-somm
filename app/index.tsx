import { useEffect, useState } from 'react';
import { Redirect } from 'expo-router';
import { useQuery } from '@tanstack/react-query';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { useAuth } from '../src/hooks/useAuth';
import { supabase } from '../src/api/supabase';
import { LoadingScreen } from '../src/components/LoadingScreen';

// Local key written by /age-gate. We only check for presence here — the
// gate screen validates the date of birth itself and stores the result.
const AGE_GATE_KEY = 'vinster_age_verified_at';

export default function Index() {
  const { session, loading } = useAuth();
  const userId = session?.user.id;

  // null = still checking, true = verified, false = not yet verified.
  // Routing waits for this resolves before deciding where to send the user
  // so an unverified user can't briefly see content before the gate.
  const [ageVerified, setAgeVerified] = useState<boolean | null>(null);
  useEffect(() => {
    AsyncStorage.getItem(AGE_GATE_KEY).then((v) => setAgeVerified(!!v)).catch(() => setAgeVerified(false));
  }, []);

  // Set once the user has reached the setup page — a user who closed the app
  // before finishing goes straight back to setup (with a welcome note), not
  // through the carousel again.
  const [tourSeen, setTourSeen] = useState<boolean | null>(null);
  // Set on this phone once onboarding is known to be done, so a launch whose
  // profile read comes back empty (e.g. before the sign-in is ready) can never
  // send an onboarded user through the carousel and setup again.
  const [onboardedHere, setOnboardedHere] = useState<boolean | null>(null);
  useEffect(() => {
    if (!userId) { setTourSeen(null); setOnboardedHere(null); return; }
    AsyncStorage.multiGet([`vinster_tour_seen_${userId}`, `vinster_onboarded_${userId}`])
      .then(([[, tour], [, done]]) => { setTourSeen(!!tour); setOnboardedHere(!!done); })
      .catch(() => { setTourSeen(false); setOnboardedHere(false); });
  }, [userId]);

  // onboarding_completed lives on the profile (server-side) so it
  // survives a cache clear — a returning user who clears their cache
  // should still go straight to the app, not back through onboarding.
  const { data: onboardingComplete, isLoading: statusLoading, isError: statusError } = useQuery({
    queryKey: ['onboarding-complete', userId],
    enabled: !!userId,
    queryFn: async () => {
      // Make sure the stored sign-in is loaded first, so the read runs as this
      // user (an anonymous read sees no profile and looks like a new user).
      await supabase.auth.getSession();
      const { data, error } = await supabase
        .from('profiles')
        .select('onboarding_completed')
        .eq('user_id', userId!)
        .maybeSingle();
      if (error) throw error;
      if (data) return data.onboarding_completed;
      // No profile visible. A brand-new account may not have one yet, so it
      // still gets onboarding; an established account goes to the app.
      const created = Date.parse(session?.user.created_at ?? '');
      return Number.isFinite(created) && Date.now() - created > 60 * 60 * 1000;
    },
  });

  if (loading || ageVerified === null) return <LoadingScreen />;

  // Age gate runs before anything else — app stores require a neutral
  // age-verification screen for alcohol apps, and we don't want to show
  // any wine content (welcome page included) to an unverified user.
  if (!ageVerified) return <Redirect href="/age-gate" />;

  // Not signed in → public welcome page.
  if (!session) return <Redirect href="/welcome" />;

  // Wait for the onboarding check before routing a signed-in user. With
  // networkMode 'offlineFirst' this resolves/errors even offline (rather than
  // hanging), so it can't strand the app here.
  if (onboardedHere) return <Redirect href="/(tabs)" />;
  if (statusLoading || (session && onboardedHere === null)) return <LoadingScreen />;

  // On a status-check failure, fail open to the Scan landing tab rather than
  // trapping a returning user in onboarding.
  if (statusError) return <Redirect href="/(tabs)" />;

  // New (or not-yet-onboarded) users go through the carousel and then
  // the onboarding setup page. Everyone else lands on the Scan tab.
  if (onboardingComplete && userId) AsyncStorage.setItem(`vinster_onboarded_${userId}`, '1').catch(() => {});
  if (!onboardingComplete) {
    if (tourSeen === null) return <LoadingScreen />;
    return <Redirect href={tourSeen ? '/onboarding?returning=1' : '/onboarding-tour'} />;
  }
  return <Redirect href="/(tabs)" />;
}
