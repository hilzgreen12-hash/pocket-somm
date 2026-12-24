import { useEffect, useRef, useState } from 'react';
import { AppState } from 'react-native';
import * as Application from 'expo-application';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { compareVersions } from '../utils/semver';
import { ITUNES_LOOKUP_URL } from '../constants/appStore';

// Remembers the version a user tapped "Later" on, so the soft prompt doesn't
// nag on every launch — it reappears only once a NEWER version ships.
const DISMISS_KEY = 'update-prompt-dismissed-version';

// Phones keep Vinster in memory for days, so a cold-launch-only check almost
// never ran — the prompt seemed to have vanished. Check again whenever the app
// comes back to the front, at most this often.
const RECHECK_MS = 6 * 60 * 60 * 1000;

// Soft update check: on launch and on return to the app, compare the installed
// version to the latest one live on the store. Returns whether to show the prompt. Fails silently on any
// error (offline, lookup unavailable) so it can NEVER block or slow the app.
export function useUpdatePrompt(): { show: boolean; latest: string | null; dismiss: () => void } {
  const [latest, setLatest] = useState<string | null>(null);
  const [show, setShow] = useState(false);

  const lastCheck = useRef(0);

  useEffect(() => {
    let cancelled = false;
    async function check() {
      if (Date.now() - lastCheck.current < RECHECK_MS) return;
      lastCheck.current = Date.now();
      try {
        const installed = Application.nativeApplicationVersion;
        if (!installed) return;
        // Cache-buster: Apple's lookup is CDN-cached and can lag a release.
        const res = await fetch(`${ITUNES_LOOKUP_URL}&t=${Date.now()}`);
        const data = await res.json();
        const latestVer: string | undefined = data?.results?.[0]?.version;
        if (!latestVer || cancelled) return;
        setLatest(latestVer);
        // Only prompt when the store genuinely has a newer version...
        if (compareVersions(installed, latestVer) >= 0) return;
        // ...and the user hasn't already said "Later" to THIS version.
        const dismissed = await AsyncStorage.getItem(DISMISS_KEY);
        if (dismissed === latestVer || cancelled) return;
        setShow(true);
      } catch { /* offline / lookup down — never block the app */ }
    }
    check();
    const sub = AppState.addEventListener('change', (state) => { if (state === 'active') check(); });
    return () => { cancelled = true; sub.remove(); };
  }, []);

  function dismiss() {
    setShow(false);
    if (latest) { AsyncStorage.setItem(DISMISS_KEY, latest).catch(() => {}); }
  }

  return { show, latest, dismiss };
}
