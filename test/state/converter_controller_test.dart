import 'package:flutter_test/flutter_test.dart';
import 'package:thermomikos/domain/models/app_language.dart';
import 'package:thermomikos/domain/models/conversion_category.dart';
import 'package:thermomikos/domain/models/conversion_result.dart';
import 'package:thermomikos/domain/models/measurement_unit.dart';
import 'package:thermomikos/state/converter_controller.dart';

void main() {
  group('ConverterController', () {
    test('auto-swaps when choosing the opposite unit', () {
      final controller = ConverterController();
      expect(controller.sourceUnit, MeasurementUnit.celcius);
      expect(controller.targetUnit, MeasurementUnit.fahrenheit);

      controller.setSourceUnit(MeasurementUnit.fahrenheit);
      expect(controller.sourceUnit, MeasurementUnit.fahrenheit);
      expect(controller.targetUnit, MeasurementUnit.celcius);
    });

    test('supports bidirectional conversion from bottom to top', () {
      final controller = ConverterController();
      controller.setBottomInput('212');
      expect(controller.activeField, ActiveField.bottom);
      expect(controller.topInput, '100');

      controller.setTopInput('0');
      expect(controller.activeField, ActiveField.top);
      expect(controller.bottomInput, '32');
    });

    test('preserves independent state per category', () {
      final controller = ConverterController();
      controller.setRawInput('25');

      controller.setCategory(ConversionCategory.length);
      controller.setRawInput('5');
      expect(controller.result.formattedOutput, '500');

      controller.setCategory(ConversionCategory.temperature);
      expect(controller.rawInput, '25');
      expect(controller.result.formattedOutput, '77');
    });

    test('clearInput resets both top and bottom inputs', () {
      final controller = ConverterController();
      controller.clearInput();
      expect(controller.topInput, isEmpty);
      expect(controller.bottomInput, isEmpty);
      expect(controller.result.status, ConversionStatus.empty);
    });

    test('ignores cross-category unit updates', () {
      final controller = ConverterController();
      controller.setSourceUnit(MeasurementUnit.meter);
      expect(controller.sourceUnit, MeasurementUnit.celcius);
    });

    test('updates language and precision cleanly', () {
      final controller = ConverterController();
      controller.setLanguage(AppLanguage.en);
      controller.setPrecision(PrecisionMode.twoDecimals);
      expect(controller.language, AppLanguage.en);
      expect(controller.precision, PrecisionMode.twoDecimals);
    });
  });
}
