import '../models/conversion_result.dart';

class NumberFormatter {
  NumberFormatter._();

  static const double _zeroEpsilon = 1e-12;
  static final RegExp _trailingZerosPattern = RegExp(r'\.?0+$');

  static String format(
    double value, {
    PrecisionMode mode = PrecisionMode.auto,
  }) {
    if (!value.isFinite) {
      return '—';
    }
    if (value == 0 || value.abs() < _zeroEpsilon) {
      return '0';
    }

    final double cleaned = double.parse(value.toStringAsPrecision(12));
    if (!cleaned.isFinite) {
      return '—';
    }
    if (cleaned == 0) {
      return '0';
    }

    final double abs = cleaned.abs();
    if (abs >= 1e12 || abs < 1e-7) {
      final int sciDecimals = switch (mode) {
        PrecisionMode.twoDecimals => 2,
        PrecisionMode.fourDecimals || PrecisionMode.auto => 4,
      };
      return _formatScientific(cleaned, sciDecimals);
    }

    final int maxDecimals = switch (mode) {
      PrecisionMode.auto => _autoDecimalsFor(abs),
      PrecisionMode.twoDecimals => 2,
      PrecisionMode.fourDecimals => 4,
    };

    return _formatDecimal(cleaned, maxDecimals);
  }

  static int _autoDecimalsFor(double abs) {
    if (abs >= 0.01) return 4;
    if (abs >= 0.0001) return 6;
    return 7;
  }

  static String _formatDecimal(double value, int decimals) {
    final String fixed = value.toStringAsFixed(decimals);
    final String trimmed = _trimTrailingDecimalZeros(fixed);
    return trimmed == '-0' ? '0' : trimmed;
  }

  static String _formatScientific(double value, int fractionDigits) {
    final String raw = value.toStringAsExponential(fractionDigits);
    final int eIndex = raw.indexOf('e');
    if (eIndex == -1) return raw;
    final String mantissa = _trimTrailingDecimalZeros(raw.substring(0, eIndex));
    final String exponent = raw.substring(eIndex);
    return '$mantissa$exponent';
  }

  static String _trimTrailingDecimalZeros(String numberText) {
    if (!numberText.contains('.')) {
      return numberText;
    }
    return numberText.replaceFirst(_trailingZerosPattern, '');
  }
}
