import 'package:flutter/painting.dart';

/// Supported layer content types on the seamless canvas.
enum CanvasLayerType { photo, text, sticker }

/// Immutable domain model for a photo or text layer placed on the seamless canvas.
class CanvasLayer {
  const CanvasLayer({
    required this.id,
    required this.label,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.type = CanvasLayerType.photo,
    this.imagePath = '',
    this.text = '',
    this.fontSize = 32.0,
    this.fontFamily = 'sans',
    this.textColorValue = 0xFF1A1B1E,
    this.isBold = true,
    this.isItalic = false,
    this.textAlign = TextAlign.center,
    this.textBackgroundValue,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.opacity = 1.0,
    this.hasFrame = false,
    this.frameColorValue = 0xFFFCFBF7,
    this.framePadding = 8.0,
    this.cornerRadius = 0.0,
    this.filterKey = 'normal',
    this.stickerKey = 'tape_cream',
    this.isLocked = false,
    this.isHidden = false,
  });

  static const double minScale = 0.15;
  static const double maxScale = 6.0;
  static const double minFontSize = 14.0;
  static const double maxFontSize = 84.0;

  final String id;
  final CanvasLayerType type;
  final String label;

  /// Local image path when [type] is [CanvasLayerType.photo].
  final String imagePath;

  /// Text content and styling when [type] is [CanvasLayerType.text].
  final String text;
  final double fontSize;
  final String fontFamily;
  final int textColorValue;
  final bool isBold;
  final bool isItalic;
  final TextAlign textAlign;
  final int? textBackgroundValue;

  /// Center X coordinate in seamless canvas logical space.
  final double x;

  /// Center Y coordinate in seamless canvas logical space.
  final double y;

  /// Unscaled logical width.
  final double width;

  /// Unscaled logical height.
  final double height;

  final double scale;
  final double rotation;
  final double opacity;

  /// Optional Polaroid-style border frame around photo layers.
  final bool hasFrame;
  final int frameColorValue;
  final double framePadding;

  /// Rounded corner radius for photo layers.
  final double cornerRadius;

  /// Tone filter key matching [StudioPhotoFilter.keyName].
  final String filterKey;

  /// Sticker preset key matching [StudioSticker.keyName].
  final String stickerKey;

  /// When true, the layer ignores touch/drag gestures on the canvas.
  final bool isLocked;

  /// When true, the layer is hidden from both canvas preview and HD export.
  final bool isHidden;

  bool get isText => type == CanvasLayerType.text;
  bool get isPhoto => type == CanvasLayerType.photo;
  bool get isSticker => type == CanvasLayerType.sticker;
  bool get isPlaceholder => isPhoto && imagePath.isEmpty;
  bool get isAssetImage => isPhoto && imagePath.startsWith('asset:');
  String get assetPath => isAssetImage ? imagePath.substring(6) : imagePath;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'label': label,
      'imagePath': imagePath,
      'text': text,
      'fontSize': fontSize,
      'fontFamily': fontFamily,
      'textColorValue': textColorValue,
      'isBold': isBold,
      'isItalic': isItalic,
      'textAlign': textAlign.name,
      'textBackgroundValue': textBackgroundValue,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'scale': scale,
      'rotation': rotation,
      'opacity': opacity,
      'hasFrame': hasFrame,
      'frameColorValue': frameColorValue,
      'framePadding': framePadding,
      'cornerRadius': cornerRadius,
      'filterKey': filterKey,
      'stickerKey': stickerKey,
      'isLocked': isLocked,
      'isHidden': isHidden,
    };
  }

  factory CanvasLayer.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String?;
    final type = CanvasLayerType.values.firstWhere(
      (e) => e.name == typeName,
      orElse: () => CanvasLayerType.photo,
    );

    final alignName = json['textAlign'] as String?;
    final textAlign = TextAlign.values.firstWhere(
      (e) => e.name == alignName,
      orElse: () => TextAlign.center,
    );

    return CanvasLayer(
      id: json['id'] as String? ?? '',
      type: type,
      label: json['label'] as String? ?? 'Layer',
      imagePath: json['imagePath'] as String? ?? '',
      text: json['text'] as String? ?? '',
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 32.0,
      fontFamily: json['fontFamily'] as String? ?? 'sans',
      textColorValue: json['textColorValue'] as int? ?? 0xFF1A1B1E,
      isBold: json['isBold'] as bool? ?? true,
      isItalic: json['isItalic'] as bool? ?? false,
      textAlign: textAlign,
      textBackgroundValue: json['textBackgroundValue'] as int?,
      x: (json['x'] as num?)?.toDouble() ?? 0.0,
      y: (json['y'] as num?)?.toDouble() ?? 0.0,
      width: (json['width'] as num?)?.toDouble() ?? 200.0,
      height: (json['height'] as num?)?.toDouble() ?? 200.0,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      hasFrame: json['hasFrame'] as bool? ?? false,
      frameColorValue: json['frameColorValue'] as int? ?? 0xFFFCFBF7,
      framePadding: (json['framePadding'] as num?)?.toDouble() ?? 8.0,
      cornerRadius: (json['cornerRadius'] as num?)?.toDouble() ?? 0.0,
      filterKey: json['filterKey'] as String? ?? 'normal',
      stickerKey: json['stickerKey'] as String? ?? 'tape_cream',
      isLocked: json['isLocked'] as bool? ?? false,
      isHidden: json['isHidden'] as bool? ?? false,
    );
  }

  CanvasLayer copyWith({
    String? id,
    CanvasLayerType? type,
    String? label,
    String? imagePath,
    String? text,
    double? fontSize,
    String? fontFamily,
    int? textColorValue,
    bool? isBold,
    bool? isItalic,
    TextAlign? textAlign,
    int? textBackgroundValue,
    bool clearTextBackground = false,
    double? x,
    double? y,
    double? width,
    double? height,
    double? scale,
    double? rotation,
    double? opacity,
    bool? hasFrame,
    int? frameColorValue,
    double? framePadding,
    double? cornerRadius,
    String? filterKey,
    String? stickerKey,
    bool? isLocked,
    bool? isHidden,
  }) {
    return CanvasLayer(
      id: id ?? this.id,
      type: type ?? this.type,
      label: label ?? this.label,
      imagePath: imagePath ?? this.imagePath,
      text: text ?? this.text,
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      textColorValue: textColorValue ?? this.textColorValue,
      isBold: isBold ?? this.isBold,
      isItalic: isItalic ?? this.isItalic,
      textAlign: textAlign ?? this.textAlign,
      textBackgroundValue: clearTextBackground
          ? null
          : (textBackgroundValue ?? this.textBackgroundValue),
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      hasFrame: hasFrame ?? this.hasFrame,
      frameColorValue: frameColorValue ?? this.frameColorValue,
      framePadding: framePadding ?? this.framePadding,
      cornerRadius: cornerRadius ?? this.cornerRadius,
      filterKey: filterKey ?? this.filterKey,
      stickerKey: stickerKey ?? this.stickerKey,
      isLocked: isLocked ?? this.isLocked,
      isHidden: isHidden ?? this.isHidden,
    );
  }
}
