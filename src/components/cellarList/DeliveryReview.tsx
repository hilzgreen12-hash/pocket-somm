import { useEffect, useMemo, useState } from 'react';
import { View, Text, ScrollView, TouchableOpacity, StyleSheet, ActivityIndicator } from 'react-native';
import { router } from 'expo-router';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { useAuth } from '../../hooks/useAuth';
import { useRacks } from '../../hooks/useRacks';
import { invalidateCellarViews } from '../../hooks/useCellar';
import { getCellarWines } from '../../api/cellar';
import { getBins } from '../../api/bins';
import { fetchStorageLocations } from '../../api/storageLocations';
import { fetchPlacementsForWines, moveBottlesToLocation, type CellarPlacement } from '../../api/placements';
import { moveExternalBottlesHome, type HomeDestination } from '../../services/moveBottles';
import { looseDocMatch } from '../../utils/docWineMatch';
import { wineNameKey } from '../../utils/wineIdentity';
import { wineHeaderLine, wineNameParts } from '../../utils/wineHeader';
import { MoveHomeModal } from './MoveHomeModal';
import { showAlert } from '../AppAlert';
import type { CellarImportWine } from '../../api/label';
import type { CellarWine } from '../../types/wine';
import { colors, spacing } from '../../constants/theme';
import { fontsSpectral as fonts } from '../../constants/fonts';

// Delivery Document (owner, 2026-12-08): a delivery note (or other paperwork)
// for cases moving from one place to another. Each wine on it is matched to the
// cellar — same wine, vintage and bottle size, else the closest by name, as
// Update Purchase Prices does — and the user picks where the delivery is going.
// Bottles come out of external storage first; bottles already at home move only
// into an alt cellar (a rack, bin or the list leaves home bottles where they
// are). Storage only ever moves external → home, so no external destination is
// offered. Nothing is added to the cellar: wines that aren't in it are listed
// so the user can add them another way.

const norm = (s: string | null | undefined) => (s ?? '').trim().toLowerCase();
function lineKey(producer: string | null | undefined, wineName: string | null | undefined, vintage: string | number | null | undefined, size: number | null | undefined) {
  const name = wineNameKey(producer, wineName) || norm(`${producer ?? ''} ${wineName ?? ''}`);
  return `${name}|${norm(String(vintage ?? ''))}|${size ?? 750}`;
}
const docBottles = (w: CellarImportWine) => (Number.isFinite(w.totalBottles) && w.totalBottles > 0 ? Math.round(w.totalBottles) : 1);
const plural = (n: number, one: string, many: string) => `${n} ${n === 1 ? one : many}`;

type Match = {
  key: string;
  lines: CellarWine[];          // the cellar line(s) this wine sits on
  docName: string | null;       // the note's wording, when matched by name only
  onNote: number;               // bottles on the delivery note
  external: number;             // of the cellar's bottles, how many are in external storage
  externalNames: string[];
  total: number;                // the cellar's bottles of it
};

type Result = { moved: number; wines: number; atHome: number; destName: string; rackId?: string; binId?: string };

export function DeliveryReview({ rows, warning, onChooseAnother }: {
  rows: CellarImportWine[];
  warning: string | null;
  onChooseAnother: () => void;
}) {
  const { session } = useAuth();
  const userId = session?.user.id;
  const qc = useQueryClient();
  const { racks } = useRacks();
  const { data: bins = [] } = useQuery({ queryKey: ['bins', userId], queryFn: () => getBins(userId!), enabled: !!userId });

  const [loading, setLoading] = useState(true);
  const [matches, setMatches] = useState<Match[]>([]);
  const [notInCellar, setNotInCellar] = useState<string[]>([]);
  const [keep, setKeep] = useState<boolean[]>([]);
  const [externalIds, setExternalIds] = useState<Set<string>>(new Set());
  const [placements, setPlacements] = useState<CellarPlacement[]>([]);
  const [locations, setLocations] = useState<Awaited<ReturnType<typeof fetchStorageLocations>>>([]);
  const [dest, setDest] = useState<HomeDestination | null>(null);
  const [pickerOpen, setPickerOpen] = useState(false);
  const [moving, setMoving] = useState(false);
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    if (!userId) return;
    let off = false;
    (async () => {
      try {
        const [cellarAll, locs] = await Promise.all([getCellarWines(userId), fetchStorageLocations(userId)]);
        const cellar = cellarAll.filter((w) => !w.archived_at && (w.quantity ?? 0) > 0);
        const ext = new Set(locs.filter((l) => l.is_external).map((l) => l.id));
        const byKey = new Map<string, CellarWine[]>();
        for (const w of cellar) {
          const k = lineKey(w.producer, w.wine_name, w.vintage, w.bottle_size_ml);
          byKey.set(k, [...(byKey.get(k) ?? []), w]);
        }
        const found = new Map<string, Match>();
        const missing: string[] = [];
        for (const row of rows) {
          const k = lineKey(row.producer, row.wineName, row.vintage, row.bottleSizeMl);
          let lines = byKey.get(k) ?? [];
          let loose = false;
          if (!lines.length) { lines = looseDocMatch({ ...row, bottleSizeMl: row.bottleSizeMl ?? 750 }, cellar); loose = lines.length > 0; }
          const name = [...wineNameParts(row.producer, row.wineName)].filter(Boolean).join(' ') + (row.vintage ? ` ${row.vintage}` : '');
          if (!lines.length) { missing.push(name.trim() || 'A wine with no name'); continue; }
          const id = lines.map((l) => l.id).sort().join(',');
          const had = found.get(id);
          if (had) { had.onNote += docBottles(row); continue; }
          found.set(id, { key: id, lines, docName: loose ? name : null, onNote: docBottles(row), external: 0, externalNames: [], total: lines.reduce((n, l) => n + (l.quantity ?? 0), 0) });
        }
        const list = [...found.values()];
        const pls = await fetchPlacementsForWines(list.flatMap((m) => m.lines.map((l) => l.id)));
        for (const m of list) {
          const ids = new Set(m.lines.map((l) => l.id));
          const extPls = pls.filter((p) => ids.has(p.cellar_wine_id) && p.kind === 'location' && ext.has(p.storage_location_id ?? ''));
          m.external = extPls.reduce((n, p) => n + (p.quantity ?? 0), 0);
          m.externalNames = [...new Set(extPls.map((p) => locs.find((l) => l.id === p.storage_location_id)?.name).filter((n): n is string => !!n))];
        }
        if (off) return;
        setMatches(list);
        setKeep(list.map((m) => m.total > 0));
        setNotInCellar(missing);
        setExternalIds(ext);
        setPlacements(pls);
        setLocations(locs);
      } catch (err) {
        if (!off) showAlert({ title: "Couldn't read your cellar", body: err instanceof Error ? err.message : 'Please try again.' });
      } finally {
        if (!off) setLoading(false);
      }
    })();
    return () => { off = true; };
  }, [rows, userId]);

  const toMove = (m: Match) => Math.min(m.onNote, m.total);
  const chosen = useMemo(() => matches.filter((_, i) => keep[i]), [matches, keep]);
  const bottles = chosen.reduce((n, m) => n + toMove(m), 0);
  const destName = !dest ? null : dest.kind === 'list' ? 'Your Full Cellar List' : dest.name;

  async function move() {
    if (!dest || moving || !chosen.length) return;
    setMoving(true);
    let moved = 0, wines = 0, atHome = 0;
    try {
      for (const m of chosen) {
        let left = toMove(m);
        let movedHere = 0;
        for (const line of m.lines) {
          if (left <= 0) break;
          const extPls = placements.filter((p) => p.cellar_wine_id === line.id && p.kind === 'location' && externalIds.has(p.storage_location_id ?? ''));
          const ext = extPls.reduce((n, p) => n + (p.quantity ?? 0), 0);
          if (ext > 0) {
            const n = await moveExternalBottlesHome(line.id, Math.min(left, ext), extPls, dest);
            left -= n; movedHere += n;
          }
          // Bottles already at home move only into an alt cellar.
          const home = Math.max(0, (line.quantity ?? 0) - ext);
          if (left > 0 && home > 0) {
            const take = Math.min(left, home);
            if (dest.kind === 'location') {
              await moveBottlesToLocation(line, dest.id, take);
              movedHere += take;
            } else atHome += take;
            left -= take;
          }
        }
        moved += movedHere;
        if (movedHere > 0) wines++;
      }
      setResult({
        moved, wines, atHome, destName: destName ?? '',
        rackId: dest.kind === 'rack' ? dest.id : undefined,
        binId: dest.kind === 'bin' ? dest.id : undefined,
      });
    } catch (err) {
      showAlert({ title: moved ? `Moved ${plural(moved, 'bottle', 'bottles')}, then hit a snag` : 'Could not move the delivery', body: err instanceof Error ? err.message : 'Please try again.' });
    } finally {
      invalidateCellarViews(qc);
      qc.invalidateQueries({ queryKey: ['placements'] }).catch(() => {});
      qc.invalidateQueries({ queryKey: ['placements-list'] }).catch(() => {});
      setMoving(false);
    }
  }

  if (loading) {
    return (
      <View style={styles.center}>
        <ActivityIndicator color={colors.gold} />
        <Text style={styles.hint}>Matching the delivery to your cellar…</Text>
      </View>
    );
  }

  if (result) {
    return (
      <ScrollView contentContainerStyle={styles.content}>
        <Text style={styles.doneTitle}>Delivery moved</Text>
        <Text style={styles.lead}>
          {plural(result.moved, 'bottle', 'bottles')} of {plural(result.wines, 'wine', 'wines')} moved to {result.destName}.
        </Text>
        {result.rackId ? <Text style={styles.hint}>They're waiting to be placed — open the rack and tap a slot for each.</Text> : null}
        {result.binId ? <Text style={styles.hint}>They're waiting to be placed in the bin.</Text> : null}
        {result.atHome > 0 ? (
          <Text style={styles.hint}>{plural(result.atHome, 'bottle was', 'bottles were')} already at home, so {result.atHome === 1 ? 'it stays' : 'they stay'} where {result.atHome === 1 ? 'it is' : 'they are'}.</Text>
        ) : null}
        {result.rackId ? (
          <TouchableOpacity style={styles.primaryBtn} onPress={() => router.replace(`/cellar/rack/${result.rackId}` as any)} activeOpacity={0.85}>
            <Text style={styles.primaryBtnText}>Open {result.destName}</Text>
          </TouchableOpacity>
        ) : result.binId ? (
          <TouchableOpacity style={styles.primaryBtn} onPress={() => router.replace(`/cellar/bin/${result.binId}` as any)} activeOpacity={0.85}>
            <Text style={styles.primaryBtnText}>Open {result.destName}</Text>
          </TouchableOpacity>
        ) : null}
        <TouchableOpacity style={styles.secondaryBtn} onPress={() => router.replace('/cellar/list' as any)} activeOpacity={0.85}>
          <Text style={styles.secondaryBtnText}>Your Full Cellar List</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.secondaryBtn} onPress={() => router.back()} activeOpacity={0.85}>
          <Text style={styles.secondaryBtnText}>Done</Text>
        </TouchableOpacity>
      </ScrollView>
    );
  }

  return (
    <ScrollView contentContainerStyle={styles.content}>
      {warning ? <Text style={styles.warning}>{warning}</Text> : null}
      {matches.length === 0 ? (
        <>
          <Text style={styles.lead}>None of the wines on this document are in your cellar yet.</Text>
          <Text style={styles.hint}>Add them first with Add Wine → Scan a Receipt/Invoice, then come back to move them.</Text>
        </>
      ) : (
        <>
          <Text style={styles.sectionLabel}>On this delivery · {plural(bottles, 'bottle', 'bottles')}</Text>
          {matches.map((m, i) => {
            const w = m.lines[0];
            const n = toMove(m);
            const where = m.external > 0
              ? `${m.external} in ${m.externalNames.join(', ') || 'external storage'}`
              : 'already at home';
            return (
              <TouchableOpacity
                key={m.key}
                style={[styles.row, !keep[i] && styles.rowOff]}
                onPress={() => setKeep((prev) => prev.map((v, j) => (j === i ? !v : v)))}
                activeOpacity={0.7}
              >
                <Text style={[styles.checkbox, keep[i] && styles.checkboxOn]}>{keep[i] ? '☑' : '☐'}</Text>
                <View style={{ flex: 1 }}>
                  <Text style={styles.rowName} numberOfLines={2}>{wineHeaderLine(w.producer, w.wine_name, w.vintage) || w.wine_name}</Text>
                  {m.docName ? <Text style={styles.rowMeta} numberOfLines={1}>On the note: {m.docName}</Text> : null}
                  <Text style={styles.rowMeta}>
                    {plural(n, 'bottle', 'bottles')} to move · {where}
                    {m.onNote > m.total ? ` · the note lists ${m.onNote}, your cellar has ${m.total}` : ''}
                  </Text>
                </View>
              </TouchableOpacity>
            );
          })}

          <Text style={[styles.sectionLabel, { marginTop: spacing.lg }]}>Where is it going?</Text>
          <TouchableOpacity style={styles.secondaryBtn} onPress={() => setPickerOpen(true)} activeOpacity={0.85}>
            <Text style={styles.secondaryBtnText}>{destName ?? 'Choose a location'}</Text>
          </TouchableOpacity>
          {dest && dest.kind !== 'location' && chosen.some((m) => m.total > m.external) ? (
            <Text style={styles.hint}>Bottles already at home only move into an alt cellar; the rest stay where they are.</Text>
          ) : null}

          <TouchableOpacity
            style={[styles.primaryBtn, (!dest || !chosen.length || moving) && styles.btnOff]}
            disabled={!dest || !chosen.length || moving}
            onPress={() => void move()}
            activeOpacity={0.85}
          >
            <Text style={styles.primaryBtnText}>{moving ? 'Moving…' : `Move ${plural(bottles, 'bottle', 'bottles')}`}</Text>
          </TouchableOpacity>
        </>
      )}

      {notInCellar.length ? (
        <>
          <Text style={[styles.sectionLabel, { marginTop: spacing.lg }]}>Not in your cellar · {notInCellar.length}</Text>
          {notInCellar.map((n, i) => <Text key={i} style={styles.missing}>· {n}</Text>)}
          <Text style={styles.hint}>These aren't moved. To add them, use Add Wine → Scan a Receipt/Invoice.</Text>
        </>
      ) : null}

      <TouchableOpacity style={styles.secondaryBtn} onPress={onChooseAnother} activeOpacity={0.85}>
        <Text style={styles.secondaryBtnText}>Choose another document</Text>
      </TouchableOpacity>

      <MoveHomeModal
        visible={pickerOpen}
        subtitle="Where is this delivery going?"
        racks={racks}
        bins={bins}
        storageLocations={locations}
        onPick={(d) => { setDest(d); setPickerOpen(false); }}
        onClose={() => setPickerOpen(false)}
      />
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  content: { padding: spacing.xl, paddingBottom: 60 },
  center: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: spacing.xl, gap: spacing.md },
  lead: { fontSize: 17, fontFamily: fonts.headingRegular, color: colors.text, lineHeight: 24, textAlign: 'center', marginVertical: spacing.sm },
  hint: { fontSize: 14, fontFamily: fonts.bodyItalic, color: colors.textMuted, textAlign: 'center', lineHeight: 20, marginTop: spacing.sm },
  warning: { fontSize: 14, fontFamily: fonts.bodyItalic, color: colors.gold, lineHeight: 20, marginBottom: spacing.md },
  sectionLabel: { fontFamily: fonts.bodySemibold, fontSize: 13, color: colors.gold, letterSpacing: 1.2, textTransform: 'uppercase', marginBottom: spacing.sm },
  row: { flexDirection: 'row', alignItems: 'center', gap: spacing.md, paddingVertical: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border },
  rowOff: { opacity: 0.4 },
  checkbox: { fontSize: 22, color: colors.textMuted },
  checkboxOn: { color: colors.gold },
  rowName: { fontFamily: fonts.headingSemibold, fontSize: 15, color: colors.text },
  rowMeta: { fontFamily: fonts.bodyRegular, fontSize: 12, color: colors.textMuted, marginTop: 2 },
  missing: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.text, marginBottom: 4 },
  primaryBtn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 14, paddingVertical: spacing.md, alignItems: 'center', marginTop: spacing.md },
  primaryBtnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  secondaryBtn: { borderWidth: 1, borderColor: colors.border, borderRadius: 14, paddingVertical: spacing.md, alignItems: 'center', marginTop: spacing.sm },
  secondaryBtnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.text },
  btnOff: { opacity: 0.4 },
  doneTitle: { fontFamily: fonts.headingBold, fontSize: 26, color: colors.text, textAlign: 'center' },
});
