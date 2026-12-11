import { useCallback, useRef, useState } from 'react';
import { View, Text, ActivityIndicator, StyleSheet, Dimensions } from 'react-native';
import { Image as ExpoImage } from 'expo-image';
import { showAlert } from '../../src/components/AppAlert';
import { ensureConnectionForUpload } from '../../src/utils/connectionGuard';
import { router, useFocusEffect, useLocalSearchParams } from 'expo-router';
import { useScanStore } from '../../src/stores/scanStore';
import { CameraView, useCameraPermissions } from 'expo-camera';
import * as ImageManipulator from 'expo-image-manipulator';
import * as Haptics from 'expo-haptics';
import { useLabelStore } from '../../src/stores/labelStore';
import { CameraOverlay, type FrameRect } from '../../src/components/scan/CameraOverlay';
import { PermissionScreen } from '../../src/components/scan/PermissionScreen';
import { prepareImageBase64 } from '../../src/api/label';
import { scanLabel } from '../../src/api/label';
import { usePreferences } from '../../src/hooks/usePreferences';
import { colors, spacing } from '../../src/constants/theme';
import { fonts } from '../../src/constants/fonts';
import type { WineDetailsComplete } from '../../src/types/wine';
import { classifyLabelRead, alertBadLabelPhoto, alertLabelFailure, askReadAsList } from '../../src/services/labelRead';

export default function LabelCameraScreen() {
  const { context, backTo } = useLocalSearchParams<{ context?: string; backTo?: string }>();
  // Forward any context (reviews / lineup / …) + an optional backTo (where the
  // intel screen's Back should land, e.g. the Label Library) to downstream label
  // screens so the back button + post-save routing know where to land.
  // context and backTo are forwarded independently (backTo without a context
  // still lands Back in the right place). `withQuery` adds any extra params so
  // the URL stays valid whether or not either is present.
  const forwardParams = [
    context ? `context=${context}` : null,
    backTo ? `backTo=${encodeURIComponent(backTo)}` : null,
  ].filter(Boolean) as string[];
  const withQuery = (path: string, ...extra: string[]) => {
    const all = [...forwardParams, ...extra];
    return all.length ? `${path}?${all.join('&')}` : path;
  };
  const [permission, requestPermission] = useCameraPermissions();
  const cameraRef = useRef<CameraView>(null);
  // Set from the first tap until the read finishes: a quick double tap on the
  // shutter used to start two paid label reads.
  const capturingRef = useRef(false);
  const [frameRect, setFrameRect] = useState<FrameRect | null>(null);
  const [previewUri, setPreviewUri] = useState<string | null>(null);
  // Overlay caption while the still is on screen: OCR first, then (intel flow)
  // the wine-intel lookup, so the user sees why the wait continues.
  const [status, setStatus] = useState('Reading the label…');
  const { setImage, setWineDetails, setWineDetailsConfirmed, setIntelligence } = useLabelStore();
  const { preferences } = usePreferences();

  // Drop the still-photo preview when the screen regains focus (e.g. user
  // navigated back from /label/confirm) so the live camera comes back.
  useFocusEffect(useCallback(() => { setPreviewUri(null); }, []));

  if (!permission) return <View style={styles.container} />;
  if (!permission.granted) return <PermissionScreen onRequest={requestPermission} />;

  // Outside Wine Intel (adding to the cellar, a review…), a failed read can fall
  // back to typing the wine in — on a blank form, without the photo that
  // couldn't be read. Wine Intel just retakes the photo.
  const enterManually = context === 'intel'
    ? undefined
    : { text: 'Enter Manually', onPress: () => router.replace(withQuery('/label/confirm', 'manual=1')) };

  async function handleCapture() {
    if (capturingRef.current) return;
    capturingRef.current = true;
    try { await captureAndRead(); } finally { capturingRef.current = false; }
  }

  async function captureAndRead() {
    if (!cameraRef.current || previewUri) return;
    setStatus('Reading the label…'); // reset in case the screen is reused
    try {
    await Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);

    const photo = await cameraRef.current.takePictureAsync({ base64: false, quality: 1 });
    if (!photo?.uri) return;

    // Show the captured photo immediately so the user gets visual feedback
    // that the shot worked — keep it on screen while the OCR call runs.
    setPreviewUri(photo.uri);

    let uri = photo.uri;

    if (frameRect) {
      const normalised = await ImageManipulator.manipulateAsync(uri, [], {
        compress: 1, format: ImageManipulator.SaveFormat.JPEG,
      });
      const { width: screenW, height: screenH } = Dimensions.get('window');
      const { width: photoW, height: photoH } = normalised;
      const screenRatio = screenH / screenW;
      const photoRatio = photoH / photoW;

      let cropX, cropY, cropW, cropH;
      if (photoRatio >= screenRatio) {
        const scale = photoW / screenW;
        const yOffset = (photoH - screenH * scale) / 2;
        cropX = frameRect.x * scale; cropY = frameRect.y * scale + yOffset;
        cropW = frameRect.width * scale; cropH = frameRect.height * scale;
      } else {
        const scale = photoH / screenH;
        const xOffset = (photoW - screenW * scale) / 2;
        cropX = frameRect.x * scale + xOffset; cropY = frameRect.y * scale;
        cropW = frameRect.width * scale; cropH = frameRect.height * scale;
      }

      const safeX = Math.max(0, Math.min(Math.round(cropX), photoW - 2));
      const safeY = Math.max(0, Math.min(Math.round(cropY), photoH - 2));
      const safeW = Math.min(Math.round(cropW), photoW - safeX);
      const safeH = Math.min(Math.round(cropH), photoH - safeY);

      if (safeW > 10 && safeH > 10) {
        const cropped = await ImageManipulator.manipulateAsync(
          normalised.uri,
          [{ crop: { originX: safeX, originY: safeY, width: safeW, height: safeH } }],
          { compress: 1, format: ImageManipulator.SaveFormat.JPEG }
        );
        uri = cropped.uri;
      }
    }

    try {
      if (!(await ensureConnectionForUpload())) { setPreviewUri(null); return; }
      const base64 = await prepareImageBase64(uri);
      setImage(uri, base64);
      const details = await scanLabel(base64);
      const kind = classifyLabelRead(details);
      // Photographed a wine LIST with the label camera: offer the list scan.
      if (kind === 'list' && (await askReadAsList())) {
        useScanStore.getState().setImage(uri, 'camera');
        router.replace('/scan/wine-list?shared=1' as any);
        return;
      }
      // Not a label, or nothing readable: say so and let the user retake it
      // (or, outside Wine Intel, type the wine in).
      if (kind === 'not-wine' || kind === 'unreadable') {
        setPreviewUri(null);
        alertBadLabelPhoto(kind, enterManually);
        return;
      }
      setWineDetails(details);
      // Scan Wine Label (intel) skips the confirm-details step entirely: go
      // straight from the read to the Wine Intel card. The user corrects a
      // misread with "Scan Again" (top-right on the intel screen) instead.
      if (context === 'intel') {
        await runIntel(details);
      } else {
        router.replace(withQuery('/label/confirm'));
      }
    } catch (err) {
      // Server or connection trouble — say which, and stay on the camera.
      setPreviewUri(null);
      alertLabelFailure(err, enterManually);
    }
    } catch (err) {
      console.error('[LabelCamera] Capture failed:', err);
      setPreviewUri(null);
      showAlert({ title: 'Camera error', body: 'Could not capture the photo. Please try again.' });
    }
  }

  // Intel flow only: generate the Wine Intel here (no confirm page) and land on
  // the results card. The captured photo is already the label thumbnail, so no
  // auto-label fetch is needed. On any failure, fall back to the confirm screen
  // so a bad read isn't a dead-end.
  async function runIntel(details: Awaited<ReturnType<typeof scanLabel>>) {
    const confirmed: WineDetailsComplete = {
      producer: (details.producer ?? '').trim(),
      region: (details.region ?? '').trim(),
      wineName: (details.wineName ?? '').trim() || null,
      vintage: (details.vintage ?? '').trim(),
      style: (details.style ?? '').trim() || null,
      grape: (details.grape ?? '').trim() || null,
      bottleSizeMl: details.bottleSizeMl ?? null,
      quantity: details.quantity ?? 1,
    };
    setWineDetailsConfirmed(confirmed);
    // Straight to the card, built on the results screen (instant shell +
    // swirls). A wine Wine-Searcher doesn't list by this name is NOT sent to a
    // confirm step any more — plenty of real wines are listed under another
    // spelling, and the detour lost people. The card's own checks (Wine-Searcher,
    // Vinster's knowledge, then a web check) still stop a wine that doesn't
    // exist. The captured photo is already the header image; it's a tile scan,
    // so it records to Recent Scans (no noRecent).
    setIntelligence(null);
    router.replace(withQuery('/label/results', 'fresh=1', 'gen=1'));
  }

  if (previewUri) {
    return (
      <View style={styles.container}>
        {/* expo-image applies the photo's EXIF orientation; React Native's Image
            showed some Android captures sideways (owner, 2026-12-11). */}
        <ExpoImage source={{ uri: previewUri }} style={StyleSheet.absoluteFill} contentFit="cover" />
        <View style={styles.processingOverlay}>
          <ActivityIndicator size="large" color={colors.gold} />
          <Text style={styles.processingText}>{status}</Text>
        </View>
      </View>
    );
  }

  return (
    <View style={styles.container}>
      <CameraView
        ref={cameraRef}
        style={StyleSheet.absoluteFill}
        facing="back"
        autofocus="on"
        focusable
      />
      <CameraOverlay onCapture={handleCapture} onFrameLayout={setFrameRect} hint="Frame the bottle's label within the guides" />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#000' },
  processingOverlay: {
    position: 'absolute',
    bottom: 80,
    left: 0,
    right: 0,
    alignItems: 'center',
    gap: spacing.sm,
    paddingHorizontal: spacing.xl,
    paddingVertical: spacing.lg,
  },
  // Camera overlay processing status text — body note.
  processingText: {
    fontFamily: fonts.bodySemibold,
    fontSize: 18,
    color: '#FFFFFF',
    letterSpacing: 0.5,
    textShadowColor: 'rgba(0,0,0,0.85)',
    textShadowOffset: { width: 0, height: 1 },
    textShadowRadius: 4,
  },
});
