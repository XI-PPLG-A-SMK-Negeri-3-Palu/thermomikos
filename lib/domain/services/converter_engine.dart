import '../models/conversion_category.dart';
import '../models/conversion_result.dart';
import '../models/measurement_unit.dart';
import 'input_parser.dart';
import 'number_formatter.dart';

class ConverterEngine {
  ConverterEngine._();

  static const double absoluteZeroCelsius = -273.15;
  static const double maxInputMagnitude = 1e9;

  static double convert({
    required MeasurementUnit from,
    required MeasurementUnit to,
    required double value,
  }) {
    if (from.category != to.category) {
      throw ArgumentError(
        'Cannot convert across categories: ${from.name} (${from.category.name}) '
        '-> ${to.name} (${to.category.name}).',
      );
    }

    if (from == to) {
      return value == 0 ? 0.0 : value;
    }

    switch (from.category) {
      case ConversionCategory.temperature:
        final double celsius = _toCelsius(from, value);
        final double result = _fromCelsius(to, celsius);
        return result == 0 ? 0.0 : result;
      case ConversionCategory.length:
        final double meters = value * from.meterFactor!;
        final double result = meters / to.meterFactor!;
        return result == 0 ? 0.0 : result;
    }
  }

  static ConversionResult evaluate({
    required String rawInput,
    required MeasurementUnit from,
    required MeasurementUnit to,
    required PrecisionMode precision,
  }) {
    final parsed = InputParser.parse(rawInput);
    if (parsed.status != ConversionStatus.valid || parsed.value == null) {
      return ConversionResult(
        status: parsed.status,
        formattedOutput: parsed.status == ConversionStatus.empty ||
                parsed.status == ConversionStatus.incomplete
            ? '0'
            : '—',
        formulaHint: genericFormula(from: from, to: to),
      );
    }

    final double inputValue = parsed.value!;
    if (inputValue.abs() > maxInputMagnitude) {
      return ConversionResult(
        status: ConversionStatus.overflow,
        inputValue: inputValue,
        formattedOutput: '—',
        formulaHint: genericFormula(from: from, to: to),
      );
    }

    final double converted = convert(from: from, to: to, value: inputValue);
    if (!converted.isFinite) {
      return ConversionResult(
        status: ConversionStatus.overflow,
        inputValue: inputValue,
        formattedOutput: '—',
        formulaHint: genericFormula(from: from, to: to),
      );
    }

    final String formattedInput = NumberFormatter.format(
      inputValue,
      mode: PrecisionMode.auto,
    );
    final String formattedOutput = NumberFormatter.format(
      converted,
      mode: precision,
    );

    final bool belowAbsoluteZero =
        from.category == ConversionCategory.temperature &&
            _toCelsius(from, inputValue) < absoluteZeroCelsius - 1e-9;

    final bool negativeLength =
        from.category == ConversionCategory.length && inputValue < 0;

    return ConversionResult(
      status: ConversionStatus.valid,
      inputValue: inputValue,
      outputValue: converted,
      formattedOutput: formattedOutput,
      formulaHint:
          '$formattedInput ${from.symbol} = $formattedOutput ${to.symbol}',
      isBelowAbsoluteZero: belowAbsoluteZero,
      isNegativeLength: negativeLength,
    );
  }

  static String genericFormula({
    required MeasurementUnit from,
    required MeasurementUnit to,
  }) {
    if (from == to) {
      return '${to.symbol} = ${from.symbol}';
    }
    if (from.category == ConversionCategory.length) {
      final double factor = from.meterFactor! / to.meterFactor!;
      final String formattedFactor = NumberFormatter.format(
        factor,
        mode: PrecisionMode.auto,
      );
      return '1 ${from.symbol} = $formattedFactor ${to.symbol}';
    }

    return switch ((from, to)) {
      (MeasurementUnit.celcius, MeasurementUnit.fahrenheit) =>
        '°F = (°C × 9/5) + 32',
      (MeasurementUnit.celcius, MeasurementUnit.kelvin) => 'K = °C + 273.15',
      (MeasurementUnit.celcius, MeasurementUnit.reaumur) => '°R = °C × 4/5',
      (MeasurementUnit.fahrenheit, MeasurementUnit.celcius) =>
        '°C = (°F − 32) × 5/9',
      (MeasurementUnit.fahrenheit, MeasurementUnit.kelvin) =>
        'K = (°F − 32) × 5/9 + 273.15',
      (MeasurementUnit.fahrenheit, MeasurementUnit.reaumur) =>
        '°R = (°F − 32) × 4/9',
      (MeasurementUnit.kelvin, MeasurementUnit.celcius) => '°C = K − 273.15',
      (MeasurementUnit.kelvin, MeasurementUnit.fahrenheit) =>
        '°F = (K − 273.15) × 9/5 + 32',
      (MeasurementUnit.kelvin, MeasurementUnit.reaumur) =>
        '°R = (K − 273.15) × 4/5',
      (MeasurementUnit.reaumur, MeasurementUnit.celcius) => '°C = °R × 5/4',
      (MeasurementUnit.reaumur, MeasurementUnit.fahrenheit) =>
        '°F = (°R × 9/4) + 32',
      (MeasurementUnit.reaumur, MeasurementUnit.kelvin) =>
        'K = (°R × 5/4) + 273.15',
      _ => '${to.symbol} ← ${from.symbol}',
    };
  }

  static double _toCelsius(MeasurementUnit unit, double value) {
    switch (unit) {
      case MeasurementUnit.celcius:
        return value;
      case MeasurementUnit.fahrenheit:
        return (value - 32.0) * 5.0 / 9.0;
      case MeasurementUnit.kelvin:
        return value - 273.15;
      case MeasurementUnit.reaumur:
        return value * 5.0 / 4.0;
      case MeasurementUnit.kilometer:
      case MeasurementUnit.meter:
      case MeasurementUnit.centimeter:
      case MeasurementUnit.millimeter:
      case MeasurementUnit.inch:
      case MeasurementUnit.foot:
      case MeasurementUnit.mile:
        throw ArgumentError.value(unit, 'unit', 'Expected a temperature unit');
    }
  }

  static double _fromCelsius(MeasurementUnit unit, double celsius) {
    switch (unit) {
      case MeasurementUnit.celcius:
        return celsius;
      case MeasurementUnit.fahrenheit:
        return (celsius * 9.0 / 5.0) + 32.0;
      case MeasurementUnit.kelvin:
        return celsius + 273.15;
      case MeasurementUnit.reaumur:
        return celsius * 4.0 / 5.0;
      case MeasurementUnit.kilometer:
      case MeasurementUnit.meter:
      case MeasurementUnit.centimeter:
      case MeasurementUnit.millimeter:
      case MeasurementUnit.inch:
      case MeasurementUnit.foot:
      case MeasurementUnit.mile:
        throw ArgumentError.value(unit, 'unit', 'Expected a temperature unit');
    }
  }
}
