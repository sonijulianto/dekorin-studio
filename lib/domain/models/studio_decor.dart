import 'package:flutter/painting.dart';

/// Curated analog color filters for photo layers.
enum StudioPhotoFilter {
  normal(keyName: 'normal', label: 'Asli'),
  warm(keyName: 'warm', label: 'Warm'),
  vintage(keyName: 'vintage', label: 'Film'),
  bw(keyName: 'bw', label: 'B&W'),
  moody(keyName: 'moody', label: 'Moody');

  const StudioPhotoFilter({required this.keyName, required this.label});

  final String keyName;
  final String label;

  static StudioPhotoFilter fromKey(String? key) {
    return StudioPhotoFilter.values.firstWhere(
      (f) => f.keyName == key,
      orElse: () => StudioPhotoFilter.normal,
    );
  }

  /// Returns a 4x5 RGBA color matrix, or `null` for [normal].
  List<double>? get matrix => switch (this) {
    StudioPhotoFilter.normal => null,
    StudioPhotoFilter.warm => const [
      1.08, 0.04, 0.0, 0, 10,
      0.02, 1.02, 0.0, 0, 4,
      0.0, 0.0, 0.88, 0, -6,
      0, 0, 0, 1, 0,
    ],
    StudioPhotoFilter.vintage => const [
      0.95, 0.14, 0.05, 0, 12,
      0.06, 0.92, 0.06, 0, 8,
      0.0, 0.10, 0.78, 0, 6,
      0, 0, 0, 1, 0,
    ],
    StudioPhotoFilter.bw => const [
      0.299, 0.587, 0.114, 0, 0,
      0.299, 0.587, 0.114, 0, 0,
      0.299, 0.587, 0.114, 0, 0,
      0, 0, 0, 1, 0,
    ],
    StudioPhotoFilter.moody => const [
      0.92, 0.0, 0.0, 0, -14,
      0.0, 0.92, 0.0, 0, -12,
      0.0, 0.0, 1.04, 0, -6,
      0, 0, 0, 1, 0,
    ],
  };

  ColorFilter? get colorFilter {
    final m = matrix;
    return m != null ? ColorFilter.matrix(m) : null;
  }
}

/// Pure-vector scrapbook stickers and washi tapes (razor sharp at any export DPI).
enum StudioSticker {
  tapeCream(
    keyName: 'tape_cream',
    label: 'Cream Tape',
    colorValue: 0xFFE9E2D0,
    defaultWidth: 108,
    defaultHeight: 28,
  ),
  tapeGold(
    keyName: 'tape_gold',
    label: 'Gold Tape',
    colorValue: 0xFFE6B87D,
    defaultWidth: 108,
    defaultHeight: 28,
  ),
  tapeSage(
    keyName: 'tape_sage',
    label: 'Sage Tape',
    colorValue: 0xFFC5D0C7,
    defaultWidth: 108,
    defaultHeight: 28,
  ),
  tapeBlush(
    keyName: 'tape_blush',
    label: 'Blush Tape',
    colorValue: 0xFFE6CFD2,
    defaultWidth: 108,
    defaultHeight: 28,
  ),
  tapeDark(
    keyName: 'tape_dark',
    label: 'Dark Tape',
    colorValue: 0xFF2E3036,
    defaultWidth: 108,
    defaultHeight: 28,
  ),
  sparkle(
    keyName: 'sparkle',
    label: 'Sparkle',
    colorValue: 0xFFE6B87D,
    defaultWidth: 64,
    defaultHeight: 64,
  ),
  heart(
    keyName: 'heart',
    label: 'Heart',
    colorValue: 0xFFD97C86,
    defaultWidth: 64,
    defaultHeight: 60,
  ),
  sunburst(
    keyName: 'sunburst',
    label: 'Starburst',
    colorValue: 0xFFB86B4B,
    defaultWidth: 72,
    defaultHeight: 72,
  ),
  arrowRight(
    keyName: 'arrow_right',
    label: 'Arrow',
    colorValue: 0xFF3E3E42,
    defaultWidth: 96,
    defaultHeight: 40,
  ),
  stamp2026(
    keyName: 'stamp_2026',
    label: 'Stamp 2026',
    colorValue: 0xFF3F5447,
    defaultWidth: 82,
    defaultHeight: 82,
  );

  const StudioSticker({
    required this.keyName,
    required this.label,
    required this.colorValue,
    required this.defaultWidth,
    required this.defaultHeight,
  });

  final String keyName;
  final String label;
  final int colorValue;
  final double defaultWidth;
  final double defaultHeight;

  bool get isTape => keyName.startsWith('tape_');

  static StudioSticker fromKey(String? key) {
    return StudioSticker.values.firstWhere(
      (s) => s.keyName == key,
      orElse: () => StudioSticker.tapeCream,
    );
  }
}
