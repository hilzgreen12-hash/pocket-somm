import { useState } from 'react';
import { View, type StyleProp, type ViewStyle } from 'react-native';
import { IconRow } from './OptionCards';
import { PartnerOffersSheet } from './winecard/PartnerOffers';
import { fetchPartnerOffers, offersForVintage, partnersAvailableHere, type PartnerOffer } from '../api/partners';
import { openWhereToBuy } from '../api/merchantLinks';
import { useAuth } from '../hooks/useAuth';

// "Find In The Market" (owner, 2026-12-17) for one specific wine: Vinster
// Partners' listings when they stock it — that vintage when one is given, any
// vintage when not — otherwise (none, or outside the UK) Wine-Searcher.
// Used on review cards, archived wines, Compare results and Lineup Compare.
export function FindInMarketRow({ producer, wineName, vintage, region, bottleSizeMl, source = 'intel-card', style }: {
  producer: string | null | undefined;
  wineName: string | null | undefined;
  vintage?: string | number | null;
  region?: string | null;
  bottleSizeMl?: number | null;
  source?: 'wine-card' | 'intel-card';
  style?: StyleProp<ViewStyle>;
}) {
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

  if (!(producer || wineName)) return null;
  return (
    <View style={style}>
      <IconRow
        icon={finding ? 'hourglass-outline' : 'pricetag-outline'}
        title={finding ? 'Looking…' : 'Find In The Market'}
        subtitle="Vinster Partners or Wine-Searcher"
        onPress={() => void find()}
        disabled={finding}
      />
      <PartnerOffersSheet title={year ? `${name} ${year}` : name} offers={offers} source={source} onClose={() => setOffers(null)} />
    </View>
  );
}
