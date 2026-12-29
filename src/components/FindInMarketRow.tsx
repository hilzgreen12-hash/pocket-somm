import { useState } from 'react';
import { View, type StyleProp, type ViewStyle } from 'react-native';
import { IconRow } from './OptionCards';
import { CardTile } from './winecard/CardTiles';
import { PartnerOffersSheet } from './winecard/PartnerOffers';
import { fetchPartnerOffers, offersForVintage, partnersAvailableHere, type PartnerOffer } from '../api/partners';
import { openWhereToBuy } from '../api/merchantLinks';
import { useAuth } from '../hooks/useAuth';

type WhereToBuyInput = {
  producer: string | null | undefined;
  wineName: string | null | undefined;
  vintage?: string | number | null;
  region?: string | null;
  bottleSizeMl?: number | null;
  source?: 'wine-card' | 'intel-card';
};

// "Where to Buy" for one specific wine: Vinster Partners' listings when they
// stock it — that vintage when one is given, any vintage when not — otherwise
// (none, or outside the UK) Wine-Searcher. Every tap is recorded.
function useWhereToBuy({ producer, wineName, vintage, region, bottleSizeMl, source = 'intel-card' }: WhereToBuyInput) {
  const { session } = useAuth();
  const [finding, setFinding] = useState(false);
  const [offers, setOffers] = useState<PartnerOffer[] | null>(null);
  const year = vintage != null && /^\d{4}$/.test(String(vintage).trim()) ? Number(String(vintage).trim()) : null;
  const name = [producer, wineName].filter(Boolean).join(' ');

  async function find() {
    if (finding || !(producer || wineName)) return;
    if (partnersAvailableHere()) {
      setFinding(true);
      try {
        const all = await fetchPartnerOffers({ producer: producer ?? null, wine_name: wineName ?? null, vintage: year, region: region ?? null, bottle_size_ml: bottleSizeMl ?? null });
        const shown = year != null ? offersForVintage(all, year, bottleSizeMl) : all;
        if (shown.length) { setOffers(shown); return; }
      } catch { /* fall back to Wine-Searcher */ } finally { setFinding(false); }
    }
    openWhereToBuy({ producer: producer ?? '', wine_name: wineName ?? '', vintage: year != null ? String(year) : null }, session?.user.id, source);
  }

  const sheet = <PartnerOffersSheet title={year ? `${name} ${year}` : name} offers={offers} source={source} onClose={() => setOffers(null)} />;
  return { find, finding, sheet, hasWine: !!(producer || wineName) };
}

// As an icon row — review cards, Compare results and Lineup Compare.
export function FindInMarketRow({ style, ...input }: WhereToBuyInput & { style?: StyleProp<ViewStyle> }) {
  const w = useWhereToBuy(input);
  if (!w.hasWine) return null;
  return (
    <View style={style}>
      <IconRow
        icon={w.finding ? 'hourglass-outline' : 'pricetag-outline'}
        title={w.finding ? 'Looking…' : 'Where to Buy'}
        subtitle="Vinster Partners or Wine-Searcher"
        onPress={() => void w.find()}
        disabled={w.finding}
      />
      {w.sheet}
    </View>
  );
}

// As a wine card tile (owner, 2026-12-29) — beside Your Wine Review on the
// card's Overview, or on its own (wide) on the Market tab.
export function WhereToBuyTile({ wide, ...input }: WhereToBuyInput & { wide?: boolean }) {
  const w = useWhereToBuy(input);
  if (!w.hasWine) return null;
  return (
    <>
      <CardTile icon={w.finding ? 'hourglass-outline' : 'pricetag-outline'} title={w.finding ? 'Looking…' : 'Where to Buy'} onPress={() => void w.find()} disabled={w.finding} wide={wide} />
      {w.sheet}
    </>
  );
}
