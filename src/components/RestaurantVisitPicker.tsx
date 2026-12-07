import { useMemo, useState } from 'react';
import { Modal, View, Text, TextInput, TouchableOpacity, StyleSheet, FlatList, ActivityIndicator } from 'react-native';
import { useQuery } from '@tanstack/react-query';
import { useScanHistory, type RestaurantVisit } from '../hooks/useScanHistory';
import { useChosenWines } from '../hooks/useChosenWines';
import { useAuth } from '../hooks/useAuth';
import { listLineupArchives } from '../api/lineups';
import { isRestaurantVisit, sessionsWithLineups, sessionsWithWines } from '../utils/restaurantReview';
import { colors, spacing } from '../constants/theme';
import { fonts } from '../constants/fonts';

const fmtDay = (iso: string) => new Date(iso).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' });

// "Link to Restaurant Review" (owner, 2026-12-07): choose one of the user's
// restaurant visits for a wine review — the review-side twin of the visit
// form's "link reviews" picker. The caller applies the choice on Save.
export function RestaurantVisitPicker({ visible, currentSessionId, onPick, onRemove, onClose }: {
  visible: boolean;
  currentSessionId: string | null;
  onPick: (visit: RestaurantVisit) => void;
  onRemove?: () => void;
  onClose: () => void;
}) {
  const { archive, archiveLoading } = useScanHistory();
  const { chosenWines } = useChosenWines();
  const { session } = useAuth();
  const { data: lineups = [] } = useQuery({
    queryKey: ['lineup-archives', session?.user.id],
    queryFn: () => listLineupArchives(session!.user.id),
    enabled: !!session?.user.id,
  });
  const [search, setSearch] = useState('');

  // Only the visits listed in Your Restaurant Reviews — never the nameless
  // rows every wine-list scan creates.
  const restaurantVisits = useMemo(() => {
    const withWines = sessionsWithWines(chosenWines);
    const withLineups = sessionsWithLineups(lineups);
    return archive.filter((v) => isRestaurantVisit(v, withWines, withLineups));
  }, [archive, chosenWines, lineups]);

  const visits = useMemo(() => {
    const q = search.trim().toLowerCase();
    return [...restaurantVisits]
      .filter((v) => !q || `${v.restaurantName ?? ''} ${v.city ?? ''}`.toLowerCase().includes(q))
      .sort((a, b) => b.capturedAt.localeCompare(a.capturedAt));
  }, [restaurantVisits, search]);

  const close = () => { setSearch(''); onClose(); };

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={close}>
      <View style={styles.overlay}>
        <View style={styles.sheet}>
          <Text style={styles.title}>Link to Restaurant Review</Text>
          <TextInput
            style={styles.search}
            value={search}
            onChangeText={setSearch}
            placeholder="Search restaurant or city"
            placeholderTextColor={colors.textSubtle}
            returnKeyType="done"
          />
          {archiveLoading && archive.length === 0 ? (
            <ActivityIndicator color={colors.gold} style={{ marginVertical: spacing.lg }} />
          ) : visits.length === 0 ? (
            <Text style={styles.empty}>{restaurantVisits.length === 0 ? 'No restaurant reviews yet.' : 'No restaurant reviews match.'}</Text>
          ) : (
            <FlatList
              style={styles.list}
              data={visits}
              keyExtractor={(v) => v.id}
              keyboardShouldPersistTaps="handled"
              renderItem={({ item: v }) => {
                const active = v.id === currentSessionId;
                return (
                  <TouchableOpacity style={[styles.row, active && styles.rowActive]} activeOpacity={0.7} onPress={() => { setSearch(''); onPick(v); }}>
                    <View style={{ flex: 1 }}>
                      <Text style={[styles.name, active && styles.nameActive]} numberOfLines={1}>{v.restaurantName?.trim() || 'Restaurant visit'}</Text>
                      <Text style={styles.meta} numberOfLines={1}>{[v.city, fmtDay(v.capturedAt)].filter(Boolean).join(' · ')}</Text>
                    </View>
                    {active ? <Text style={styles.tick}>✓</Text> : null}
                  </TouchableOpacity>
                );
              }}
            />
          )}
          {currentSessionId && onRemove ? (
            <TouchableOpacity style={styles.removeBtn} onPress={() => { setSearch(''); onRemove(); }}>
              <Text style={styles.removeText}>Remove Link</Text>
            </TouchableOpacity>
          ) : null}
          <TouchableOpacity style={styles.cancel} onPress={close}>
            <Text style={styles.cancelText}>Cancel</Text>
          </TouchableOpacity>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  overlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'flex-start', paddingTop: '18%', paddingHorizontal: spacing.lg },
  sheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.border, padding: spacing.lg, maxHeight: '80%' },
  title: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, textAlign: 'center', marginBottom: spacing.md },
  search: { borderWidth: 1, borderColor: colors.border, borderRadius: 10, paddingHorizontal: spacing.md, paddingVertical: 10, fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, backgroundColor: colors.surface, marginBottom: spacing.sm },
  list: { flexGrow: 0 },
  empty: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.textMuted, textAlign: 'center', paddingVertical: spacing.lg },
  row: { flexDirection: 'row', alignItems: 'center', paddingVertical: spacing.md, paddingHorizontal: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border },
  rowActive: { backgroundColor: 'rgba(212,176,96,0.10)' },
  name: { fontFamily: fonts.bodySemibold, fontSize: 16, color: colors.text },
  nameActive: { color: colors.gold },
  meta: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted, marginTop: 2 },
  tick: { fontFamily: fonts.bodyBold, fontSize: 18, color: colors.gold, marginLeft: spacing.sm },
  removeBtn: { alignItems: 'center', paddingTop: spacing.md },
  removeText: { fontFamily: fonts.bodySemibold, fontSize: 15, color: colors.gold },
  cancel: { alignItems: 'center', paddingTop: spacing.md, paddingBottom: 4 },
  cancelText: { fontFamily: fonts.bodyRegular, fontSize: 15, color: colors.textMuted },
});
