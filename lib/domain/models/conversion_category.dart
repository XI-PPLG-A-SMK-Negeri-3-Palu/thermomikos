import 'app_language.dart';

enum ConversionCategory {
  temperature,
  length;

  String label(AppLanguage language) {
    switch (this) {
      case ConversionCategory.temperature:
        return language == AppLanguage.id ? 'Suhu' : 'Temperature';
      case ConversionCategory.length:
        return language == AppLanguage.id ? 'Panjang' : 'Length';
    }
  }
}
