import { supabase } from './supabase';
import { sameWineIdentity } from '../utils/wineMatch';
import { inferWineStyle } from '../utils/wineStyle';
import { baseRegionGroup } from '../utils/wineRegionGroup';

// Your Drinking Diary (owner-approved mock-up, 2026-12-29). Nothing is entered
// here: every bottle comes from where it was already logged in Vinster —
// bottles archived from the user's own cellar, restaurant reviews, and lineups.
// A lineup bottle that's also an archived cellar bottle, or the bottle a
// restaurant review of the same visit already counts, is counted once.

export type DiarySource = 'cellar' | 'restaurant' | 'lineup';

export type DiaryEntry = {
  key: string;
  date: string; // ISO
  place: string; // "From Your Cellar", the restaurant, or "Lineup name, Town"
  source: DiarySource;
  producer: string | null;
  wineName: string | null;
  vintage: string | null;
  bottles: number;
  bottleSizeMl: number | null;
  // What was paid (or the menu price); else Vinster's estimated value.
  cost: number | null;
  costIsEstimate: boolean;
  yourScore: number | null;
  vinsterScore: number | null;
  style: string | null;
  region: string | null;
  grape: string | null;
  labelPath: string | null;
};

type CellarRow = {
  id: string; producer: string | null; wine_name: string | null; vintage: string | null; quantity: number | null;
  bottle_size_ml: number | null; purchase_price: number | string | null; estimated_value: number | string | null;
  critic_score: number | null; review_score: number | null; style: string | null; region: string | null; grape_variety: string | null;
  label_image_path: string | null; archived_at: string;
};
type ChosenRow = {
  id: string; producer: string | null; wine_name: string | null; vintage: string | number | null; chosen_at: string;
  user_score: number | null; critic_score: number | null; menu_price: number | string | null; purchase_price: number | string | null;
  style: string | null; region: string | null; label_image_path: string | null; restaurant_name: string | null;
  city: string | null; scan_session_id: string | null;
};
type LineupWine = { grape?: string | null; count?: number; producer?: string | null; wine_name?: string | null; vintage?: string | number | null; style?: string | null; region?: string | null; archived?: boolean; cellar_wine_id?: string | null };
type LineupRow = { id: string; name: string | null; venue: string | null; city: string | null; created_at: string; archived_at: string | null; restaurant_session_id: string | null; wines: LineupWine[] | null };

const num = (v: number | string | null | undefined): number | null => {
  if (v == null || v === '') return null;
  const n = Number(v);
  return Number.isFinite(n) && n > 0 ? n : null;
};
const str = (v: string | number | null | undefined): string | null => (v == null || String(v).trim() === '' ? null : String(v).trim());

// Every logged bottle between `from` (inclusive) and `to` (exclusive), newest
// first. Always the user's OWN records — a shared cellar's owner's archive is
// their drinking, not this user's.
export async function fetchDiaryEntries(userId: string, from: Date, to: Date): Promise<DiaryEntry[]> {
  const fromIso = from.toISOString();
  const toIso = to.toISOString();
  const [cellarRes, chosenRes, lineupRes] = await Promise.all([
    supabase.from('cellar_wines')
      .select('id, producer, wine_name, vintage, quantity, bottle_size_ml, purchase_price, estimated_value, critic_score, review_score, style, region, grape_variety, label_image_path, archived_at')
      .eq('user_id', userId).not('archived_at', 'is', null)
      .gte('archived_at', fromIso).lt('archived_at', toIso)
      .order('archived_at', { ascending: false }).limit(2000),
    supabase.from('chosen_wines')
      .select('id, producer, wine_name, vintage, chosen_at, user_score, critic_score, menu_price, purchase_price, style, region, label_image_path, restaurant_name, city, scan_session_id')
      .eq('user_id', userId).not('restaurant_name', 'is', null)
      .gte('chosen_at', fromIso).lt('chosen_at', toIso)
      .order('chosen_at', { ascending: false }).limit(2000),
    supabase.from('lineup_archives')
      .select('id, name, venue, city, created_at, archived_at, restaurant_session_id, wines')
      .eq('user_id', userId)
      .gte('created_at', new Date(from.getTime() - 366 * 86400000).toISOString())
      .order('created_at', { ascending: false }).limit(500),
  ]);
  if (cellarRes.error) throw cellarRes.error;
  if (chosenRes.error) throw chosenRes.error;
  if (lineupRes.error) throw lineupRes.error;

  const cellar = (cellarRes.data ?? []) as CellarRow[];
  const chosen = (chosenRes.data ?? []) as ChosenRow[];
  const lineups = (lineupRes.data ?? []) as LineupRow[];
  const entries: DiaryEntry[] = [];

  for (const w of cellar) {
    const paid = num(w.purchase_price);
    const est = num(w.estimated_value);
    entries.push({
      key: `c-${w.id}`, date: w.archived_at, place: 'From Your Cellar', source: 'cellar',
      producer: w.producer, wineName: w.wine_name, vintage: str(w.vintage),
      bottles: Math.max(1, w.quantity ?? 1), bottleSizeMl: w.bottle_size_ml,
      cost: paid ?? est, costIsEstimate: paid == null && est != null,
      yourScore: w.review_score, vinsterScore: w.critic_score,
      style: w.style, region: w.region, grape: w.grape_variety, labelPath: w.label_image_path,
    });
  }

  // Grape/score lookups for lineup bottles that point at a cellar line.
  const cellarById = new Map(cellar.map((w) => [w.id, w]));

  for (const c of chosen) {
    const paid = num(c.menu_price) ?? num(c.purchase_price);
    const where = [c.restaurant_name?.trim(), c.city?.trim()].filter(Boolean);
    entries.push({
      key: `r-${c.id}`, date: c.chosen_at, place: where[0] ?? 'Restaurant', source: 'restaurant',
      producer: c.producer, wineName: c.wine_name, vintage: str(c.vintage),
      bottles: 1, bottleSizeMl: null,
      cost: paid, costIsEstimate: false,
      yourScore: c.user_score, vinsterScore: c.critic_score,
      style: c.style, region: c.region, grape: null, labelPath: c.label_image_path,
    });
  }

  for (const l of lineups) {
    const date = l.archived_at ?? l.created_at;
    const t = new Date(date).getTime();
    if (t < from.getTime() || t >= to.getTime()) continue;
    const place = [l.name?.trim() || l.venue?.trim(), l.city?.trim()].filter(Boolean).join(', ') || 'Lineup';
    const sameVisit = l.restaurant_session_id ? chosen.filter((c) => c.scan_session_id === l.restaurant_session_id) : [];
    (l.wines ?? []).forEach((w, i) => {
      // Already counted as an archived cellar bottle.
      if (w.archived && w.cellar_wine_id) return;
      const ident = { producer: w.producer ?? null, wine_name: w.wine_name ?? null, vintage: str(w.vintage) };
      // Already counted by the restaurant review of the same visit.
      if (sameVisit.some((c) => sameWineIdentity(ident as any, { producer: c.producer, wine_name: c.wine_name, vintage: str(c.vintage) } as any))) return;
      const cw = w.cellar_wine_id ? cellarById.get(w.cellar_wine_id) : undefined;
      entries.push({
        key: `l-${l.id}-${i}`, date, place, source: 'lineup',
        producer: ident.producer, wineName: ident.wine_name, vintage: ident.vintage,
        bottles: Math.max(1, w.count ?? 1), bottleSizeMl: cw?.bottle_size_ml ?? null,
        cost: cw ? num(cw.purchase_price) ?? num(cw.estimated_value) : null,
        costIsEstimate: !!cw && num(cw.purchase_price) == null && num(cw.estimated_value) != null,
        yourScore: cw?.review_score ?? null, vinsterScore: cw?.critic_score ?? null,
        style: w.style ?? cw?.style ?? null, region: w.region ?? cw?.region ?? null, grape: w.grape ?? cw?.grape_variety ?? null, labelPath: cw?.label_image_path ?? null,
      });
    });
  }

  // Fill what a restaurant review or lineup didn't record (style, grape, label
  // photo, Vinster's score and value) from the user's own cellar record of the
  // same wine, when they have one.
  const gaps = entries.filter((e) => e.source !== 'cellar' && (!e.style || e.vinsterScore == null || e.cost == null || !e.labelPath));
  if (gaps.length) {
    const { data: own } = await supabase.from('cellar_wines')
      .select('producer, wine_name, vintage, style, grape_variety, critic_score, estimated_value, purchase_price, label_image_path')
      .eq('user_id', userId).limit(5000);
    const rows = (own ?? []) as { producer: string | null; wine_name: string | null; vintage: string | null; style: string | null; grape_variety: string | null; critic_score: number | null; estimated_value: number | string | null; purchase_price: number | string | null; label_image_path: string | null }[];
    for (const e of gaps) {
      const ident = { producer: e.producer, wine_name: e.wineName, vintage: e.vintage };
      const exact = rows.find((r) => sameWineIdentity(ident as any, { producer: r.producer, wine_name: r.wine_name, vintage: str(r.vintage) } as any));
      // Any vintage of the wine still tells its style, grape and label.
      const anyVintage = exact ?? rows.find((r) => sameWineIdentity({ ...ident, vintage: null } as any, { producer: r.producer, wine_name: r.wine_name, vintage: null } as any));
      if (anyVintage) {
        e.style = e.style ?? anyVintage.style;
        e.grape = e.grape ?? anyVintage.grape_variety;
        e.labelPath = e.labelPath ?? anyVintage.label_image_path;
      }
      if (exact) {
        if (e.vinsterScore == null) e.vinsterScore = exact.critic_score;
        if (e.cost == null) {
          const paid = num(exact.purchase_price);
          const est = num(exact.estimated_value);
          e.cost = paid ?? est;
          e.costIsEstimate = paid == null && est != null;
        }
      }
    }
  }

  return entries.sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime());
}

export type DiaryPeriod = 'week' | 'month' | 'year';

// The current week (Monday to Sunday), month or year, in the phone's time zone.
export function periodRange(p: DiaryPeriod, now = new Date()): { from: Date; to: Date; label: string } {
  if (p === 'week') {
    const from = new Date(now.getFullYear(), now.getMonth(), now.getDate() - ((now.getDay() + 6) % 7));
    const to = new Date(from.getFullYear(), from.getMonth(), from.getDate() + 7);
    return { from, to, label: `Week of ${from.toLocaleDateString('en-GB', { day: 'numeric', month: 'long' })}` };
  }
  if (p === 'month') {
    const from = new Date(now.getFullYear(), now.getMonth(), 1);
    return { from, to: new Date(now.getFullYear(), now.getMonth() + 1, 1), label: from.toLocaleDateString('en-GB', { month: 'long', year: 'numeric' }) };
  }
  const from = new Date(now.getFullYear(), 0, 1);
  return { from, to: new Date(now.getFullYear() + 1, 0, 1), label: String(now.getFullYear()) };
}

export type DiaryStats = {
  bottles: number;
  avgCritic: number | null;
  avgCost: number | null;
  best: DiaryEntry | null;
  styles: { label: string; bottles: number }[];
  regions: { label: string; bottles: number }[];
  drinkingDays: number;
};

const STYLE_ORDER = ['Red', 'White', 'Rosé', 'Sparkling', 'Dessert', 'Fortified'];
// The same style and region rules Cellar Statistics uses, so the two agree.
function styleOf(e: DiaryEntry): string {
  return inferWineStyle({ style: e.style, region: e.region, grape_variety: e.grape }) ?? 'Other';
}
function regionOf(e: DiaryEntry): string | null {
  return baseRegionGroup(e.region);
}

export function diaryStats(entries: DiaryEntry[]): DiaryStats {
  const bottles = entries.reduce((n, e) => n + e.bottles, 0);
  const critic = entries.filter((e) => e.vinsterScore != null);
  const costed = entries.filter((e) => e.cost != null);
  const scored = entries.filter((e) => e.yourScore != null);
  const best = scored.length ? scored.reduce((a, b) => ((b.yourScore ?? 0) > (a.yourScore ?? 0) ? b : a)) : null;
  const styleMap = new Map<string, number>();
  const regionMap = new Map<string, number>();
  for (const e of entries) {
    const st = styleOf(e);
    styleMap.set(st, (styleMap.get(st) ?? 0) + e.bottles);
    const rg = regionOf(e);
    if (rg) regionMap.set(rg, (regionMap.get(rg) ?? 0) + e.bottles);
  }
  const styles = [...styleMap.entries()].map(([label, n]) => ({ label, bottles: n }))
    .sort((a, b) => b.bottles - a.bottles || STYLE_ORDER.indexOf(a.label) - STYLE_ORDER.indexOf(b.label));
  const regions = [...regionMap.entries()].map(([label, n]) => ({ label, bottles: n })).sort((a, b) => b.bottles - a.bottles);
  const days = new Set(entries.map((e) => new Date(e.date).toDateString()));
  return {
    bottles,
    avgCritic: critic.length ? Math.round(critic.reduce((n, e) => n + e.vinsterScore! * e.bottles, 0) / critic.reduce((n, e) => n + e.bottles, 0)) : null,
    avgCost: costed.length ? costed.reduce((n, e) => n + e.cost! * e.bottles, 0) / costed.reduce((n, e) => n + e.bottles, 0) : null,
    best,
    styles,
    regions,
    drinkingDays: days.size,
  };
}

// Days so far in [from, to) with no bottle logged.
export function alcoholFreeDays(entries: DiaryEntry[], from: Date, to: Date, now = new Date()): number {
  const end = new Date(Math.min(to.getTime(), new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1).getTime()));
  const totalDays = Math.max(0, Math.round((end.getTime() - from.getTime()) / 86400000));
  const drinking = new Set(entries.filter((e) => { const t = new Date(e.date).getTime(); return t >= from.getTime() && t < end.getTime(); }).map((e) => new Date(e.date).toDateString()));
  return Math.max(0, totalDays - drinking.size);
}

// Goals live on the user's account (auth metadata), so they follow them to
// every device with no extra table. Off by default.
export type DrinkingGoals = { weeklyBottles: number | null; afDays: number | null; reminders: boolean };
export const NO_GOALS: DrinkingGoals = { weeklyBottles: null, afDays: null, reminders: false };

export function readGoals(meta: Record<string, unknown> | undefined | null): DrinkingGoals {
  const g = (meta?.drinking_goals ?? null) as Partial<DrinkingGoals> | null;
  if (!g) return NO_GOALS;
  return {
    weeklyBottles: typeof g.weeklyBottles === 'number' && g.weeklyBottles > 0 ? g.weeklyBottles : null,
    afDays: typeof g.afDays === 'number' && g.afDays > 0 ? g.afDays : null,
    reminders: !!g.reminders,
  };
}

export async function saveGoals(goals: DrinkingGoals): Promise<void> {
  const { error } = await supabase.auth.updateUser({ data: { drinking_goals: goals } });
  if (error) throw error;
}
