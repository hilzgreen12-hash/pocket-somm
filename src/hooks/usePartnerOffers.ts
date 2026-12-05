import { useQuery } from '@tanstack/react-query';
import { useAuth } from './useAuth';
import { fetchPartnerOffers, partnersAvailableHere, type PartnerOffer, type PartnerWine } from '../api/partners';

const NONE: PartnerOffer[] = [];

// Every Vinster Partner offer for a wine (all vintages and sizes), shared by
// the Where to Buy card and the vintage comparison table — one lookup per wine.
export function usePartnerOffers(wine: Pick<PartnerWine, 'producer' | 'wine_name' | 'region'>): PartnerOffer[] {
  const { session } = useAuth();
  const query = useQuery({
    queryKey: ['partner-offers', wine.producer ?? '', wine.wine_name ?? '', wine.region ?? ''],
    queryFn: () => fetchPartnerOffers({ producer: wine.producer, wine_name: wine.wine_name, region: wine.region, vintage: null }),
    enabled: !!session?.user.id && partnersAvailableHere(),
    staleTime: 30 * 60 * 1000,
  });
  return query.data ?? NONE;
}
