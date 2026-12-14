import 'package:flutter_test/flutter_test.dart';
import 'package:thermomikos/domain/models/conversion_result.dart';
import 'package:thermomikos/domain/services/input_parser.dart';

void main() {
  group('InputParser', () {
    test('classifies empty and whitespace-only strings as empty', () {
      expect(InputParser.parse('').status, ConversionStatus.empty);
      expect(InputParser.parse('   ').status, ConversionStatus.empty);
    });

    test('classifies incomplete numeric prefixes safely', () {
      for (final raw in ['-', '+', '.', ',', '-.', '-,', '+.', '+,']) {
        final parsed = InputParser.parse(raw);
        expect(parsed.status, ConversionStatus.incomplete, reason: 'raw: $raw');
        expect(parsed.value, isNull);
      }
    });

    test('parses valid integers, negatives, dots, commas, and unicode minus', () {
      expect(InputParser.parse('42'), (status: ConversionStatus.valid, value: 42.0));
      expect(InputParser.parse('-40'), (status: ConversionStatus.valid, value: -40.0));
      expect(InputParser.parse('\u221212.5'), (status: ConversionStatus.valid, value: -12.5));
      expect(InputParser.parse('36,5'), (status: ConversionStatus.valid, value: 36.5));
      expect(InputParser.parse('.25'), (status: ConversionStatus.valid, value: 0.25));
      expect(InputParser.parse('  100  '), (status: ConversionStatus.valid, value: 100.0));
      expect(InputParser.parse('1e4'), (status: ConversionStatus.valid, value: 10000.0));
      expect(InputParser.parse('1.5e-3'), (status: ConversionStatus.valid, value: 0.0015));
      expect(InputParser.parse('2e+5'), (status: ConversionStatus.valid, value: 200000.0));
    });

    test('normalizes negative zero to positive zero', () {
      final parsed = InputParser.parse('-0');
      expect(parsed.status, ConversionStatus.valid);
      expect(parsed.value, 0.0);
      expect(parsed.value!.isNegative, isFalse);
    });

    test('rejects non-numeric and ambiguous inputs cleanly', () {
      for (final raw in [
        'abc',
        '12abc',
        '1.2.3',
        '1,2,3',
        '1,2.3',
        'NaN',
        'Infinity',
        '1e',
        '1e+',
        'e5',
        '--5',
        '10 20',
      ]) {
        final parsed = InputParser.parse(raw);
        expect(parsed.status, ConversionStatus.invalid, reason: 'raw: $raw');
        expect(parsed.value, isNull);
      }
    });

    test('detects numeric overflow safely', () {
      final parsed = InputParser.parse('9' * 400);
      expect(parsed.status, ConversionStatus.overflow);
      expect(parsed.value, isNull);
    });
  });
}
