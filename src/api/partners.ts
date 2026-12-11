import * as WebBrowser from 'expo-web-browser';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { Linking } from 'react-native';
import { supabase } from './supabase';
import { phoneRegion } from './accountActivity';
import { showAlert } from '../components/AppAlert';
import { looseDocMatch, wineTokens } from '../utils/docWineMatch';
import { STYLE_GENERIC } from '../utils/styleWords';

// Vinster Partners (migration 162): UK merchants who work with Vinster
// directly. A wine card offers "Buy from a Vinster Partner" when a partner's
// stock list holds the wine; each tap is a referral with its own code, which
// the merchant reports sales against. The merchant is the seller.

export interface PartnerOffer {
  stockId: string;
  merchantId: string;
  merchantName: string;
  deliveryNote: string | null;
  checkoutCode: string | null;
  producer: string | null;
  wineName: string;
  vintage: string | null;
  bottleSizeMl: number;
  price: number | null;
  currency: string;
}

export interface PartnerWine {
  producer: string | null;
  wine_name: string | null;
  vintage: string | number | null;
  bottle_size_ml?: number | null;
  // The card's region/appellation: its words may be missing from a merchant's name.
  region?: string | null;
}

// UK time zones (the Channel Islands and Isle of Man included).
const UK_TIME_ZONES = new Set(['Europe/London', 'Europe/Belfast', 'Europe/Guernsey', 'Europe/Jersey', 'Europe/Isle_of_Man', 'GB', 'GB-Eire']);

// Partners deliver to UK addresses only, so offers show on UK phones: a UK
// region setting OR a UK time zone. The region alone misses many UK phones
// (set to English (United States), or reporting no region at all).
export function partnersAvailableHere(): boolean {
  const { country_code, time_zone } = phoneRegion();
  return country_code === 'GB' || (!!time_zone && UK_TIME_ZONES.has(time_zone));
}

export const vintageKey = (v: string | number | null | undefined): string => {
  const year = String(v ?? '').match(/\b(?:19|20)\d{2}\b/)?.[0];
  return year ?? 'NV';
};

type StockRow = {
  id: string; merchant_id: string; producer: string | null; wine_name: string; vintage: string | null;
  bottle_size_ml: number; price: number | null; currency: string;
  merchant_partners: { name: string; delivery_note: string | null; checkout_code: string | null } | null;
};

// Every partner offer for this wine, in any vintage and any bottle size. The
// name decides the match (the closest name per merchant), so a merchant's
// other vintages and formats of the same wine all come back.
export async function fetchPartnerOffers(wine: PartnerWine): Promise<PartnerOffer[]> {
  const tokens = wineTokens(wine.producer, wine.wine_name);
  if (!tokens.length) return [];
  const { data, error } = await supabase
    .from('merchant_stock')
    .select('id, merchant_id, producer, wine_name, vintage, bottle_size_ml, price, currency, merchant_partners(name, delivery_note, checkout_code)')
    .overlaps('tokens', tokens)
    .limit(500);
  if (error) throw error;
  const rows = (data ?? []) as unknown as StockRow[];
  const byMerchant = new Map<string, StockRow[]>();
  for (const r of rows) byMerchant.set(r.merchant_id, [...(byMerchant.get(r.merchant_id) ?? []), r]);
  // Vintage and size set aside, so only the name is compared.
  const line = { producer: wine.producer, wineName: wine.wine_name, vintage: '', bottleSizeMl: 750 };
  const offers: PartnerOffer[] = [];
  for (const group of byMerchant.values()) {
    const candidates = group.map((r) => ({ ...r, id: r.id, vintage: '', bottle_size_ml: 750, row: r }));
    for (const { row } of looseDocMatch(line, candidates, { lineWithin: true, optionalWords: wine.region })) {
      if (!row.merchant_partners) continue;
      offers.push({
        stockId: row.id,
        merchantId: row.merchant_id,
        merchantName: row.merchant_partners.name,
        deliveryNote: row.merchant_partners.delivery_note,
        checkoutCode: row.merchant_partners.checkout_code,
        producer: row.producer,
        wineName: row.wine_name,
        vintage: row.vintage,
        bottleSizeMl: row.bottle_size_ml,
        price: row.price,
        currency: row.currency,
      });
    }
  }
  return offers;
}

// Words too broad to tie a stock line to a suggested style on their own.
// Partner stock for a suggested STYLE (Pair → Suggest a Style), e.g. "Oregon
// Pinot Noir" / "Willamette Valley, Oregon, USA". Stock carries names only (no
// grape or region columns), so a line qualifies on the STYLE's own specific
// words — at least two of them, or its only one ("Barbaresco") — and the
// region's words only rank the matches. Best first, then cheapest; one line per
// wine per merchant.
export async function fetchPartnerOffersForStyle(style: string, region?: string | null): Promise<PartnerOffer[]> {
  const specific = (text: string | null | undefined) =>
    wineTokens(null, text ?? '').filter((t) => !STYLE_GENERIC.has(t) && !/^\d+$/.test(t));
  let styleWords = specific(style);
  const regionWords = specific(region).filter((t) => !styleWords.includes(t));
  if (!styleWords.length) styleWords = regionWords.splice(0);
  if (!styleWords.length) return [];
  const { data, error } = await supabase
    .from('merchant_stock')
    .select('id, merchant_id, producer, wine_name, vintage, bottle_size_ml, price, currency, tokens, merchant_partners(name, delivery_note, checkout_code)')
    .overlaps('tokens', styleWords)
    .limit(500);
  if (error) throw error;
  const need = Math.min(2, styleWords.length);
  const scored = ((data ?? []) as unknown as (StockRow & { tokens: string[] })[])
    .filter((r) => r.merchant_partners)
    .map((r) => {
      const have = new Set(r.tokens ?? []);
      const hits = styleWords.filter((t) => have.has(t)).length;
      return { r, hits, score: hits + regionWords.filter((t) => have.has(t)).length };
    })
    .filter((x) => x.hits >= need)
    .sort((a, b) => b.score - a.score || (a.r.price ?? Infinity) - (b.r.price ?? Infinity));
  const seen = new Set<string>();
  const offers: PartnerOffer[] = [];
  for (const { r } of scored) {
    const key = `${r.merchant_id}|${(r.producer ?? '').toLowerCase()}|${r.wine_name.toLowerCase()}`;
    if (seen.has(key)) continue;
    seen.add(key);
    offers.push({
      stockId: r.id, merchantId: r.merchant_id, merchantName: r.merchant_partners!.name,
      deliveryNote: r.merchant_partners!.delivery_note, checkoutCode: r.merchant_partners!.checkout_code,
      producer: r.producer, wineName: r.wine_name, vintage: r.vintage, bottleSizeMl: r.bottle_size_ml,
      price: r.price, currency: r.currency,
    });
    if (offers.length >= 12) break;
  }
  return offers;
}

// One vintage's offers: the card's own bottle size first, then cheapest.
export function offersForVintage(offers: PartnerOffer[], vintage: string | number | null | undefined, sizeMl: number | null | undefined): PartnerOffer[] {
  const v = vintageKey(vintage);
  const size = sizeMl ?? 750;
  return offers
    .filter((o) => vintageKey(o.vintage) === v)
    .sort((a, b) => Number(b.bottleSizeMl === size) - Number(a.bottleSizeMl === size) || (a.price ?? Infinity) - (b.price ?? Infinity));
}

// ---- Buying ----------------------------------------------------------------

const ageKey = (userId: string) => `vinster_partner_age_ok_${userId}`;

// Partners sell to adults only: asked once per account on this phone.
async function confirmAdult(userId: string): Promise<boolean> {
  try {
    if ((await AsyncStorage.getItem(ageKey(userId))) === '1') return true;
  } catch { /* ask again */ }
  return new Promise((resolve) => {
    showAlert({
      title: 'Buying wine',
      body: 'Vinster Partners sell wine to adults only. Please confirm you are 18 or over.',
      buttons: [
        { text: 'Cancel', style: 'cancel', onPress: () => resolve(false) },
        {
          text: "I'm 18 or over",
          onPress: () => {
            void AsyncStorage.setItem(ageKey(userId), '1').catch(() => {});
            resolve(true);
          },
        },
      ],
    });
  });
}

// A tap on a partner's offer: record the referral, then open the merchant's
// product page with Vinster's code on the link.
export async function openPartnerOffer(offer: PartnerOffer, userId: string | undefined, source: 'wine-card' | 'intel-card' | 'pair-style'): Promise<void> {
  if (!userId) return;
  if (!(await confirmAdult(userId))) return;
  const { data, error } = await supabase.rpc('partner_referral', { p_stock: offer.stockId, p_source: source });
  if (error || !data) {
    showAlert({ title: `Couldn't open ${offer.merchantName}`, body: 'This wine may have just sold out. Please try again later.' });
    return;
  }
  const url = String(data);
  WebBrowser.openBrowserAsync(url).catch(() => Linking.openURL(url).catch(() => {}));
}

// ---- Receipts as an independent record of partner sales (migration 163) ----

export interface ReceiptLine {
  producer: string | null;
  wineName: string | null;
  vintage: string | null;
  bottles: number;
  pricePerBottle: number | null;
  currency: string | null;
}

// Words in a shop's name that say nothing about which shop it is.
const SHOP_WORDS = new Set(['the', 'and', 'of', 'ltd', 'limited', 'llp', 'plc', 'co', 'company', 'uk', 'wine', 'wines', 'merchant', 'merchants', 'cellar', 'cellars', 'shop', 'store']);
const shopWords = (s: string) => new Set(s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().split(/[^a-z0-9]+/).filter((w) => w.length > 1 && !SHOP_WORDS.has(w)));

// After a member adds a receipt: each line that is a wine they tapped Buy on
// at a Vinster Partner shortly before is recorded as a sale for that partner —
// a record that doesn't depend on the merchant's own report. When the receipt
// shows the shop's name it must be that partner's; without one, the wine and
// the timing must match a single partner. Best effort: never blocks the import.
export async function matchReceiptToPartnerTaps(lines: ReceiptLine[], receiptMerchant: string | null, receiptDate: string | null): Promise<number> {
  try {
    const { data, error } = await supabase.rpc('my_partner_referrals');
    if (error || !data?.length) return 0;
    type Tap = { referral_id: string; merchant_name: string; producer: string | null; wine_name: string; vintage: string | null; bottle_size_ml: number | null; tapped_at: string };
    let taps = data as Tap[];
    // No printed date: today in LOCAL time — the UTC date was a day off for
    // evening purchases away from UTC (owner bug sweep 2026-12-11).
    const now = new Date();
    const localToday = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
    const day = receiptDate && /^\d{4}-\d{2}-\d{2}$/.test(receiptDate) ? receiptDate : localToday;
    // Only taps made on or before the purchase day (local), and within the 60
    // days before it — a months-old tap shouldn't claim a fresh purchase.
    const [y, m, d] = day.split('-').map(Number);
    const dayStart = new Date(y, m - 1, d).getTime();
    const dayEnd = dayStart + 864e5;
    const earliest = dayStart - 60 * 864e5;
    taps = taps.filter((t) => { const at = Date.parse(t.tapped_at); return at >= earliest && at < dayEnd; });
    if (receiptMerchant) {
      const printed = shopWords(receiptMerchant);
      taps = taps.filter((t) => [...shopWords(t.merchant_name)].some((w) => printed.has(w)));
    }
    if (!taps.length) return 0;
    let recorded = 0;
    for (const line of lines) {
      // Name and vintage decide; bottle size is set aside (a magnum bought after
      // tapping on a bottle is still the same wine from the same tap).
      const candidates = taps.map((t) => ({ id: t.referral_id, producer: t.producer, wine_name: t.wine_name, vintage: t.vintage ?? '', bottle_size_ml: 750, tap: t }));
      const matched = looseDocMatch({ producer: line.producer, wineName: line.wineName, vintage: line.vintage ?? '', bottleSizeMl: 750 }, candidates);
      if (!matched.length) continue;
      // Without the shop's name, the wine must point at one partner only.
      if (!receiptMerchant && new Set(matched.map((m) => m.tap.merchant_name)).size > 1) continue;
      const tap = matched.map((m) => m.tap).sort((a, b) => b.tapped_at.localeCompare(a.tapped_at))[0];
      const value = line.pricePerBottle != null && line.bottles > 0 ? line.pricePerBottle * line.bottles : null;
      const { data: ok } = await supabase.rpc('partner_record_receipt', {
        p_referral: tap.referral_id,
        p_value: value,
        p_currency: line.currency ?? 'GBP',
        p_bottles: line.bottles || null,
        p_wine: [line.producer, line.wineName, line.vintage].filter(Boolean).join(' '),
        p_receipt_merchant: receiptMerchant,
        p_ordered_on: day,
      });
      if (ok) recorded++;
    }
    return recorded;
  } catch {
    return 0;
  }
}
