import 'app_language.dart';

/// Top-level measurement domains supported by Thermomikos.
enum ConversionCategory {
  temperature,
  length;

  /// Human-readable category name for the active language.
  String label(AppLanguage language) {
    switch (this) {
      case ConversionCategory.temperature:
        return language == AppLanguage.id ? 'Suhu' : 'Temperature';
      case ConversionCategory.length:
        return language == AppLanguage.id ? 'Panjang' : 'Length';
    }
  }
}
