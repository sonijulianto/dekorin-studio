/// Supported aspect ratios for Dekorin Studio carousel slides.
enum CanvasAspectRatio {
  portrait4x5(
    label: '4:5',
    subtitle: 'Portrait IG',
    exportWidth: 1080,
    exportHeight: 1350,
  ),
  square1x1(
    label: '1:1',
    subtitle: 'Square IG',
    exportWidth: 1080,
    exportHeight: 1080,
  ),
  story9x16(
    label: '9:16',
    subtitle: 'Story / Reels',
    exportWidth: 1080,
    exportHeight: 1920,
  );

  const CanvasAspectRatio({
    required this.label,
    required this.subtitle,
    required this.exportWidth,
    required this.exportHeight,
  });

  final String label;
  final String subtitle;
  final int exportWidth;
  final int exportHeight;

  double get ratio => exportWidth / exportHeight;

  /// Logical height of a single slide on the editor canvas.
  double get canvasHeight => 420.0;

  /// Logical width of a single slide calculated from [canvasHeight] and [ratio].
  double get canvasWidth => canvasHeight * ratio;
}
