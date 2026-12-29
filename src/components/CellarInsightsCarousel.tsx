import { View, Text, TouchableOpacity, StyleSheet, ScrollView, Image, type ImageSourcePropType } from 'react-native';
import { router } from 'expo-router';
import { useQuery } from '@tanstack/react-query';
import { useAuth } from '../hooks/useAuth';
import { supabase } from '../api/supabase';
import { cellarOwner } from '../api/cellarContext';
import { useChefLabelHistory } from '../hooks/useChefHistory';
import { useScanHistory } from '../hooks/useScanHistory';
import { useCellar } from '../hooks/useCellar';
import { useChosenWines } from '../hooks/useChosenWines';
import { useLabels } from '../hooks/useLabels';
import { useChefArchiveCollections } from '../hooks/useChefArchiveCollections';
import { wineNameKey } from '../utils/wineIdentity';
import { isSomeoneElsesBottle } from '../utils/cellarReview';
import { LabelThumb } from './LabelThumb';
import { WineCardThumb } from './WineCardThumb';
import { FadedTile } from './FadedTile';
import { PlaceholderCardView, type PlaceholderCard, RESTAURANT_IMG, RESTAURANT_WARM_IMG, KITCHEN_IMG, placeholderLabelImages, NAMED_LABELS } from './ExamplePlaceholder';
import { splitPersonality } from '../utils/personalityText';
import { fetchRecentWhereToBuy, WHERE_TO_BUY_RECENT_KEY } from '../api/merchantLinks';
import { fetchDiaryEntries, diaryStats, alcoholFreeDays, readGoals } from '../api/drinkingDiary';
import { HOME_TILE, colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';
import type { CellarWine } from '../types/wine';

// Vinster's Insights is NON-cellar: a data-driven, per-user strip of what the
// user has been DOING in the app — kept tight at six tiles. Only tiles with real
// data for this user appear; the rest are skipped.
const MAX_TILES = 6;
const MIN_TILES = 3;
// "Last month" = the previous calendar month in the phone's time zone (owner,
// 2026-12-08: "21 Bottles in November"), so the counts match the month named.
function lastMonth() {
  const now = new Date();
  const start = new Date(now.getFullYear(), now.getMonth() - 1, 1);
  const end = new Date(now.getFullYear(), now.getMonth(), 1);
  return { start, end, name: start.toLocaleString('en-GB', { month: 'long' }), key: `${start.getFullYear()}-${start.getMonth()}` };
}

const INSIGHT_OVERLAY = "Vinster's Insights appear here as you use Vinster";
// Example tiles (one per kind of picture — label collage, restaurant,
// cookbook) that top the strip up to three.
const INSIGHT_EXAMPLES: PlaceholderCard[] = [
  { kind: 'labelCollage', images: placeholderLabelImages(0, 4), title: 'Your Personality Sketch', stamp: 'The Quiet Collector', overlay: INSIGHT_OVERLAY },
  { kind: 'image', image: RESTAURANT_WARM_IMG, title: 'Dined Out Last Month', stamp: '3 restaurants', overlay: INSIGHT_OVERLAY },
  { kind: 'image', image: KITCHEN_IMG, title: 'Recipes In Your Cookbook', stamp: '12 Recipes', overlay: INSIGHT_OVERLAY },
];

// Every insight tile shows a real IMAGE — a label collage or a photo. Tiles with
// no image to show are omitted (we never render a plain brown/icon tile).
export type CollageItem = string | { producer: string | null; wineName: string | null };
type Tile = {
  key: string;
  title: string;
  meta: string;
  // Up to four thumbnails: a stored photo path, or a wine identity whose label
  // is looked up (used when the user has no photo of that wine).
  collage: CollageItem[];
  // A bundled picture instead of a collage (the cookbook spines).
  image?: ImageSourcePropType;
  onTap?: () => void;
};

export function CellarInsightsCarousel() {
  const { session } = useAuth();
  const userId = session?.user.id;
  const { sessions: recipeSessions } = useChefLabelHistory();
  const { archive } = useScanHistory();
  const { wines } = useCellar();
  const { chosenWines } = useChosenWines();
  const { labels } = useLabels();
  const { collections: recipeFolders } = useChefArchiveCollections();
  const month = lastMonth();
  const inMonth = (iso: string | null | undefined) => {
    if (!iso) return false;
    const t = new Date(iso).getTime();
    return t >= month.start.getTime() && t < month.end.getTime();
  };
  // Thumbnail by wine IDENTITY (producer + name) — so a recipe's wine (stored as
  // details, not an id) can find its label image from the cellar or a label scan.
  const thumbByKey = new Map<string, string>();
  for (const w of wines) if (w.label_image_path) thumbByKey.set(wineNameKey(w.producer, w.wine_name), w.label_image_path);
  for (const l of labels as any[]) if (l.label_image_path && !thumbByKey.has(wineNameKey(l.producer, l.wine_name))) thumbByKey.set(wineNameKey(l.producer, l.wine_name), l.label_image_path);

  // Personality sketch — the LATEST ALTER-EGO sketch, the exact same source +
  // category the You-page "About You" carousel (AlterEgoCarousel) shows, so the
  // two always match. (Earlier this read profiles.last_* / the wine+recipe
  // categories, which are a different sketch type and drifted out of sync.)
  const { data: latestSketch } = useQuery({
    queryKey: ['latest-alter-ego-sketch', userId],
    enabled: !!userId,
    queryFn: async () => {
      const { data } = await supabase.from('personality_sketches')
        .select('text, category, created_at')
        .eq('user_id', userId!)
        .eq('category', 'alter-ego')
        .order('created_at', { ascending: false })
        .limit(1)
        .maybeSingle();
      return data as { text: string | null; category: string | null } | null;
    },
  });

  // Last month's logged bottles, for the Drinking Diary tiles.
  const { data: diaryLM = [] } = useQuery({
    queryKey: ['insights-diary-month-v2', userId, month.key],
    enabled: !!userId,
    queryFn: () => fetchDiaryEntries(userId!, month.start, month.end),
  });
  const drinkingGoals = readGoals(session?.user.user_metadata);

  // Where to Buy Search List — the last wines the user tapped through to
  // Wine-Searcher's merchants.
  const { data: whereToBuy = [] } = useQuery({
    queryKey: [WHERE_TO_BUY_RECENT_KEY, userId],
    enabled: !!userId,
    queryFn: () => fetchRecentWhereToBuy(userId!),
  });

  // Wines looked up in Where to Buy last month (one per wine and vintage).
  const { data: whereToBuyMonth = 0 } = useQuery({
    queryKey: ['insights-where-to-buy-month', userId, month.key],
    enabled: !!userId,
    queryFn: async () => {
      const { data } = await supabase.from('merchant_link_taps')
        .select('producer, wine_name, vintage')
        .eq('user_id', userId!)
        .gte('created_at', month.start.toISOString()).lt('created_at', month.end.toISOString())
        .limit(1000);
      return new Set((data ?? []).map((r: any) => `${(r.producer ?? '').toLowerCase()}|${(r.wine_name ?? '').toLowerCase()}|${r.vintage ?? ''}`)).size;
    },
  });

  // Restaurants dined at in the last month — distinct venues + their photos.
  const { data: restosLM = [] } = useQuery({
    queryKey: ['insights-restos-month', userId, month.key],
    enabled: !!userId,
    queryFn: async () => {
      const { data } = await supabase.from('scan_sessions')
        .select('id, restaurant_name, restaurant_photo_path, captured_at')
        .eq('user_id', userId!).not('restaurant_name', 'is', null)
        .gte('captured_at', month.start.toISOString()).lt('captured_at', month.end.toISOString())
        .order('captured_at', { ascending: false }).limit(20);
      return data ?? [];
    },
  });

  const tiles: Tile[] = [];

  // 1) Personality Sketch.
  const sketchText = latestSketch?.text ?? null;
  // Collage for the Personality tile — label scans + restaurant thumbnails whose
  // name actually appears in the sketch (so the pictures relate to the words).
  // Falls back to the user's recent label scans + a restaurant photo when nothing
  // matches, rather than unrelated cellar bottles.
  const sketchLower = (sketchText ?? '').toLowerCase();
  const nameMentioned = (name: string) =>
    name.toLowerCase().split(/[^a-zà-ÿ0-9]+/).filter((w) => w.length >= 4).some((w) => sketchLower.includes(w));
  const matchedThumbs: string[] = [];
  if (sketchLower) {
    for (const l of labels as any[]) {
      if (l.label_image_path && nameMentioned(`${l.producer ?? ''} ${l.wine_name ?? ''} ${l.region ?? ''}`)) matchedThumbs.push(l.label_image_path);
    }
    for (const a of archive as any[]) {
      if (a.restaurantPhotoPath && a.restaurantName && nameMentioned(a.restaurantName)) matchedThumbs.push(a.restaurantPhotoPath);
    }
  }
  const fallbackThumbs = [
    ...(labels as any[]).filter((l) => l.label_image_path).slice(0, 3).map((l) => l.label_image_path as string),
    ...(archive as any[]).filter((a) => a.restaurantPhotoPath).slice(0, 1).map((a) => a.restaurantPhotoPath as string),
  ];
  const personalityCollage = (matchedThumbs.length > 0 ? matchedThumbs : fallbackThumbs).filter(Boolean).slice(0, 4);
  // Only show the sketch tile once we have labels to build its collage from —
  // never a bare brown tile.
  if (sketchText && personalityCollage.length > 0) {
    tiles.push({
      key: 'personality',
      title: 'Your Personality Sketch', meta: splitPersonality(sketchText).title ?? 'Tap to read',
      // A collage of bottles from the collection the sketch is drawn from.
      collage: personalityCollage,
      onTap: () => router.push('/profile/personality?category=alter-ego' as any),
    });
  }

  // 2) Your Drinking Diary (owner, 2026-12-29) — replaces "Archived Last
  // Month": every bottle logged last month (cellar archive, restaurant reviews,
  // lineups), its average critic score, the best bottle by the user's own
  // score, and alcohol-free days when that goal is on. Each opens the diary.
  const diaryStatsLM = diaryLM.length ? diaryStats(diaryLM) : null;
  const diaryThumbs: CollageItem[] = diaryLM
    .map((e) => (e.labelPath ? e.labelPath : { producer: e.producer, wineName: e.wineName }))
    .slice(0, 12);
  const openDiary = () => router.push('/profile/drinking-diary' as any);
  if (diaryStatsLM && diaryStatsLM.bottles > 0) {
    tiles.push({
      key: 'drunk',
      title: 'Drunk Last Month',
      meta: `${diaryStatsLM.bottles} Bottle${diaryStatsLM.bottles === 1 ? '' : 's'}${diaryStatsLM.avgCritic != null ? ` · avg ${diaryStatsLM.avgCritic} pts` : ` in ${month.name}`}`,
      collage: diaryThumbs,
      onTap: openDiary,
    });
    const best = diaryStatsLM.best;
    if (best) {
      const short = best.wineName?.trim() || best.producer?.trim() || 'Your best';
      tiles.push({
        key: 'best-bottle',
        title: 'Best Bottle Last Month',
        meta: `${short}${best.vintage ? ` ${best.vintage}` : ''} · ${best.yourScore}`,
        collage: [best.labelPath ? best.labelPath : { producer: best.producer, wineName: best.wineName }],
        onTap: openDiary,
      });
    }
  }
  if (drinkingGoals.afDays != null && userId) {
    tiles.push({
      key: 'af-days',
      title: 'Alcohol-Free Days',
      meta: `${alcoholFreeDays(diaryLM, month.start, month.end)} in ${month.name}`,
      collage: diaryThumbs.length ? diaryThumbs.slice(0, 4) : [],
      image: diaryThumbs.length ? undefined : KITCHEN_IMG,
      onTap: openDiary,
    });
  }

  // 3) Dined Out Last Month — restaurants visited in the last month: the venue photos the user saved (newest
  // first), or the bundled restaurant photo when none of them has one. Opens
  // Your Restaurant Reviews.
  const distinctRestos = new Map<string, string | null>();
  for (const r of restosLM as any[]) {
    const k = (r.restaurant_name ?? '').trim().toLowerCase();
    if (k && !distinctRestos.has(k)) distinctRestos.set(k, r.restaurant_photo_path ?? null);
  }
  const restoPhotos = [...distinctRestos.values()].filter(Boolean) as string[];
  // Shown once there's a visit to count. At zero the carousel's example tiles
  // (with their "appear here as you use Vinster" note) stand in instead, as
  // on every other Home carousel, rather than a real-looking "0 restaurants".
  if (userId && distinctRestos.size > 0) {
    tiles.push({
      key: 'restaurants',
      title: 'Dined Out Last Month', meta: `${distinctRestos.size} Restaurant${distinctRestos.size === 1 ? '' : 's'} in ${month.name}`,
      collage: restoPhotos,
      image: restoPhotos.length ? undefined : RESTAURANT_IMG, // bundled restaurant photo when no visit has one
      onTap: () => router.push('/restaurants/reviews' as any),
    });
  }

  // 3b) Wines Reviewed Last Month — wine reviews written in the last 30 days
  // (bottle picks and cellar reviews), pictured with those wines' labels.
  // Always shown for a signed-in user, "0 reviews" included. Opens Your Wine
  // Reviews.
  if (userId) {
    const recent = inMonth;
    const pics: CollageItem[] = [];
    const addPic = (path: string | null | undefined, producer: string | null, wineName: string | null) => {
      if (pics.length >= 4) return;
      pics.push(path ? path : { producer, wineName });
    };
    let reviewCount = 0;
    for (const c of chosenWines) {
      const hasReview = !!((c.tasting_note && c.tasting_note.trim()) || (c.other_observations && c.other_observations.trim()) || c.user_score != null);
      if (hasReview && recent(c.reviewed_at ?? c.chosen_at)) { reviewCount++; addPic(c.label_image_path, c.producer, c.wine_name); }
    }
    for (const w of wines as any[]) {
      if (isSomeoneElsesBottle(w)) continue; // a shared cellar owner's reviews aren't this user's
      const entries: { date?: string | null; savedAt?: string | null }[] = Array.isArray(w.review_entries) ? w.review_entries : [];
      const n = entries.length
        ? entries.filter((e) => recent(e.date ?? e.savedAt)).length
        : (recent(w.review_date) && (w.review_score != null || (w.review_note ?? '').trim()) ? 1 : 0);
      if (n > 0) { reviewCount += n; addPic(w.label_image_path, w.producer, w.wine_name); }
    }
    if (reviewCount > 0) tiles.push({
      key: 'wine-reviews',
      title: 'Wines Reviewed Last Month', meta: `${reviewCount} Review${reviewCount === 1 ? '' : 's'} in ${month.name}`,
      collage: pics,
      image: pics.length ? undefined : NAMED_LABELS.tollotBeaut,
      onTap: () => router.push('/wines/chosen' as any),
    });
  }

  // 4) Recipes in Your Cookbook — how many recipes are saved, pictured with the
  // cookbook-spines photo (the same artwork as Your Cookbook on the Pair tab).
  if (recipeSessions.length > 0) {
    tiles.push({
      key: 'cookbook',
      title: 'Recipes In Your Cookbook',
      meta: `${recipeSessions.length} ${recipeSessions.length === 1 ? 'Recipe' : 'Recipes'} · ${recipeFolders.length} ${recipeFolders.length === 1 ? 'Folder' : 'Folders'}`,
      collage: [],
      image: KITCHEN_IMG,
      onTap: () => router.push('/chef/archive' as any),
    });
  }

  // 4b) Where to Buy Search List — pictured with those wines' labels. Only
  // shown once the user has looked for merchants for a wine.
  if (whereToBuy.length > 0) {
    tiles.push({
      key: 'where-to-buy',
      title: 'Where to Buy Searches',
      // Wines looked up last month; with none that month, the recent list's count.
      meta: whereToBuyMonth > 0
        ? `${whereToBuyMonth} Wine${whereToBuyMonth === 1 ? '' : 's'} in ${month.name}`
        : `${whereToBuy.length} Wine${whereToBuy.length === 1 ? '' : 's'}`,
      collage: whereToBuy.slice(0, 4).map((w) => ({ producer: w.producer, wineName: w.wine_name })),
      onTap: () => router.push('/wines/where-to-buy' as any),
    });
  }

  // (Labels Scanned Last Month dropped — owner's six tiles, 2026-12-07.)

  // Only tiles with a real image (collage) ever render — no brown/icon tiles.
  const shown = tiles.filter((t) => t.collage.length > 0 || t.image != null).slice(0, MAX_TILES);
  // The strip always shows at least three tiles, so a new user sees what's
  // coming: examples top it up, skipping any the user already has for real.
  const fill = INSIGHT_EXAMPLES
    .filter((c) => !shown.some((t) => t.title === c.title))
    .slice(0, Math.max(0, MIN_TILES - shown.length));

  return (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.carousel}>
      {shown.map((t) => (
        <TouchableOpacity key={t.key} style={styles.card} onPress={t.onTap} activeOpacity={t.onTap ? 0.85 : 1}>
          {/* Faded picture, the insight over it in gold, the detail beneath in
              white (owner, 2026-12-07). */}
          <FadedTile lines={[t.title]}>
            {t.image != null ? (
              <View style={styles.collageBox}><Image source={t.image} style={styles.collageFull} resizeMode="cover" /></View>
            ) : <Collage paths={t.collage} />}
          </FadedTile>
          <Text style={styles.cardName} numberOfLines={2} allowFontScaling={false}>{t.meta}</Text>
        </TouchableOpacity>
      ))}
      {fill.map((c, i) => <PlaceholderCardView key={`ph-${i}`} card={c} compact />)}
    </ScrollView>
  );
}

// 2×2 thumbnail collage (up to 4) filling the 220×165 tile footprint.
function CollageCell({ item, full }: { item: CollageItem; full?: boolean }) {
  const st = full ? styles.collageFull : styles.collageCell;
  if (typeof item === 'string') return <LabelThumb path={item} size="thumb" style={st} radius={full ? 12 : 0} frame={0} />;
  return <View style={[st, { overflow: 'hidden' }]}><WineCardThumb producer={item.producer} wineName={item.wineName} fallbackText={item.wineName ?? item.producer ?? ''} style={st} /></View>;
}
function CollageSlot({ item, w, h }: { item: CollageItem; w: number; h: number }) {
  const st = { width: w, height: h };
  if (typeof item === 'string') return <LabelThumb path={item} size="thumb" style={st} radius={0} frame={0} />;
  return <View style={[st, { overflow: 'hidden' }]}><WineCardThumb producer={item.producer} wineName={item.wineName} fallbackText={item.wineName ?? item.producer ?? ''} style={st} /></View>;
}
export function Collage({ paths }: { paths: CollageItem[] }) {
  const p = paths.slice(0, 4);
  if (p.length === 1) {
    return <View style={styles.collageBox}><View style={styles.collageInner}><CollageCell item={p[0]} full /></View></View>;
  }
  // Two → side by side; three → one tall on the left, two stacked on the right.
  // (A 2×2 grid left blank squares.)
  if (p.length === 2 || p.length === 3) {
    return (
      <View style={styles.collageBox}>
        <View style={[styles.collageInner, { flexDirection: 'row' }]}>
          <CollageSlot item={p[0]} w={(HOME_TILE.w - 2) / 2} h={HOME_TILE.h - 2} />
          {p.length === 2 ? <CollageSlot item={p[1]} w={(HOME_TILE.w - 2) / 2} h={HOME_TILE.h - 2} /> : (
            <View>
              <CollageSlot item={p[1]} w={(HOME_TILE.w - 2) / 2} h={(HOME_TILE.h - 2) / 2} />
              <CollageSlot item={p[2]} w={(HOME_TILE.w - 2) / 2} h={(HOME_TILE.h - 2) / 2} />
            </View>
          )}
        </View>
      </View>
    );
  }
  return (
    <View style={styles.collageBox}>
      <View style={[styles.collageInner, styles.collageGrid]}>
        {p.map((pp, i) => <CollageCell key={i} item={pp} />)}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  // No bottom padding: the separator below sits 18pt under the last caption line.
  carousel: { paddingHorizontal: spacing.xl, gap: spacing.md },
  card: { width: HOME_TILE.w },
  cardName: { fontFamily: fonts.headingSemibold, fontSize: 14, color: colors.text, marginTop: 6, letterSpacing: 0.2 },
  // Home tile: images edge to edge inside a white outline (no inset frame).
  // Inside the FadedTile frame, which carries the outline.
  collageBox: { width: '100%', height: '100%', overflow: 'hidden' },
  collageInner: { width: HOME_TILE.w - 2, height: HOME_TILE.h - 2, overflow: 'hidden' },
  collageFull: { width: HOME_TILE.w - 2, height: HOME_TILE.h - 2 },
  collageGrid: { width: HOME_TILE.w - 2, height: HOME_TILE.h - 2, flexDirection: 'row', flexWrap: 'wrap' },
  collageCell: { width: (HOME_TILE.w - 2) / 2, height: (HOME_TILE.h - 2) / 2 },
});
