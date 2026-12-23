import 'package:material_ui/material_ui.dart';

/// Ultra-dark minimalist studio design tokens inspired by SCRL.
abstract final class StudioTheme {
  static const Color workspaceBg = Color(0xFF060607);
  static const Color panelBg = Color(0xFF141518);
  static const Color pillBg = Color(0xE61C1D22);
  static const Color surfaceBg = Color(0xFF22242A);
  static const Color border = Color(0xFF34363E);
  static const Color pillBorder = Color(0x40FFFFFF);
  static const Color textPrimary = Color(0xFFF6F6F7);
  static const Color textSecondary = Color(0xFF9EA0AA);
  static const Color accent = Color(0xFFE6B87D);
  static const Color accentSoft = Color(0x2EE6B87D);
  static const Color guideLine = Color(0xFF7B8190);

  static ThemeData dark() {
    final colorScheme = ColorScheme.dark(
      primary: accent,
      onPrimary: const Color(0xFF181410),
      surface: panelBg,
      onSurface: textPrimary,
      surfaceContainerHighest: surfaceBg,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: workspaceBg,
      colorScheme: colorScheme,
      dividerColor: border,
      appBarTheme: const AppBarTheme(
        backgroundColor: workspaceBg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: panelBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
      ),
    );
  }
}
