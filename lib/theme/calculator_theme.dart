import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for the calculator UI, supporting both dark and light modes.
@immutable
class CalculatorPalette extends ThemeExtension<CalculatorPalette> {
  const CalculatorPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceBorder,
    required this.displaySurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.numberKey,
    required this.numberKeyText,
    required this.actionKey,
    required this.actionKeyText,
    required this.operatorKey,
    required this.operatorKeyText,
    required this.scientificKey,
    required this.scientificKeyText,
    required this.equalsKey,
    required this.equalsKeyText,
    required this.accent,
    required this.error,
    required this.chipActive,
    required this.chipActiveText,
    required this.divider,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceBorder;
  final Color displaySurface;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color numberKey;
  final Color numberKeyText;
  final Color actionKey;
  final Color actionKeyText;
  final Color operatorKey;
  final Color operatorKeyText;
  final Color scientificKey;
  final Color scientificKeyText;
  final Color equalsKey;
  final Color equalsKeyText;
  final Color accent;
  final Color error;
  final Color chipActive;
  final Color chipActiveText;
  final Color divider;

  static const CalculatorPalette dark = CalculatorPalette(
    canvas: Color(0xFF0E1013),
    surface: Color(0xFF16191F),
    surfaceBorder: Color(0xFF262B34),
    displaySurface: Color(0xFF12151A),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF9AA3B2),
    textMuted: Color(0xFF636B78),
    numberKey: Color(0xFF21252D),
    numberKeyText: Color(0xFFF3F4F6),
    actionKey: Color(0xFF2E3440),
    actionKeyText: Color(0xFFE5E9F0),
    operatorKey: Color(0xFF2A231B),
    operatorKeyText: Color(0xFFFF9F43),
    scientificKey: Color(0xFF1A1E25),
    scientificKeyText: Color(0xFFBAC3D1),
    equalsKey: Color(0xFFF97316),
    equalsKeyText: Color(0xFFFFFFFF),
    accent: Color(0xFFFF9F43),
    error: Color(0xFFFF6B6B),
    chipActive: Color(0x33F97316),
    chipActiveText: Color(0xFFFFB36B),
    divider: Color(0xFF252A33),
  );

  static const CalculatorPalette light = CalculatorPalette(
    canvas: Color(0xFFECEEF2),
    surface: Color(0xFFFFFFFF),
    surfaceBorder: Color(0xFFDDE1E8),
    displaySurface: Color(0xFFF6F7F9),
    textPrimary: Color(0xFF15181E),
    textSecondary: Color(0xFF5A6373),
    textMuted: Color(0xFF8C95A6),
    numberKey: Color(0xFFF2F4F7),
    numberKeyText: Color(0xFF15181E),
    actionKey: Color(0xFFE2E6ED),
    actionKeyText: Color(0xFF222834),
    operatorKey: Color(0xFFFFEFE3),
    operatorKeyText: Color(0xFFD95B00),
    scientificKey: Color(0xFFEBEEF3),
    scientificKeyText: Color(0xFF3E4654),
    equalsKey: Color(0xFFEA580C),
    equalsKeyText: Color(0xFFFFFFFF),
    accent: Color(0xFFEA580C),
    error: Color(0xFFDC2626),
    chipActive: Color(0x1FEA580C),
    chipActiveText: Color(0xFFC2410C),
    divider: Color(0xFFE3E7EE),
  );

  static CalculatorPalette of(BuildContext context) {
    return Theme.of(context).extension<CalculatorPalette>() ?? dark;
  }

  @override
  CalculatorPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceBorder,
    Color? displaySurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? numberKey,
    Color? numberKeyText,
    Color? actionKey,
    Color? actionKeyText,
    Color? operatorKey,
    Color? operatorKeyText,
    Color? scientificKey,
    Color? scientificKeyText,
    Color? equalsKey,
    Color? equalsKeyText,
    Color? accent,
    Color? error,
    Color? chipActive,
    Color? chipActiveText,
    Color? divider,
  }) {
    return CalculatorPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      displaySurface: displaySurface ?? this.displaySurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      numberKey: numberKey ?? this.numberKey,
      numberKeyText: numberKeyText ?? this.numberKeyText,
      actionKey: actionKey ?? this.actionKey,
      actionKeyText: actionKeyText ?? this.actionKeyText,
      operatorKey: operatorKey ?? this.operatorKey,
      operatorKeyText: operatorKeyText ?? this.operatorKeyText,
      scientificKey: scientificKey ?? this.scientificKey,
      scientificKeyText: scientificKeyText ?? this.scientificKeyText,
      equalsKey: equalsKey ?? this.equalsKey,
      equalsKeyText: equalsKeyText ?? this.equalsKeyText,
      accent: accent ?? this.accent,
      error: error ?? this.error,
      chipActive: chipActive ?? this.chipActive,
      chipActiveText: chipActiveText ?? this.chipActiveText,
      divider: divider ?? this.divider,
    );
  }

  @override
  CalculatorPalette lerp(ThemeExtension<CalculatorPalette>? other, double t) {
    if (other is! CalculatorPalette) return this;
    return CalculatorPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      displaySurface: Color.lerp(displaySurface, other.displaySurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      numberKey: Color.lerp(numberKey, other.numberKey, t)!,
      numberKeyText: Color.lerp(numberKeyText, other.numberKeyText, t)!,
      actionKey: Color.lerp(actionKey, other.actionKey, t)!,
      actionKeyText: Color.lerp(actionKeyText, other.actionKeyText, t)!,
      operatorKey: Color.lerp(operatorKey, other.operatorKey, t)!,
      operatorKeyText: Color.lerp(operatorKeyText, other.operatorKeyText, t)!,
      scientificKey: Color.lerp(scientificKey, other.scientificKey, t)!,
      scientificKeyText:
          Color.lerp(scientificKeyText, other.scientificKeyText, t)!,
      equalsKey: Color.lerp(equalsKey, other.equalsKey, t)!,
      equalsKeyText: Color.lerp(equalsKeyText, other.equalsKeyText, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      error: Color.lerp(error, other.error, t)!,
      chipActive: Color.lerp(chipActive, other.chipActive, t)!,
      chipActiveText: Color.lerp(chipActiveText, other.chipActiveText, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
    );
  }
}

ThemeData buildCalculatorTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? CalculatorPalette.dark : CalculatorPalette.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.equalsKey,
      brightness: brightness,
      surface: palette.surface,
    ),
    extensions: [palette],
  );
}
