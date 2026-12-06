enum ConversionStatus {
  valid,
  empty,
  incomplete,
  invalid,
  overflow,
}

enum PrecisionMode {
  auto,
  twoDecimals,
  fourDecimals,
}

class ConversionResult {
  const ConversionResult({
    required this.status,
    required this.formattedOutput,
    required this.formulaHint,
    this.inputValue,
    this.outputValue,
    this.isBelowAbsoluteZero = false,
    this.isNegativeLength = false,
  });

  final ConversionStatus status;
  final double? inputValue;
  final double? outputValue;
  final String formattedOutput;
  final String formulaHint;
  final bool isBelowAbsoluteZero;
  final bool isNegativeLength;

  bool get isValid => status == ConversionStatus.valid;
  bool get hasError =>
      status == ConversionStatus.invalid || status == ConversionStatus.overflow;
}
