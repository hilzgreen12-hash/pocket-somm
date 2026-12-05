import { View, Text, TouchableOpacity } from 'react-native';
import { useQueryClient } from '@tanstack/react-query';
import { useAuth } from '../../hooks/useAuth';
import { usePartnerOffers } from '../../hooks/usePartnerOffers';
import { openWhereToBuy, WHERE_TO_BUY_RECENT_KEY, type WhereToBuySource, type WhereToBuyWine } from '../../api/merchantLinks';
import { offersForVintage } from '../../api/partners';
import { colors, spacing } from '../../constants/theme';
import { useWc } from './wcStyles';
import { s } from './cellar/styles';
import { PartnerOfferList } from './PartnerOffers';

// Where to Buy. Vinster Partners first: when a partner sells this vintage (any
// bottle size, the card's own size first), their offers lead and Wine-Searcher
// drops to a small link. Otherwise the Wine-Searcher button as before. Every
// tap is recorded. Shared by the cellar wine card and the Wine Intel card.
export function WhereToBuyCard({ wine, source }: { wine: WhereToBuyWine & { bottle_size_ml?: number | null; region?: string | null }; source: WhereToBuySource }) {
  const wc = useWc();
  const { session } = useAuth();
  const userId = session?.user.id;
  const qc = useQueryClient();
  const refreshList = () => void qc.invalidateQueries({ queryKey: [WHERE_TO_BUY_RECENT_KEY] });

  const allOffers = usePartnerOffers(wine);
  const offers = offersForVintage(allOffers, wine.vintage, wine.bottle_size_ml);
  const findMerchants = () => openWhereToBuy(wine, userId, source, refreshList);

  return (
    <View style={wc.Card}>
      <Text style={wc.H2}>Where to Buy</Text>
      {offers.length > 0 ? (
        <>
          <Text style={[wc.BodyText, { color: colors.gold }]}>Vinster Partners</Text>
          <PartnerOfferList offers={offers} source={source === 'intel-card' ? 'intel-card' : 'wine-card'} />
          <TouchableOpacity onPress={findMerchants} activeOpacity={0.7} style={{ marginTop: spacing.sm }}>
            <Text style={wc.LinkSmall}>More merchants on Wine-Searcher →</Text>
          </TouchableOpacity>
        </>
      ) : (
        <>
          <Text style={wc.BodyText}>Compare prices from merchants near you on Wine-Searcher.</Text>
          <TouchableOpacity style={s.generateBtn} onPress={findMerchants} activeOpacity={0.7}>
            <Text style={s.generateBtnText}>Find Merchants →</Text>
          </TouchableOpacity>
        </>
      )}
    </View>
  );
}
