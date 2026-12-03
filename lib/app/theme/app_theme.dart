import 'package:flutter/material.dart';

import '../../domain/models/conversion_category.dart';

/// Shared lightweight motion timings and curves across Thermomikos.
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 140);
  static const Duration unitSwitch = Duration(milliseconds: 200);
  static const Duration swap = Duration(milliseconds: 300);
  static const Duration theme = Duration(milliseconds: 340);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
}

/// Visual palette tokens tailored to each conversion domain.
class ConverterPalette {
  const ConverterPalette({
    required this.gradientStart,
    required this.gradientEnd,
    required this.accent,
    required this.accentLabel,
    required this.dropdownSurface,
    required this.backdropStart,
    required this.backdropEnd,
  });

  final Color gradientStart;
  final Color gradientEnd;
  final Color accent;
  final Color accentLabel;
  final Color dropdownSurface;
  final Color backdropStart;
  final Color backdropEnd;

  static const ConverterPalette temperature = ConverterPalette(
    gradientStart: Color(0xFFFF867D),
    gradientEnd: Color(0xFFF24E4E),
    accent: Color(0xFFE94646),
    accentLabel: Color(0xFFD95F5F),
    dropdownSurface: Color(0xFFEA5554),
    backdropStart: Color(0xFFF9E6E5),
    backdropEnd: Color(0xFFECF1F7),
  );

  static const ConverterPalette length = ConverterPalette(
    gradientStart: Color(0xFF7BC4FF),
    gradientEnd: Color(0xFF2090F4),
    accent: Color(0xFF2188EB),
    accentLabel: Color(0xFF479AE6),
    dropdownSurface: Color(0xFF268EEB),
    backdropStart: Color(0xFFE7F2FC),
    backdropEnd: Color(0xFFE9EEF7),
  );

  static ConverterPalette forCategory(ConversionCategory category) {
    switch (category) {
      case ConversionCategory.temperature:
        return temperature;
      case ConversionCategory.length:
        return length;
    }
  }
}

/// Shared Material 3 theme definition with cached category themes.
class AppTheme {
  AppTheme._();

  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color mutedSlate = Color(0xFF64748B);
  static const Color subtleInk = Color(0xFF334155);
  static const Color hairline = Color(0xFFE2E8F0);

  static final ThemeData temperatureTheme = _createTheme(
    ConverterPalette.temperature,
  );

  static final ThemeData lengthTheme = _createTheme(
    ConverterPalette.length,
  );

  static ThemeData forCategory(ConversionCategory category) {
    switch (category) {
      case ConversionCategory.temperature:
        return temperatureTheme;
      case ConversionCategory.length:
        return lengthTheme;
    }
  }

  static ThemeData _createTheme(ConverterPalette palette) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: Brightness.light,
        surface: surfaceWhite,
      ),
      scaffoldBackgroundColor: surfaceWhite,
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
