import { useState } from 'react';
import { View, Text, TextInput, TouchableOpacity, ScrollView, StyleSheet, Modal, Image, ActivityIndicator } from 'react-native';
import { KeyboardAwareScrollView } from 'react-native-keyboard-controller';
import { showAlert } from '../../src/components/AppAlert';
import { ensureConnectionForUpload } from '../../src/utils/connectionGuard';
import { router, useLocalSearchParams } from 'expo-router';
import { useKeepAwake } from 'expo-keep-awake';
import { launchImageLibrary } from '../../src/utils/imagePicker';
import { ensureMediaPermission } from '../../src/utils/mediaPermissions';
import { SearchProgress } from '../../src/components/SearchProgress';
import { WineSearchModal } from '../../src/components/WineSearchModal';
import { PairVoiceModal } from '../../src/components/PairVoiceModal';
import { useLabelStore } from '../../src/stores/labelStore';
import { useChefLabelHistory } from '../../src/hooks/useChefHistory';
import { usePreferences } from '../../src/hooks/usePreferences';
import { useCellar } from '../../src/hooks/useCellar';
import { generatePairings, prepareImageBase64, scanLabel } from '../../src/api/label';
import type { CellarWine } from '../../src/types/wine';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';

const DIETARY_OPTIONS = ['None', 'Vegetarian', 'Vegan', 'Pescatarian', 'Other'];
const ALLERGY_OPTIONS = ['None', 'Nut Free', 'Dairy Free', 'Gluten Free', 'Other'];
const DIFFICULTY_OPTIONS = ['Any', 'Super Simple', 'Easy to Moderate', 'Challenging', 'Very Technical'];
const COURSE_OPTIONS = ['Any', 'Amuse Bouche / Canapés', 'Starter', 'Main', 'Pudding / Dessert'];

const TIME_OPTIONS: { value: string; label: string; sub?: string }[] = [
  { value: 'any',        label: 'Any' },
  { value: 'under_30',   label: 'Time is of the Essence', sub: 'Under 30 minutes' },
  { value: 'under_1h',   label: 'Easy Breezy',            sub: 'Under 1 hour' },
  { value: 'all_day',    label: "I've got all day",        sub: 'Up to 3 hours' },
  { value: 'low_slow',   label: 'Low & Slow',             sub: '3 hours plus' },
];

type DropdownField = 'dietary' | 'allergy' | 'course' | 'difficulty' | 'time' | 'people' | null;

export default function ReviewRequirementsScreen() {
  useKeepAwake();
  const { from, wineId, backTo, wine: wineParam } = useLocalSearchParams<{ from?: string; wineId?: string; backTo?: string; wine?: string }>();
  // The wine always comes first:
  //  - from === 'cellar': the bottle is already known (came from a cellar
  //    wine card), so this screen asks about the recipe straight away.
  //  - otherwise (Pair tab "I've got a wine, find me a recipe"): this screen
  //    first asks for the wine — scan, upload, cellar or search. Once it's
  //    confirmed it opens again with wine=chosen and asks about the recipe.
  const isFromCellar = from === 'cellar';
  const wineKnown = isFromCellar || wineParam === 'chosen';
  // When the user arrived from the cellar wine card, thread the source
  // through to /chef/results so its Back button can route home properly.
  const resultsQuery = (() => {
    const p = new URLSearchParams();
    if (isFromCellar && wineId) { p.set('from', 'cellar'); p.set('wineId', wineId); }
    if (backTo) p.set('backTo', backTo); // pop back to the Wine Intel card, not the Pair tab
    const s = p.toString();
    return s ? `?${s}` : '';
  })();
  const { wineDetailsConfirmed, pairings, setPairings, setError, setFilters, setImage, setWineDetails, setWineDetailsConfirmed } = useLabelStore();
  const { sessions: labelSessions } = useChefLabelHistory();
  const { preferences } = usePreferences();
  const { wines } = useCellar();

  // "View Last Result" — reopen the current in-memory recipe result if there is
  // one, otherwise the most recent saved label scan. Mirrors the Pair tab.
  function handleViewLastResult() {
    // backTo: 'requirements' tells the results screen to simply pop back HERE on
    // Back, rather than detouring to the Cookbook (the fromHistory default).
    if (wineDetailsConfirmed && pairings.length) {
      router.push({ pathname: '/chef/results', params: { backTo: 'requirements' } });
      return;
    }
    const last = labelSessions[0];
    if (!last) {
      showAlert({ title: 'No previous search', body: 'Once you save a label scan to your archive, you can come back here to revisit it.' });
      return;
    }
    router.push({
      pathname: '/chef/results',
      params: { fromHistory: 'true', sessionId: last.id, savedAt: last.saved_at, city: last.city ?? '', backTo: 'requirements' },
    });
  }

  const [dietary, setDietary] = useState<string>('None');
  const [allergy, setAllergy] = useState<string>('None');
  // Free-text entries revealed when "Other" is chosen in either dropdown.
  const [customDietary, setCustomDietary] = useState('');
  const [customAllergy, setCustomAllergy] = useState('');
  const [specificConcerns, setSpecificConcerns] = useState('');
  const [course, setCourse] = useState<string>('Any');
  const [difficulty, setDifficulty] = useState<string>('Any');
  const [timeChoice, setTimeChoice] = useState<string>('any');
  const [people, setPeople] = useState<string>('2');
  const [loading, setLoading] = useState(false);
  const [openDropdown, setOpenDropdown] = useState<DropdownField>(null);
  // Holds the picked screenshot while it's being read (Mode B upload).
  const [uploadingImage, setUploadingImage] = useState<string | null>(null);
  const [cellarPickerOpen, setCellarPickerOpen] = useState(false);
  // Free-text filter for the "Select a Wine From Your Cellar" list.
  const [cellarSearch, setCellarSearch] = useState('');
  // Catalog Search (replaces free-text Manual Input).
  const [wineSearchOpen, setWineSearchOpen] = useState(false);
  // Ask Vinster — the "A dish for my wine" conversation instead of the form.
  const [askOpen, setAskOpen] = useState(false);

  // Narrow the cellar list by producer / wine / region / vintage as the user types.
  const cellarResults = (() => {
    const q = cellarSearch.trim().toLowerCase();
    if (!q) return wines;
    return wines.filter((cw) =>
      [cw.producer, cw.wine_name, cw.region, cw.vintage != null ? String(cw.vintage) : '']
        .filter(Boolean).join(' ').toLowerCase().includes(q)
    );
  })();

  function closeCellarPicker() {
    setCellarPickerOpen(false);
    setCellarSearch('');
  }

  const timeBlock = TIME_OPTIONS.find((t) => t.value === timeChoice) ?? TIME_OPTIONS[0];
  const timeDisplay = timeBlock.sub ? `${timeBlock.label} · ${timeBlock.sub}` : timeBlock.label;

  // Combine profile preferences with the per-pairing additions chosen here.
  // Profile values stay the baseline; this screen adds extras for THIS recipe
  // only. "None" / "Any" act as no-op selections.
  function buildFilters() {
    const profileDietary = preferences?.dietaryNeeds ?? [];
    const profileAllergies = preferences?.allergyRisks ?? [];
    const dietaryAdds = dietary === 'Other'
      ? (customDietary.trim() ? [customDietary.trim()] : [])
      : dietary !== 'None' ? [dietary] : [];
    const allergyAdds = allergy === 'Other'
      ? (customAllergy.trim() ? [customAllergy.trim()] : [])
      : allergy !== 'None' ? [allergy] : [];
    const mergedDietary = Array.from(new Set([...profileDietary, ...dietaryAdds]));
    const mergedAllergies = Array.from(new Set([...profileAllergies, ...allergyAdds]));
    const mergedConcerns = [
      preferences?.specificConcerns?.trim() || '',
      specificConcerns.trim(),
    ].filter(Boolean).join('. ');

    const timeLabel = timeChoice !== 'any' && timeBlock.sub
      ? `${timeBlock.label} (${timeBlock.sub})`
      : null;

    return {
      dietary: (mergedDietary[0] ?? null) as any,
      allergens: mergedAllergies as any,
      customAllergen: '',
      dietaryNote: null,
      course: course !== 'Any' ? course : null,
      difficulty: difficulty !== 'Any' ? difficulty : null,
      timeConsideration: timeLabel,
      specificConcerns: mergedConcerns || null,
      regionalPreferences: preferences?.regionalPreferences ?? [],
      nutritionalPreferences: preferences?.nutritionalPreferences ?? [],
      servings: parseInt(people, 10) || null,
    };
  }

  // Mode A (from a cellar wine) — the bottle is already known, so generate now.
  async function handleContinue() {
    if (!wineDetailsConfirmed) {
      showAlert({ title: 'Missing wine details', body: 'Please confirm the wine first.' });
      router.replace('/chef/confirm');
      return;
    }
    setLoading(true);
    try {
      const filters = buildFilters();
      const pairings = await generatePairings(wineDetailsConfirmed, filters);
      setPairings(pairings);
      setFilters(filters as unknown as Record<string, unknown>);
      // The user is offered a "Save to Archive" button on the results screen;
      // we no longer persist eagerly here.
      router.replace(`/chef/results${resultsQuery}`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to generate pairings');
      showAlert({ title: 'Error', body: 'Could not generate pairings. Please try again.' });
    } finally {
      setLoading(false);
    }
  }

  // Choosing the wine (Pair tab flow) — scan, upload or search lead to
  // Confirm Wine Details, which brings the person back here with wine=chosen.
  function handleScan() {
    router.push('/chef/camera');
  }

  async function handleUpload() {
    if (!(await ensureMediaPermission('library'))) return;
    const result = await launchImageLibrary({ mediaTypes: ['images'], quality: 1 });
    if (result.canceled || !result.assets[0]) return;
    const uri = result.assets[0].uri;
    if (!(await ensureConnectionForUpload())) return;
    // Show the picked photo + a "Reading the label…" overlay during the
    // base64-prepare + Claude scan call, mirroring the camera flow.
    setUploadingImage(uri);
    try {
      const base64 = await prepareImageBase64(uri);
      setImage(uri, base64);
      const details = await scanLabel(base64);
      setWineDetails(details);
      router.push('/chef/confirm');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed to scan label');
      router.push('/chef/confirm');
    } finally {
      setUploadingImage(null);
    }
  }

  // Mode B — pick a wine from the catalog Search (replaces free-text Manual
  // Input). Pre-fills the confirm form with the chosen identity; the user can
  // still tweak fields, and WineSearchInput's own "Use '<typed>'" fallback
  // covers a wine genuinely not in the catalog.
  function handleSearchSelect(r: { producer: string; wineName: string | null; region: string | null; style: string | null; vintage: string | null }) {
    setWineDetails({ producer: r.producer ?? '', region: r.region ?? '', wineName: r.wineName ?? null, vintage: r.vintage ?? '', style: r.style ?? null } as any);
    router.push('/chef/confirm');
  }

  // A wine already in the cellar is known, so it skips Confirm Wine Details.
  function handleSelectCellarWine(cw: CellarWine) {
    closeCellarPicker();
    setWineDetailsConfirmed({
      producer: cw.producer ?? '',
      region: cw.region ?? '',
      wineName: cw.wine_name || null,
      vintage: cw.vintage != null ? String(cw.vintage) : 'NV',
      style: null,
    } as any);
    router.push('/chef/review-requirements?wine=chosen');
  }

  if (loading) {
    return (
      <SearchProgress
        title="Crafting your pairings…"
        subtitle="Vinster needs up to a minute for your result"
        body="Vinster is selecting three chef-inspired dishes to complement your wine"
        durationMs={65000}
      />
    );
  }

  function dropdownConfig(field: DropdownField): { title: string; options: { value: string; label: string; sub?: string }[]; selected: string; onSelect: (v: string) => void } | null {
    if (field === 'dietary') {
      return {
        title: 'Dietary Concerns',
        options: DIETARY_OPTIONS.map((o) => ({ value: o, label: o })),
        selected: dietary,
        onSelect: setDietary,
      };
    }
    if (field === 'allergy') {
      return {
        title: 'Allergies',
        options: ALLERGY_OPTIONS.map((o) => ({ value: o, label: o })),
        selected: allergy,
        onSelect: setAllergy,
      };
    }
    if (field === 'course') {
      return {
        title: 'Which course are you planning?',
        options: COURSE_OPTIONS.map((o) => ({ value: o, label: o })),
        selected: course,
        onSelect: setCourse,
      };
    }
    if (field === 'difficulty') {
      return {
        title: 'Recipe Difficulty',
        options: DIFFICULTY_OPTIONS.map((o) => ({ value: o, label: o })),
        selected: difficulty,
        onSelect: setDifficulty,
      };
    }
    if (field === 'time') {
      return {
        title: 'Time Consideration',
        options: TIME_OPTIONS,
        selected: timeChoice,
        onSelect: setTimeChoice,
      };
    }
    if (field === 'people') {
      return {
        title: 'How many people are you cooking for?',
        options: Array.from({ length: 12 }, (_, i) => ({ value: String(i + 1), label: String(i + 1) })),
        selected: people,
        onSelect: setPeople,
      };
    }
    return null;
  }

  const activeDropdown = dropdownConfig(openDropdown);

  // Upload-in-progress overlay and the cellar picker, shared by both steps.
  const uploadModal = (
    <>
      {/* Upload-in-progress overlay — shows the picked screenshot
          with a spinner while it's being read. */}
      <Modal visible={!!uploadingImage} transparent animationType="fade">
        <View style={styles.uploadOverlay}>
          {uploadingImage ? (
            <Image source={{ uri: uploadingImage }} style={StyleSheet.absoluteFill} resizeMode="cover" />
          ) : null}
          <View style={styles.uploadScrim} />
          <View style={styles.uploadStatus}>
            <ActivityIndicator size="large" color={colors.gold} />
            <Text style={styles.uploadStatusText}>Reading the label…</Text>
          </View>
        </View>
      </Modal>
    </>
  );
  const cellarPickerModal = (
    <>
      {/* Select a wine from the cellar — a known bottle, so no confirm step. */}
      <Modal visible={cellarPickerOpen} transparent animationType="fade" onRequestClose={closeCellarPicker}>
        <TouchableOpacity style={styles.modalOverlay} activeOpacity={1} onPress={closeCellarPicker}>
          <TouchableOpacity activeOpacity={1} style={styles.modalSheet} onPress={() => {}}>
            <Text style={styles.cellarPickerTitle}>Select a Wine From Your Cellar</Text>
            <View style={styles.cellarPickerDivider} />
            {wines.length === 0 ? (
              <Text style={styles.pickerEmpty}>Your cellar is empty — add wines to your cellar first, or scan/upload a label above.</Text>
            ) : (
              <>
                <TextInput
                  style={styles.cellarSearch}
                  placeholder="Search your cellar…"
                  placeholderTextColor={colors.textMuted}
                  value={cellarSearch}
                  onChangeText={setCellarSearch}
                  autoCorrect={false}
                  returnKeyType="search"
                  clearButtonMode="while-editing"
                />
                {cellarResults.length === 0 ? (
                  <Text style={styles.pickerEmpty}>No wines match “{cellarSearch.trim()}”.</Text>
                ) : (
                  <ScrollView style={{ maxHeight: 360 }} keyboardShouldPersistTaps="handled">
                    {cellarResults.map((cw) => (
                      <TouchableOpacity key={cw.id} style={styles.pickerRow} onPress={() => handleSelectCellarWine(cw)} activeOpacity={0.7}>
                        <Text style={styles.pickerWine} numberOfLines={2}>{[cw.producer, cw.wine_name, cw.vintage].filter(Boolean).join(' · ')}</Text>
                        {cw.region ? <Text style={styles.pickerRegion} numberOfLines={1}>{cw.region}</Text> : null}
                      </TouchableOpacity>
                    ))}
                  </ScrollView>
                )}
              </>
            )}
            <TouchableOpacity style={styles.modalCancel} onPress={closeCellarPicker}>
              <Text style={styles.modalCancelText}>Cancel</Text>
            </TouchableOpacity>
          </TouchableOpacity>
        </TouchableOpacity>
      </Modal>
    </>
  );

  // The wine's modals, shared by both steps.
  const wineModals = (
    <>
      {/* Catalog Search — replaces free-text Manual Input. */}
      <WineSearchModal visible={wineSearchOpen} onClose={() => setWineSearchOpen(false)} onSelect={handleSearchSelect} />
      {cellarPickerModal}
      {uploadModal}
    </>
  );

  // Step 1 (Pair tab flow): which wine?
  if (!wineKnown) {
    return (
      <KeyboardAwareScrollView keyboardShouldPersistTaps="handled" style={styles.container} contentContainerStyle={styles.content} bottomOffset={24}>
        <View style={styles.headerBar}>
          <TouchableOpacity onPress={() => router.back()} hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }} style={{ width: 44 }}>
            <Text accessibilityLabel="Back" style={[styles.backTopText, { color: colors.gold, fontSize: 22 }]}>←</Text>
          </TouchableOpacity>
          <Text style={styles.headerTitle}>Choose Your Wine</Text>
          <View style={{ width: 44 }} />
        </View>

        <TouchableOpacity style={styles.askBtn} onPress={() => setAskOpen(true)} activeOpacity={0.8} accessibilityRole="button">
          <Text style={styles.askBtnText}>Voice Command</Text>
        </TouchableOpacity>
        <PairVoiceModal visible={askOpen} onClose={() => setAskOpen(false)} startWith="dishForWine" presetWine={null} />

        <View style={styles.divider} />

        {/* Owner's layout (2026-12-07): white buttons in three groups split by
            separator lines, then View Last Result as a gold underlined link. */}
        <TouchableOpacity style={styles.wineChoiceBtn} onPress={handleScan} activeOpacity={0.8}>
          <Text style={styles.wineChoiceText}>Scan a Label</Text>
        </TouchableOpacity>
        <TouchableOpacity style={styles.wineChoiceBtn} onPress={() => void handleUpload()} activeOpacity={0.8}>
          <Text style={styles.wineChoiceText}>Upload a Label</Text>
        </TouchableOpacity>

        <View style={styles.divider} />

        <TouchableOpacity style={styles.wineChoiceBtn} onPress={() => setCellarPickerOpen(true)} activeOpacity={0.8}>
          <Text style={styles.wineChoiceText}>Select from Your Cellar</Text>
        </TouchableOpacity>

        <View style={styles.divider} />

        <TouchableOpacity style={styles.wineChoiceBtn} onPress={() => setWineSearchOpen(true)} activeOpacity={0.8}>
          <Text style={styles.wineChoiceText}>Search a Wine</Text>
        </TouchableOpacity>

        <TouchableOpacity style={styles.lastResultLink} onPress={handleViewLastResult} hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }}>
          <Text style={styles.lastResultLinkText}>View Last Result</Text>
        </TouchableOpacity>

        {wineModals}
      </KeyboardAwareScrollView>
    );
  }

  const chosenWineLine = wineDetailsConfirmed
    ? [wineDetailsConfirmed.producer, wineDetailsConfirmed.wineName, wineDetailsConfirmed.vintage].filter(Boolean).join(' ')
    : '';

  return (
    <KeyboardAwareScrollView keyboardShouldPersistTaps="handled" style={styles.container} contentContainerStyle={styles.content} bottomOffset={24}>
      {/* Standard header bar (matches Find a Wine Pairing): Back / 20pt
          centred title / spacer, with the blurb beneath at 16pt italic. */}
      <View style={styles.headerBar}>
        <TouchableOpacity onPress={() => router.back()} hitSlop={{ top: 8, bottom: 8, left: 8, right: 8 }} style={{ width: 44 }}>
          <Text accessibilityLabel="Back" style={[styles.backTopText, { color: colors.gold, fontSize: 22 }]}>←</Text>
        </TouchableOpacity>
        <Text style={styles.headerTitle}>Recipe Requirements</Text>
        <View style={{ width: 44 }} />
      </View>

      <TouchableOpacity style={styles.askBtn} onPress={() => setAskOpen(true)} activeOpacity={0.8} accessibilityRole="button">
        <Text style={styles.askBtnText}>Voice Command</Text>
      </TouchableOpacity>
      <PairVoiceModal visible={askOpen} onClose={() => setAskOpen(false)} startWith="dishForWine" presetWine={wineDetailsConfirmed} />

      <View style={styles.divider} />

      {chosenWineLine ? <Text style={styles.chosenWine}>{chosenWineLine}</Text> : null}

      <Text style={styles.label}>Dietary Concerns <Text style={styles.labelHint}>(additional to your settings)</Text></Text>
      <TouchableOpacity style={styles.select} activeOpacity={0.7} onPress={() => setOpenDropdown('dietary')}>
        <Text style={styles.selectValue}>{dietary}</Text>
        <Text style={styles.selectArrow}>▾</Text>
      </TouchableOpacity>
      {dietary === 'Other' ? (
        <TextInput
          style={styles.customInput}
          value={customDietary}
          onChangeText={setCustomDietary}
          placeholder="Type your dietary need"
          placeholderTextColor={colors.textMuted}
          autoCapitalize="sentences"
        />
      ) : null}

      <Text style={styles.label}>Allergies <Text style={styles.labelHint}>(additional to your settings)</Text></Text>
      <TouchableOpacity style={styles.select} activeOpacity={0.7} onPress={() => setOpenDropdown('allergy')}>
        <Text style={styles.selectValue}>{allergy}</Text>
        <Text style={styles.selectArrow}>▾</Text>
      </TouchableOpacity>
      {allergy === 'Other' ? (
        <TextInput
          style={styles.customInput}
          value={customAllergy}
          onChangeText={setCustomAllergy}
          placeholder="Type your allergy"
          placeholderTextColor={colors.textMuted}
          autoCapitalize="sentences"
        />
      ) : null}

      <Text style={styles.label}>Specific Requirements</Text>
      <TextInput
        style={styles.input}
        value={specificConcerns}
        onChangeText={setSpecificConcerns}
        placeholder="e.g. High Protein, Low Calorie, Spring Vibes, No Anchovies"
        placeholderTextColor={colors.textMuted}
        multiline
        numberOfLines={3}
        textAlignVertical="top"
      />

      <Text style={styles.label}>Which Course Are You Planning?</Text>
      <TouchableOpacity style={styles.select} activeOpacity={0.7} onPress={() => setOpenDropdown('course')}>
        <Text style={styles.selectValue}>{course}</Text>
        <Text style={styles.selectArrow}>▾</Text>
      </TouchableOpacity>

      <Text style={styles.label}>How many people are you cooking for?</Text>
      <TouchableOpacity style={styles.select} activeOpacity={0.7} onPress={() => setOpenDropdown('people')}>
        <Text style={styles.selectValue}>{people}</Text>
        <Text style={styles.selectArrow}>▾</Text>
      </TouchableOpacity>

      <Text style={styles.label}>Recipe Difficulty</Text>
      <TouchableOpacity style={styles.select} activeOpacity={0.7} onPress={() => setOpenDropdown('difficulty')}>
        <Text style={styles.selectValue}>{difficulty}</Text>
        <Text style={styles.selectArrow}>▾</Text>
      </TouchableOpacity>

      <Text style={styles.label}>Time Consideration</Text>
      <TouchableOpacity style={styles.select} activeOpacity={0.7} onPress={() => setOpenDropdown('time')}>
        <Text style={styles.selectValue}>{timeDisplay}</Text>
        <Text style={styles.selectArrow}>▾</Text>
      </TouchableOpacity>

      <TouchableOpacity style={[styles.continueButton, loading && styles.buttonDisabled]} onPress={handleContinue} disabled={loading}>
        <Text style={styles.continueButtonText}>{loading ? 'Crafting pairings…' : 'Get Pairings'}</Text>
      </TouchableOpacity>

      <TouchableOpacity style={styles.lastResultBtn} onPress={handleViewLastResult}>
        <Text style={styles.lastResultBtnText}>View Last Result</Text>
      </TouchableOpacity>

      <Modal visible={!!activeDropdown} transparent animationType="fade" onRequestClose={() => setOpenDropdown(null)}>
        <TouchableOpacity style={styles.modalOverlay} activeOpacity={1} onPress={() => setOpenDropdown(null)}>
          <TouchableOpacity activeOpacity={1} style={styles.modalSheet} onPress={() => {}}>
            {activeDropdown && (
              <>
                <Text style={styles.modalTitle}>{activeDropdown.title}</Text>
                <ScrollView style={{ maxHeight: 360 }}>
                  {activeDropdown.options.map((opt) => {
                    const active = activeDropdown.selected === opt.value;
                    return (
                      <TouchableOpacity
                        key={opt.value}
                        style={[styles.modalOption, active && styles.modalOptionActive]}
                        onPress={() => {
                          activeDropdown.onSelect(opt.value);
                          setOpenDropdown(null);
                        }}
                        activeOpacity={0.7}
                      >
                        <View style={{ flex: 1 }}>
                          <Text style={[styles.modalOptionText, active && styles.modalOptionTextActive]}>{opt.label}</Text>
                          {opt.sub ? <Text style={[styles.modalOptionSub, active && styles.modalOptionSubActive]}>{opt.sub}</Text> : null}
                        </View>
                        {active && <Text style={styles.modalOptionCheck}>✓</Text>}
                      </TouchableOpacity>
                    );
                  })}
                </ScrollView>
                <TouchableOpacity style={styles.modalCancel} onPress={() => setOpenDropdown(null)}>
                  <Text style={styles.modalCancelText}>Cancel</Text>
                </TouchableOpacity>
              </>
            )}
          </TouchableOpacity>
        </TouchableOpacity>
      </Modal>

      {wineModals}
    </KeyboardAwareScrollView>
  );
}

const styles = StyleSheet.create({
  askBtn: { alignSelf: 'center', borderWidth: 1, borderColor: colors.gold, borderRadius: 12, paddingHorizontal: spacing.xl, paddingVertical: spacing.sm, marginTop: spacing.sm, marginBottom: spacing.xs },
  askBtnText: { fontFamily: fonts.headingSemibold, fontSize: 16, color: colors.gold },
  container: { flex: 1, backgroundColor: colors.background },
  content: { paddingTop: 76, paddingHorizontal: spacing.xl, paddingBottom: 48 },
  headerBar: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', marginBottom: spacing.sm },
  divider: { height: 1, backgroundColor: colors.border, marginTop: spacing.xs, marginBottom: spacing.md },
  headerTitle: { flex: 1, textAlign: 'center', fontSize: 22, fontFamily: fonts.headingSemibold, color: colors.text, letterSpacing: 0.8 },

  label: { fontSize: 13, fontFamily: fonts.bodySemibold, color: colors.textMuted, marginBottom: 2, letterSpacing: 0.3 },
  // Lower-case parenthetical beside the Dietary/Allergies labels.
  labelHint: { textTransform: 'none', fontFamily: fonts.bodyItalic, fontSize: 11, letterSpacing: 0, color: colors.textMuted },
  input: { borderWidth: 1, borderColor: colors.border, borderRadius: 8, padding: spacing.sm, fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, backgroundColor: colors.surface, minHeight: 56, textAlignVertical: 'top', marginBottom: spacing.md },
  // Free-text box shown when "Other" is picked in the Dietary/Allergies dropdowns.
  customInput: { borderWidth: 1, borderColor: colors.border, borderRadius: 8, paddingHorizontal: spacing.md, paddingVertical: spacing.sm, fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, backgroundColor: colors.surface, marginTop: -spacing.xs, marginBottom: spacing.md },
  select: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', borderWidth: 1, borderColor: colors.border, borderRadius: 8, paddingHorizontal: spacing.md, paddingVertical: 10, backgroundColor: colors.surface, marginBottom: spacing.md },
  selectValue: { fontFamily: fonts.bodySemibold, fontSize: 15, color: colors.text, flex: 1 },
  selectArrow: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.gold, marginLeft: spacing.sm },
  // Primary buttons share the Find Pairing footprint (radius 12, padding sm,
  // full width) so Choose Your Wine / Get Pairings / View Last Result all match.
  continueButton: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, padding: spacing.sm, alignItems: 'center', width: '100%', marginTop: spacing.xs },
  buttonDisabled: { opacity: 0.6 },
  continueButtonText: { color: colors.gold, fontFamily: fonts.headingSemibold, fontSize: 15 },
  // The chosen wine, above the recipe questions.
  chosenWine: { fontFamily: fonts.headingSemibold, fontSize: 17, color: colors.gold, textAlign: 'center', marginBottom: spacing.md },
  // Yellow "View Last Result" bubble — same footprint, gold outline + text.
  lastResultBtn: { borderWidth: 1, borderColor: colors.gold, borderRadius: 12, padding: spacing.sm, alignItems: 'center', width: '100%', marginTop: spacing.sm },
  lastResultBtnText: { color: colors.gold, fontFamily: fonts.headingSemibold, fontSize: 15 },
  // Choose Your Wine step: white outline buttons + gold underlined link.
  wineChoiceBtn: { borderWidth: 1, borderColor: colors.text, borderRadius: 14, paddingVertical: spacing.md, paddingHorizontal: spacing.md, alignItems: 'center', marginBottom: spacing.sm },
  wineChoiceText: { color: colors.text, fontFamily: fonts.headingSemibold, fontSize: 15, textAlign: 'center' },
  lastResultLink: { alignSelf: 'center', marginTop: spacing.md, paddingVertical: spacing.xs },
  lastResultLinkText: { color: colors.gold, fontFamily: fonts.headingSemibold, fontSize: 15, textDecorationLine: 'underline' },
  // Rows inside the "Choose Your Wine" chooser popup.
  chooserOption: { borderWidth: 1, borderColor: colors.gold, borderRadius: 14, paddingVertical: spacing.md, paddingHorizontal: spacing.md, alignItems: 'center', marginBottom: spacing.sm },
  chooserOptionText: { color: colors.gold, fontFamily: fonts.headingSemibold, fontSize: 15, textAlign: 'center' },

  backTopText: { color: colors.gold, fontFamily: fonts.bodyRegular, fontSize: 16 },
  pickerEmpty: { fontFamily: fonts.bodyItalic, fontSize: 15, color: colors.textMuted, textAlign: 'center', lineHeight: 21, paddingVertical: spacing.md },
  pickerRow: { paddingVertical: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border },
  pickerWine: { fontFamily: fonts.bodySemibold, fontSize: 15, color: colors.text },
  pickerRegion: { fontFamily: fonts.bodyRegular, fontSize: 13, color: colors.textMuted, marginTop: 2 },
  modalOverlay: { flex: 1, backgroundColor: 'rgba(0,0,0,0.65)', justifyContent: 'center', alignItems: 'center', paddingHorizontal: spacing.xl },
  modalSheet: { backgroundColor: colors.background, borderRadius: 16, borderWidth: 1, borderColor: colors.border, padding: spacing.lg, width: '100%' },
  modalTitle: { fontFamily: fonts.headingBold, fontSize: 20, color: colors.text, textAlign: 'center', marginBottom: spacing.md },
  // "Select a Wine From Your Cellar" — a proper section header with an underline rule.
  cellarPickerTitle: { fontFamily: fonts.headingSemibold, fontSize: 22, color: colors.text, textAlign: 'center', letterSpacing: 0.8 },
  cellarPickerDivider: { height: 1, backgroundColor: colors.border, marginTop: spacing.sm, marginBottom: spacing.md },
  // Search field between the header and the wine list.
  cellarSearch: { borderWidth: 1, borderColor: colors.border, borderRadius: 10, paddingHorizontal: spacing.md, paddingVertical: 10, fontSize: 15, fontFamily: fonts.bodyRegular, color: colors.text, backgroundColor: colors.surface, marginBottom: spacing.sm },
  modalOption: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingVertical: spacing.md, paddingHorizontal: spacing.sm, borderBottomWidth: 1, borderBottomColor: colors.border },
  modalOptionActive: { backgroundColor: 'rgba(212,176,96,0.10)' },
  modalOptionText: { fontFamily: fonts.bodySemibold, fontSize: 16, color: colors.text },
  modalOptionTextActive: { color: colors.gold },
  modalOptionSub: { fontFamily: fonts.bodyItalic, fontSize: 14, color: colors.textMuted, marginTop: 2 },
  modalOptionSubActive: { color: colors.gold },
  modalOptionCheck: { fontFamily: fonts.bodyBold, fontSize: 18, color: colors.gold, marginLeft: spacing.sm },
  modalCancel: { alignItems: 'center', paddingTop: spacing.md, paddingBottom: 4 },
  modalCancelText: { fontFamily: fonts.bodyRegular, fontSize: 14, color: colors.textMuted },
  uploadOverlay: { flex: 1, backgroundColor: '#000' },
  uploadScrim: { ...StyleSheet.absoluteFillObject, backgroundColor: 'rgba(0,0,0,0.55)' },
  uploadStatus: { ...StyleSheet.absoluteFillObject, justifyContent: 'center', alignItems: 'center', gap: spacing.md, paddingHorizontal: spacing.xl },
  uploadStatusText: { fontFamily: fonts.bodySemibold, fontSize: 18, color: '#FFFFFF', letterSpacing: 0.5, textShadowColor: 'rgba(0,0,0,0.85)', textShadowOffset: { width: 0, height: 1 }, textShadowRadius: 4, textAlign: 'center' },
});
