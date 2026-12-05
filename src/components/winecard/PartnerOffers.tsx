import { Modal, View, Text, TouchableOpacity, ScrollView } from 'react-native';
import { useAuth } from '../../hooks/useAuth';
import { openPartnerOffer, type PartnerOffer } from '../../api/partners';
import { formatCurrency } from '../../constants/currency';
import { bottleSizeCl } from '../BottleSizePicker';
import { colors, spacing } from '../../constants/theme';
import { fonts } from '../../constants/fonts';
import { useWc } from './wcStyles';
import { s } from './cellar/styles';

export const PARTNER_DISCLOSURE = "Vinster Partners are independent UK merchants who pay Vinster a commission on sales. Price, stock, delivery and customer service are the merchant's.";

// Vinster Partner offers: merchant, price, bottle size, delivery note and a Buy
// button each (see src/api/partners.ts), with the commission disclosure.
export function PartnerOfferList({ offers, source, showVintage }: { offers: PartnerOffer[]; source: 'wine-card' | 'intel-card'; showVintage?: boolean }) {
  const wc = useWc();
  const { session } = useAuth();
  return (
    <View>
      {offers.map((o) => (
        <View key={o.stockId} style={{ paddingVertical: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border }}>
          <Text style={wc.BodyText}>
            {o.merchantName}
            {showVintage ? ` · ${o.vintage ?? 'NV'}` : ''}
            {` · ${bottleSizeCl(o.bottleSizeMl)}cl`}
            {o.price != null ? ` · ${formatCurrency(o.price, o.currency, { decimals: 2 })}` : ''}
          </Text>
          {o.deliveryNote ? <Text style={wc.Small}>{o.deliveryNote}</Text> : null}
          {o.checkoutCode ? <Text style={wc.Small}>Use code {o.checkoutCode} at checkout</Text> : null}
          <TouchableOpacity style={s.generateBtn} onPress={() => void openPartnerOffer(o, session?.user.id, source)} activeOpacity={0.7}>
            <Text style={s.generateBtnText}>Buy from {o.merchantName} →</Text>
          </TouchableOpacity>
        </View>
      ))}
      <Text style={[wc.Small, { marginTop: spacing.sm }]}>{PARTNER_DISCLOSURE}</Text>
    </View>
  );
}

// One vintage's partner offers, from the vintage comparison table.
export function PartnerOffersSheet({ title, offers, source, onClose }: { title: string; offers: PartnerOffer[] | null; source: 'wine-card' | 'intel-card'; onClose: () => void }) {
  return (
    <Modal visible={!!offers} transparent animationType="fade" onRequestClose={onClose}>
      <TouchableOpacity activeOpacity={1} onPress={onClose} style={{ flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'center', paddingHorizontal: spacing.lg }}>
        <TouchableOpacity activeOpacity={1} onPress={() => {}} style={{ backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.gold, padding: spacing.lg, maxHeight: '85%' }}>
          <Text style={{ fontFamily: fonts.headingSemibold, fontSize: 20, color: colors.text, textAlign: 'center', marginBottom: spacing.sm }}>{title}</Text>
          <ScrollView showsVerticalScrollIndicator={false}>
            {offers ? <PartnerOfferList offers={offers} source={source} /> : null}
          </ScrollView>
          <TouchableOpacity onPress={onClose} style={{ alignSelf: 'center', marginTop: spacing.md }} hitSlop={{ top: 8, bottom: 8, left: 16, right: 16 }}>
            <Text style={{ fontFamily: fonts.bodyRegular, fontSize: 15, color: '#FFFFFF', textDecorationLine: 'underline' }}>Close</Text>
          </TouchableOpacity>
        </TouchableOpacity>
      </TouchableOpacity>
    </Modal>
  );
}
