import 'package:flutter_test/flutter_test.dart';
import 'package:thermomikos/domain/models/conversion_result.dart';
import 'package:thermomikos/domain/services/number_formatter.dart';

void main() {
  group('NumberFormatter', () {
    test('cleans IEEE-754 floating-point artifacts', () {
      expect(NumberFormatter.format(-459.66999999999996), '-459.67');
      expect(NumberFormatter.format(0.1 + 0.2), '0.3');
    });

    test('normalizes negative zero and near-zero epsilons', () {
      expect(NumberFormatter.format(-0.0), '0');
      expect(NumberFormatter.format(1e-15), '0');
    });

    test('trims trailing decimal zeros without dropping integer digits', () {
      expect(NumberFormatter.format(100.0), '100');
      expect(NumberFormatter.format(32.500), '32.5');
      expect(NumberFormatter.format(1000000.0), '1000000');
    });

    test('keeps small non-zero values visible in auto mode', () {
      expect(NumberFormatter.format(0.000001), '0.000001');
    });

    test('applies selected precision modes', () {
      const double metersToInches = 1.0 / 0.0254;
      expect(
        NumberFormatter.format(metersToInches, mode: PrecisionMode.twoDecimals),
        '39.37',
      );
      expect(
        NumberFormatter.format(metersToInches, mode: PrecisionMode.fourDecimals),
        '39.3701',
      );
    });

    test('handles non-finite values safely', () {
      expect(NumberFormatter.format(double.nan), 'â€”');
      expect(NumberFormatter.format(double.infinity), 'â€”');
    });
  });
}
