import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

/// Curated typography presets for Dekorin Studio text layers.
enum StudioFont {
  sans(keyName: 'sans', label: 'Modern'),
  serif(keyName: 'serif', label: 'Editorial'),
  script(keyName: 'script', label: 'Hand'),
  cursive(keyName: 'cursive', label: 'Journal'),
  display(keyName: 'display', label: 'Poster'),
  mono(keyName: 'mono', label: 'Mono');

  const StudioFont({required this.keyName, required this.label});

  final String keyName;
  final String label;

  static StudioFont fromKey(String? key) {
    return StudioFont.values.firstWhere(
      (font) => font.keyName == key,
      orElse: () => StudioFont.sans,
    );
  }

  /// Resolves a [TextStyle] configured with this font preset.
  TextStyle resolveStyle({
    required double fontSize,
    required Color color,
    required bool isBold,
    required bool isItalic,
    double height = 1.15,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      height: height,
      fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
      fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
      color: color,
    );

    return switch (this) {
      StudioFont.sans => GoogleFonts.dmSans(textStyle: base),
      StudioFont.serif => GoogleFonts.playfairDisplay(textStyle: base),
      StudioFont.script => GoogleFonts.caveat(textStyle: base),
      StudioFont.cursive => GoogleFonts.homemadeApple(textStyle: base),
      StudioFont.display => GoogleFonts.bebasNeue(textStyle: base),
      StudioFont.mono => GoogleFonts.spaceMono(textStyle: base),
    };
  }
}
