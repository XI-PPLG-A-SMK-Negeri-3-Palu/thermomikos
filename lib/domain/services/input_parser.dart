import '../models/conversion_result.dart';

class InputParser {
  InputParser._();

  static final RegExp _strictNumberPattern =
      RegExp(r'^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$');

  static ({ConversionStatus status, double? value}) parse(String raw) {
    final String trimmed = raw.trim().replaceAll('\u2212', '-');
    if (trimmed.isEmpty) {
      return (status: ConversionStatus.empty, value: null);
    }

    if (trimmed == '-' ||
        trimmed == '+' ||
        trimmed == '.' ||
        trimmed == ',' ||
        trimmed == '-.' ||
        trimmed == '-,' ||
        trimmed == '+.' ||
        trimmed == '+,') {
      return (status: ConversionStatus.incomplete, value: null);
    }

    final int dotCount = '.'.allMatches(trimmed).length;
    final int commaCount = ','.allMatches(trimmed).length;

    if (dotCount > 1 || commaCount > 1 || (dotCount > 0 && commaCount > 0)) {
      return (status: ConversionStatus.invalid, value: null);
    }

    final String normalized = trimmed.replaceFirst(',', '.');
    if (!_strictNumberPattern.hasMatch(normalized)) {
      return (status: ConversionStatus.invalid, value: null);
    }

    final double? parsed = double.tryParse(normalized);
    if (parsed == null) {
      return (status: ConversionStatus.invalid, value: null);
    }
    if (!parsed.isFinite) {
      return (status: ConversionStatus.overflow, value: null);
    }

    return (
      status: ConversionStatus.valid,
      value: parsed == 0 ? 0.0 : parsed,
    );
  }
}
