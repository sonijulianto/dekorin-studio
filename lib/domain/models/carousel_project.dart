import 'canvas_aspect_ratio.dart';
import 'canvas_layer.dart';

/// Immutable domain model representing a seamless multi-slide carousel project.
class CarouselProject {
  const CarouselProject({
    required this.id,
    required this.title,
    required this.aspectRatio,
    required this.slideCount,
    required this.backgroundColorValue,
    this.layers = const [],
  });

  static const int minSlides = 1;
  static const int maxSlides = 10;

  final String id;
  final String title;
  final CanvasAspectRatio aspectRatio;
  final int slideCount;
  final int backgroundColorValue;

  /// Ordered bottom-to-top (index 0 is backmost, last is frontmost).
  final List<CanvasLayer> layers;

  double get totalCanvasWidth => aspectRatio.canvasWidth * slideCount;
  double get totalCanvasHeight => aspectRatio.canvasHeight;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'aspectRatio': aspectRatio.name,
      'slideCount': slideCount,
      'backgroundColorValue': backgroundColorValue,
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
      layers: layers,
    );
  }

  CarouselProject copyWith({
    String? id,
    String? title,
    CanvasAspectRatio? aspectRatio,
    int? slideCount,
    int? backgroundColorValue,
    List<CanvasLayer>? layers,
  }) {
    return CarouselProject(
      id: id ?? this.id,
      title: title ?? this.title,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      slideCount: slideCount ?? this.slideCount,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      layers: layers ?? this.layers,
    );
  }
}
