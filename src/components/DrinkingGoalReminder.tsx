import { useEffect, useRef } from 'react';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { router } from 'expo-router';
import { useAuth } from '../hooks/useAuth';
import { showAlert } from './AppAlert';
import { fetchDiaryEntries, periodRange, alcoholFreeDays, readGoals } from '../api/drinkingDiary';

// Drinking Diary goal reminders (owner, 2026-12-29): when the user has set a
// weekly goal or alcohol-free days AND turned reminders on, a gentle note on
// opening Vinster — at most once a day. Encouraging, never a telling-off.
const SHOWN_KEY = 'drinking-goal-reminder-day';

export function DrinkingGoalReminder() {
  const { session } = useAuth();
  const userId = session?.user.id;
  const goals = readGoals(session?.user.user_metadata);
  const ran = useRef(false);

  useEffect(() => {
    if (ran.current || !userId || !goals.reminders || (goals.weeklyBottles == null && goals.afDays == null)) return;
    ran.current = true;
    let cancelled = false;
    // Let the launch settle (welcome, update prompt) before saying anything.
    const timer = setTimeout(async () => {
      try {
        const today = new Date().toDateString();
        if ((await AsyncStorage.getItem(SHOWN_KEY)) === today || cancelled) return;
        const week = periodRange('week');
        const entries = await fetchDiaryEntries(userId, week.from, week.to);
        if (cancelled) return;
        const bottles = entries.reduce((n, e) => n + e.bottles, 0);
        const lines: string[] = [];
        if (goals.weeklyBottles != null) {
          lines.push(bottles <= goals.weeklyBottles
            ? `${bottles} of your ${goals.weeklyBottles} ${goals.weeklyBottles === 1 ? 'bottle' : 'bottles'} so far this week.`
            : `${bottles} bottles so far this week. Your goal is ${goals.weeklyBottles}.`);
        }
        if (goals.afDays != null) {
          const af = alcoholFreeDays(entries, week.from, week.to);
          lines.push(`${af} alcohol-free ${af === 1 ? 'day' : 'days'} so far this week, of the ${goals.afDays} you'd like.`);
        }
        await AsyncStorage.setItem(SHOWN_KEY, today);
        showAlert({
          title: 'Your Drinking Week',
          body: lines.join('\n\n'),
          buttons: [
            { text: 'Open Your Diary', style: 'gold', onPress: () => router.push('/profile/drinking-diary' as any) },
            { text: 'Close', style: 'cancel' },
          ],
        });
      } catch { /* a reminder is never worth an error */ }
    }, 4000);
    return () => { cancelled = true; clearTimeout(timer); };
  }, [userId, goals.reminders, goals.weeklyBottles, goals.afDays]);

  return null;
}
