import 'canvas_aspect_ratio.dart';
import 'canvas_layer.dart';

/// Curated linear gradient background presets spanning the whole seamless carousel.
enum StudioBackgroundGradient {
  none(keyName: 'none', label: 'Solid', startColor: 0x00000000, endColor: 0x00000000),
  sunsetPeach(
    keyName: 'sunset_peach',
    label: 'Sunset',
    startColor: 0xFFFBE7D8,
    endColor: 0xFFF2C8C2,
  ),
  matchaMist(
    keyName: 'matcha_mist',
    label: 'Matcha',
    startColor: 0xFFE8EFE7,
    endColor: 0xFFCFE0D2,
  ),
  lavenderSky(
    keyName: 'lavender_sky',
    label: 'Sky',
    startColor: 0xFFE9EFFA,
    endColor: 0xFFE7DFF2,
  ),
  warmPaper(
    keyName: 'warm_paper',
    label: 'Cream',
    startColor: 0xFFFAF7F2,
    endColor: 0xFFEBE2D3,
  ),
  midnightDusk(
    keyName: 'midnight_dusk',
    label: 'Dusk',
    startColor: 0xFF1A1E29,
    endColor: 0xFF2B2435,
  ),
  espressoVelvet(
    keyName: 'espresso_velvet',
    label: 'Coffee',
    startColor: 0xFF2C221D,
    endColor: 0xFF4A382E,
  );

  const StudioBackgroundGradient({
    required this.keyName,
    required this.label,
    required this.startColor,
    required this.endColor,
  });

  final String keyName;
  final String label;
  final int startColor;
  final int endColor;

  static StudioBackgroundGradient fromKey(String? key) {
    return StudioBackgroundGradient.values.firstWhere(
      (g) => g.keyName == key,
      orElse: () => StudioBackgroundGradient.none,
    );
  }
}

/// Seamless procedural background patterns drawn cleanly on canvas and HD export.
enum StudioBackgroundPattern {
  none(keyName: 'none', label: 'Polos', baseColor: 0x00000000),
  tartanBurgundy(
    keyName: 'tartan_burgundy',
    label: 'Tartan',
    baseColor: 0xFF4A1922,
  ),
  ginghamSage(
    keyName: 'gingham_sage',
    label: 'Gingham',
    baseColor: 0xFFE6ECE4,
  ),
  paperGrid(
    keyName: 'paper_grid',
    label: 'Grid',
    baseColor: 0xFFF5F1EB,
  ),
  linenStripes(
    keyName: 'linen_stripes',
    label: 'Stripes',
    baseColor: 0xFFEFE8DC,
  ),
  polkaBlush(
    keyName: 'polka_blush',
    label: 'Polka',
    baseColor: 0xFFF6EAEC,
  );

  const StudioBackgroundPattern({
    required this.keyName,
    required this.label,
    required this.baseColor,
  });

  final String keyName;
  final String label;
  final int baseColor;

  static StudioBackgroundPattern fromKey(String? key) {
    return StudioBackgroundPattern.values.firstWhere(
      (p) => p.keyName == key,
      orElse: () => StudioBackgroundPattern.none,
    );
  }
}

/// Immutable domain model representing a seamless multi-slide carousel project.
class CarouselProject {
  const CarouselProject({
    required this.id,
    required this.title,
    required this.aspectRatio,
    required this.slideCount,
    required this.backgroundColorValue,
    this.backgroundGradientKey = 'none',
    this.backgroundPatternKey = 'none',
    this.layers = const [],
  });

  static const int minSlides = 1;
  static const int maxSlides = 10;

  final String id;
  final String title;
  final CanvasAspectRatio aspectRatio;
  final int slideCount;
  final int backgroundColorValue;

  /// Optional gradient preset key matching [StudioBackgroundGradient.keyName].
  final String backgroundGradientKey;

  /// Optional seamless pattern preset key matching [StudioBackgroundPattern.keyName].
  final String backgroundPatternKey;

  /// Ordered bottom-to-top (index 0 is backmost, last is frontmost).
  final List<CanvasLayer> layers;

  StudioBackgroundGradient get backgroundGradient =>
      StudioBackgroundGradient.fromKey(backgroundGradientKey);

  StudioBackgroundPattern get backgroundPattern =>
      StudioBackgroundPattern.fromKey(backgroundPatternKey);

  double get totalCanvasWidth => aspectRatio.canvasWidth * slideCount;
  double get totalCanvasHeight => aspectRatio.canvasHeight;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'aspectRatio': aspectRatio.name,
      'slideCount': slideCount,
      'backgroundColorValue': backgroundColorValue,
      'backgroundGradientKey': backgroundGradientKey,
      'backgroundPatternKey': backgroundPatternKey,
      'layers': layers.map((layer) => layer.toJson()).toList(),
    };
  }

  factory CarouselProject.fromJson(Map<String, dynamic> json) {
    final ratioName = json['aspectRatio'] as String?;
    final aspectRatio = CanvasAspectRatio.values.firstWhere(
      (r) => r.name == ratioName,
      orElse: () => CanvasAspectRatio.portrait4x5,
    );

    final rawLayers = json['layers'] as List<dynamic>? ?? const [];
    final layers = rawLayers
        .whereType<Map<String, dynamic>>()
        .map(CanvasLayer.fromJson)
        .toList();

    final rawSlideCount = json['slideCount'] as int? ?? 4;
    final slideCount = rawSlideCount.clamp(minSlides, maxSlides);

    return CarouselProject(
      id: json['id'] as String? ?? 'draft-1',
      title: json['title'] as String? ?? 'Untitled Carousel',
      aspectRatio: aspectRatio,
      slideCount: slideCount,
      backgroundColorValue: json['backgroundColorValue'] as int? ?? 0xFFF7F4EF,
      backgroundGradientKey: json['backgroundGradientKey'] as String? ?? 'none',
      backgroundPatternKey: json['backgroundPatternKey'] as String? ?? 'none',
      layers: layers,
    );
  }

  CarouselProject copyWith({
    String? id,
    String? title,
    CanvasAspectRatio? aspectRatio,
    int? slideCount,
    int? backgroundColorValue,
    String? backgroundGradientKey,
    String? backgroundPatternKey,
    List<CanvasLayer>? layers,
  }) {
    return CarouselProject(
      id: id ?? this.id,
      title: title ?? this.title,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      slideCount: slideCount ?? this.slideCount,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      backgroundGradientKey:
          backgroundGradientKey ?? this.backgroundGradientKey,
      backgroundPatternKey: backgroundPatternKey ?? this.backgroundPatternKey,
      layers: layers ?? this.layers,
    );
  }
}
