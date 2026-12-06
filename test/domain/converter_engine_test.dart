import 'package:flutter_test/flutter_test.dart';
import 'package:thermomikos/domain/models/conversion_result.dart';
import 'package:thermomikos/domain/models/measurement_unit.dart';
import 'package:thermomikos/domain/services/converter_engine.dart';

void main() {
  group('ConverterEngine temperature conversions', () {
    test('converts standard Celcius benchmarks accurately', () {
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.celcius,
          to: MeasurementUnit.fahrenheit,
          value: 0,
        ),
        closeTo(32, 1e-9),
      );
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.celcius,
          to: MeasurementUnit.fahrenheit,
          value: 100,
        ),
        closeTo(212, 1e-9),
      );
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.celcius,
          to: MeasurementUnit.kelvin,
          value: 0,
        ),
        closeTo(273.15, 1e-9),
      );
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.celcius,
          to: MeasurementUnit.reaumur,
          value: 100,
        ),
        closeTo(80, 1e-9),
      );
    });

    test('handles cross-scale temperature fixed points', () {
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.celcius,
          to: MeasurementUnit.fahrenheit,
          value: -40,
        ),
        closeTo(-40, 1e-9),
      );

      final zeroKelvinToF = ConverterEngine.evaluate(
        rawInput: '0',
        from: MeasurementUnit.kelvin,
        to: MeasurementUnit.fahrenheit,
        precision: PrecisionMode.auto,
      );
      expect(zeroKelvinToF.status, ConversionStatus.valid);
      expect(zeroKelvinToF.formattedOutput, '-459.67');
      expect(zeroKelvinToF.isBelowAbsoluteZero, isFalse);
    });

    test('flags temperatures below absolute zero without crashing', () {
      final result = ConverterEngine.evaluate(
        rawInput: '-300',
        from: MeasurementUnit.celcius,
        to: MeasurementUnit.kelvin,
        precision: PrecisionMode.auto,
      );
      expect(result.status, ConversionStatus.valid);
      expect(result.isBelowAbsoluteZero, isTrue);
      expect(result.formattedOutput, '-26.85');
    });
  });

  group('ConverterEngine length conversions', () {
    test('converts metric units accurately', () {
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.kilometer,
          to: MeasurementUnit.meter,
          value: 2.5,
        ),
        closeTo(2500, 1e-9),
      );
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.meter,
          to: MeasurementUnit.centimeter,
          value: 1,
        ),
        closeTo(100, 1e-9),
      );
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.centimeter,
          to: MeasurementUnit.meter,
          value: 30,
        ),
        closeTo(0.3, 1e-9),
      );
      expect(
        ConverterEngine.convert(
          from: MeasurementUnit.millimeter,
          to: MeasurementUnit.kilometer,
          value: 1,
        ),
        closeTo(0.000001, 1e-12),
      );
    });

    test('matches meter to inch reference example', () {
      final result = ConverterEngine.evaluate(
        rawInput: '1',
        from: MeasurementUnit.meter,
        to: MeasurementUnit.inch,
        precision: PrecisionMode.twoDecimals,
      );
      expect(result.formattedOutput, '39.37');
    });

    test('flags negative length without crashing', () {
      final result = ConverterEngine.evaluate(
        rawInput: '-25',
        from: MeasurementUnit.meter,
        to: MeasurementUnit.centimeter,
        precision: PrecisionMode.auto,
      );
      expect(result.status, ConversionStatus.valid);
      expect(result.isNegativeLength, isTrue);
      expect(result.formattedOutput, '-2500');
    });

    test('throws ArgumentError on cross-category conversion', () {
      expect(
        () => ConverterEngine.convert(
          from: MeasurementUnit.celcius,
          to: MeasurementUnit.meter,
          value: 10,
        ),
        throwsArgumentError,
      );
    });
  });

  group('ConverterEngine safe evaluation', () {
    test('evaluates comma decimals and safe error states', () {
      final commaResult = ConverterEngine.evaluate(
        rawInput: '36,5',
        from: MeasurementUnit.celcius,
        to: MeasurementUnit.fahrenheit,
        precision: PrecisionMode.auto,
      );
      expect(commaResult.status, ConversionStatus.valid);
      expect(commaResult.formattedOutput, '97.7');

      final invalidResult = ConverterEngine.evaluate(
        rawInput: 'abc',
        from: MeasurementUnit.meter,
        to: MeasurementUnit.centimeter,
        precision: PrecisionMode.auto,
      );
      expect(invalidResult.status, ConversionStatus.invalid);
      expect(invalidResult.formattedOutput, '—');

      final emptyResult = ConverterEngine.evaluate(
        rawInput: '',
        from: MeasurementUnit.meter,
        to: MeasurementUnit.centimeter,
        precision: PrecisionMode.auto,
      );
      expect(emptyResult.status, ConversionStatus.empty);
      expect(emptyResult.formattedOutput, '0');

      final overflowResult = ConverterEngine.evaluate(
        rawInput: '2000000000',
        from: MeasurementUnit.celcius,
        to: MeasurementUnit.fahrenheit,
        precision: PrecisionMode.auto,
      );
      expect(overflowResult.status, ConversionStatus.overflow);
      expect(overflowResult.formattedOutput, '—');
    });
  });
}
