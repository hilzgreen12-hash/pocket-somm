import { useEffect, useRef, useState } from 'react';
import { View, Image, StyleSheet } from 'react-native';
import { share } from '../constants/theme';

// The photo on a share card, ALWAYS shown whole (owner, 2026-12-24: a lineup
// shot was cut off mid-label). The frame takes the photo's own shape, fitted
// inside maxWidth × maxHeight, so nothing is ever cropped — a tall photo is
// narrower, a wide one is shorter. `onReady` fires once the photo has loaded
// AND the frame has re-laid out at its real shape, so the snapshot never
// catches the placeholder size.

interface Props {
  uri: string;
  maxWidth: number;
  maxHeight: number;
  onReady?: () => void;
  marginTop?: number;
  marginBottom?: number;
}

export function ShareCardPhoto({ uri, maxWidth, maxHeight, onReady, marginTop, marginBottom }: Props) {
  // width / height of the photo; a 4:3 placeholder until it loads.
  const [aspect, setAspect] = useState<number | null>(null);
  const fired = useRef(false);
  const ratio = aspect ?? 4 / 3;
  let w = maxWidth;
  let h = w / ratio;
  if (h > maxHeight) { h = maxHeight; w = h * ratio; }

  function ready() {
    if (fired.current) return;
    fired.current = true;
    onReady?.();
  }

  // Once the real shape is known, give it a couple of frames to lay out
  // before signalling it's safe to capture.
  useEffect(() => {
    if (aspect == null) return;
    let a = 0, b = 0;
    a = requestAnimationFrame(() => { b = requestAnimationFrame(ready); });
    return () => { cancelAnimationFrame(a); cancelAnimationFrame(b); };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [aspect]);

  return (
    <View
      style={[styles.frame, { width: Math.round(w), height: Math.round(h), marginTop, marginBottom }]}
    >
      <Image
        source={{ uri }}
        style={styles.photo}
        resizeMode="contain"
        onLoad={(e) => {
          const s = e.nativeEvent?.source;
          if (s?.width && s?.height) setAspect(s.width / s.height);
          else ready();
        }}
        onError={ready}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  frame: {
    alignSelf: 'center',
    borderRadius: 22,
    borderWidth: 2,
    borderColor: share.brand,
    overflow: 'hidden',
    backgroundColor: share.bg,
  },
  photo: { width: '100%', height: '100%' },
});
