import 'app_language.dart';
import 'conversion_category.dart';

enum MeasurementUnit {
  celcius(
    category: ConversionCategory.temperature,
    symbol: 'Â°C',
    labelId: 'Celcius',
    labelEn: 'Celsius',
  ),
  fahrenheit(
    category: ConversionCategory.temperature,
    symbol: 'Â°F',
    labelId: 'Fahrenheit',
    labelEn: 'Fahrenheit',
  ),
  kelvin(
    category: ConversionCategory.temperature,
    symbol: 'K',
    labelId: 'Kelvin',
    labelEn: 'Kelvin',
  ),
  reaumur(
    category: ConversionCategory.temperature,
    symbol: 'Â°R',
    labelId: 'RÃ©aumur',
    labelEn: 'RÃ©aumur',
  ),

  kilometer(
    category: ConversionCategory.length,
    symbol: 'km',
    labelId: 'Kilometer',
    labelEn: 'Kilometer',
    meterFactor: 1000.0,
  ),
  meter(
    category: ConversionCategory.length,
    symbol: 'm',
    labelId: 'Meter',
    labelEn: 'Meter',
    meterFactor: 1.0,
  ),
  centimeter(
    category: ConversionCategory.length,
    symbol: 'cm',
    labelId: 'Sentimeter',
    labelEn: 'Centimeter',
    meterFactor: 0.01,
  ),
  millimeter(
    category: ConversionCategory.length,
    symbol: 'mm',
    labelId: 'Milimeter',
    labelEn: 'Millimeter',
    meterFactor: 0.001,
  ),
  inch(
    category: ConversionCategory.length,
    symbol: 'in',
    labelId: 'Inci',
    labelEn: 'Inch',
    meterFactor: 0.0254,
  ),
  foot(
    category: ConversionCategory.length,
    symbol: 'ft',
    labelId: 'Kaki',
    labelEn: 'Foot',
    meterFactor: 0.3048,
  ),
  mile(
    category: ConversionCategory.length,
    symbol: 'mi',
    labelId: 'Mil',
    labelEn: 'Mile',
    meterFactor: 1609.344,
  );

  const MeasurementUnit({
    required this.category,
    required this.symbol,
    required this.labelId,
    required this.labelEn,
    this.meterFactor,
  });

  final ConversionCategory category;
  final String symbol;
  final String labelId;
  final String labelEn;

  final double? meterFactor;

  static const List<MeasurementUnit> _temperatureUnits = [
    celcius,
    fahrenheit,
    kelvin,
    reaumur,
  ];

  static const List<MeasurementUnit> _lengthUnits = [
    kilometer,
    meter,
    centimeter,
    millimeter,
    inch,
    foot,
    mile,
  ];

  String label(AppLanguage language) =>
      language == AppLanguage.id ? labelId : labelEn;

  static List<MeasurementUnit> forCategory(ConversionCategory category) {
    switch (category) {
      case ConversionCategory.temperature:
        return _temperatureUnits;
      case ConversionCategory.length:
        return _lengthUnits;
    }
  }
}
