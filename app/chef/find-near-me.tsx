import { View, Text, ScrollView, TouchableOpacity, StyleSheet, ActivityIndicator } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { useQuery } from '@tanstack/react-query';
import { useAuth } from '../../src/hooks/useAuth';
import { fetchPartnerOffersForStyle, openPartnerOffer, partnersAvailableHere, type PartnerOffer } from '../../src/api/partners';
import { openWhereToBuy } from '../../src/api/merchantLinks';
import { currencySymbol } from '../../src/constants/currency';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';
import { wineNameParts } from '../../src/utils/wineHeader';

// Find Wine Near Me (Pair → Suggest a Style results, owner 2026-12-07):
// Vinster Partners' bottles that fit the suggested style first, then
// Wine-Searcher's merchants for the style as the back-up.
export default function FindWineNearMeScreen() {
  const { style, region } = useLocalSearchParams<{ style?: string; region?: string }>();
  const { session } = useAuth();
  const userId = session?.user.id;
  const styleName = (style ?? '').trim();
  const regionName = (region ?? '').trim();
  const inUk = partnersAvailableHere();

  const { data: offers = [], isLoading, isError } = useQuery({
    queryKey: ['partner-style-offers', styleName, regionName],
    enabled: inUk && !!styleName,
    queryFn: () => fetchPartnerOffersForStyle(styleName, regionName),
  });

  const offerLine = (o: PartnerOffer) => {
    const size = o.bottleSizeMl !== 750 ? ` · ${o.bottleSizeMl >= 1000 ? `${o.bottleSizeMl / 1000}L` : `${o.bottleSizeMl / 10}cl`}` : '';
    const price = o.price != null ? ` · ${currencySymbol(o.currency)}${o.price.toFixed(2)}` : '';
    return `${o.vintage ?? 'NV'}${size}${price}`;
  };

  return (
    <View style={styles.container}>
      <View style={styles.header}>
        <TouchableOpacity onPress={() => router.back()} hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }} style={{ width: 40 }}>
          <Text accessibilityLabel="Back" style={styles.back}>←</Text>
        </TouchableOpacity>
        <Text style={styles.title}>Find Wine Near Me</Text>
        <View style={{ width: 40 }} />
      </View>

      <ScrollView contentContainerStyle={styles.content}>
        <Text style={styles.style}>{styleName}</Text>
        {regionName ? <Text style={styles.region}>{regionName}</Text> : null}

        <Text style={styles.section}>Vinster Partners</Text>
        {!inUk ? (
          <Text style={styles.note}>Vinster Partners deliver to UK addresses only.</Text>
        ) : isLoading ? (
          <ActivityIndicator color={colors.gold} style={{ marginVertical: spacing.md }} />
        ) : isError ? (
          <Text style={styles.note}>Couldn't load Vinster Partners just now. Please try again.</Text>
        ) : offers.length === 0 ? (
          <Text style={styles.note}>No Vinster Partner lists this style yet.</Text>
        ) : (
          <>
            {offers.map((o) => (
              <View key={o.stockId} style={styles.offer}>
                <Text style={styles.offerWine}>{[...wineNameParts(o.producer, o.wineName)].filter(Boolean).join(' ')}</Text>
                <Text style={styles.offerMeta}>{offerLine(o)}</Text>
                <Text style={styles.offerMerchant}>{o.merchantName}{o.deliveryNote ? ` · ${o.deliveryNote}` : ''}</Text>
                <TouchableOpacity style={styles.buyBtn} activeOpacity={0.8} onPress={() => void openPartnerOffer(o, userId, 'pair-style')}>
                  <Text style={styles.buyText}>Buy from {o.merchantName}</Text>
                </TouchableOpacity>
              </View>
            ))}
            <Text style={styles.disclosure}>Vinster may earn a commission from Vinster Partners. The merchant is the seller.</Text>
          </>
        )}

        <View style={styles.divider} />

        <Text style={styles.section}>More Merchants</Text>
        <Text style={styles.note}>Wine-Searcher lists merchants near you selling this style.</Text>
        <TouchableOpacity
          style={styles.wsBtn}
          activeOpacity={0.8}
          onPress={() => openWhereToBuy({ producer: null, wine_name: styleName, vintage: null }, userId, 'pair-style')}
        >
          <Text style={styles.wsText}>Search Wine-Searcher</Text>
        </TouchableOpacity>
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: colors.background },
  header: { paddingTop: 70, paddingHorizontal: spacing.xl, paddingBottom: spacing.lg, borderBottomWidth: 1, borderBottomColor: colors.border, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  back: { fontSize: 22, fontFamily: fonts.bodyRegular, color: colors.gold },
  title: { fontSize: 18, fontFamily: fonts.headingSemibold, color: colors.text, letterSpacing: 0.8, flex: 1, textAlign: 'center' },
  content: { padding: spacing.xl, paddingBottom: 80 },
  style: { fontSize: 22, fontFamily: fonts.headingBold, color: colors.text },
  region: { fontSize: 16, fontFamily: fonts.headingBold, color: colors.text, marginTop: 4 },
  section: { fontSize: 12, fontFamily: fonts.bodySemibold, color: colors.gold, textTransform: 'uppercase', letterSpacing: 1, marginTop: spacing.lg, marginBottom: spacing.sm },
  note: { fontSize: 15, fontFamily: fonts.bodyItalic, color: colors.textMuted, lineHeight: 21 },
  offer: { backgroundColor: colors.surface, borderRadius: 8, padding: spacing.md, marginBottom: spacing.sm },
  offerWine: { fontSize: 17, fontFamily: fonts.headingBold, color: colors.text },
  offerMeta: { fontSize: 14, fontFamily: fonts.bodyRegular, color: colors.text, marginTop: 2 },
  offerMerchant: { fontSize: 14, fontFamily: fonts.bodyItalic, color: colors.textMuted, marginTop: 2 },
  buyBtn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, alignItems: 'center', marginTop: spacing.sm },
  buyText: { fontSize: 14, fontFamily: fonts.headingSemibold, color: colors.gold },
  disclosure: { fontSize: 12, fontFamily: fonts.bodyItalic, color: colors.textMuted, marginTop: spacing.xs },
  divider: { height: 1, backgroundColor: colors.border, marginTop: spacing.lg },
  wsBtn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingVertical: spacing.sm, alignItems: 'center', marginTop: spacing.md },
  wsText: { fontSize: 15, fontFamily: fonts.headingSemibold, color: colors.gold },
});
