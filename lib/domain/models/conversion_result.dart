/// Outcome classification for user input parsing and conversion.
enum ConversionStatus {
  valid,
  empty,
  incomplete,
  invalid,
  overflow,
}

/// Decimal precision strategy for rendered conversion outputs.
enum PrecisionMode {
  auto,
  twoDecimals,
  fourDecimals,
}

/// Immutable result snapshot produced by the conversion controller.
class ConversionResult {
  const ConversionResult({
    required this.status,
    required this.formattedOutput,
    required this.formulaHint,
    this.inputValue,
    this.outputValue,
    this.isBelowAbsoluteZero = false,
  });

  final ConversionStatus status;
  final double? inputValue;
  final double? outputValue;
  final String formattedOutput;
  final String formulaHint;
  final bool isBelowAbsoluteZero;

  bool get isValid => status == ConversionStatus.valid;
  bool get hasError =>
      status == ConversionStatus.invalid || status == ConversionStatus.overflow;
}
