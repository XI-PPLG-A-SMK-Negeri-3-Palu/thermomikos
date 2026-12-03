import 'package:flutter/foundation.dart';

import '../domain/models/app_language.dart';
import '../domain/models/conversion_category.dart';
import '../domain/models/conversion_result.dart';
import '../domain/models/measurement_unit.dart';
import '../domain/services/converter_engine.dart';

class _CategoryState {
  _CategoryState({
    required this.sourceUnit,
    required this.targetUnit,
    required this.rawInput,
  });

  MeasurementUnit sourceUnit;
  MeasurementUnit targetUnit;
  String rawInput;
}

/// Reactive state controller exposing granular [ValueListenable] slices so
/// widgets rebuild only when their specific displayed values change.
class ConverterController extends ChangeNotifier {
  ConverterController({
    ConversionCategory initialCategory = ConversionCategory.temperature,
    PrecisionMode initialPrecision = PrecisionMode.auto,
    AppLanguage initialLanguage = AppLanguage.id,
  }) : _categoryStates = {
          ConversionCategory.temperature: _CategoryState(
            sourceUnit: MeasurementUnit.celcius,
            targetUnit: MeasurementUnit.fahrenheit,
            rawInput: '10',
          ),
          ConversionCategory.length: _CategoryState(
            sourceUnit: MeasurementUnit.meter,
            targetUnit: MeasurementUnit.centimeter,
            rawInput: '1',
          ),
        } {
    _categoryNotifier = ValueNotifier<ConversionCategory>(initialCategory);
    _precisionNotifier = ValueNotifier<PrecisionMode>(initialPrecision);
    _languageNotifier = ValueNotifier<AppLanguage>(initialLanguage);

    final _CategoryState initialActive = _categoryStates[initialCategory]!;
    _sourceUnitNotifier =
        ValueNotifier<MeasurementUnit>(initialActive.sourceUnit);
    _targetUnitNotifier =
        ValueNotifier<MeasurementUnit>(initialActive.targetUnit);
    _rawInputNotifier = ValueNotifier<String>(initialActive.rawInput);
    _swapRevisionNotifier = ValueNotifier<int>(0);
    _unitTransitionTickNotifier = ValueNotifier<int>(0);
    _resultNotifier = ValueNotifier<ConversionResult>(_computeResult());
  }

  final Map<ConversionCategory, _CategoryState> _categoryStates;

  late final ValueNotifier<ConversionCategory> _categoryNotifier;
  late final ValueNotifier<PrecisionMode> _precisionNotifier;
  late final ValueNotifier<AppLanguage> _languageNotifier;
  late final ValueNotifier<MeasurementUnit> _sourceUnitNotifier;
  late final ValueNotifier<MeasurementUnit> _targetUnitNotifier;
  late final ValueNotifier<String> _rawInputNotifier;
  late final ValueNotifier<ConversionResult> _resultNotifier;
  late final ValueNotifier<int> _swapRevisionNotifier;
  late final ValueNotifier<int> _unitTransitionTickNotifier;

  ValueListenable<ConversionCategory> get categoryListenable =>
      _categoryNotifier;
  ValueListenable<PrecisionMode> get precisionListenable => _precisionNotifier;
  ValueListenable<AppLanguage> get languageListenable => _languageNotifier;
  ValueListenable<MeasurementUnit> get sourceUnitListenable =>
      _sourceUnitNotifier;
  ValueListenable<MeasurementUnit> get targetUnitListenable =>
      _targetUnitNotifier;
  ValueListenable<String> get rawInputListenable => _rawInputNotifier;
  ValueListenable<ConversionResult> get resultListenable => _resultNotifier;
  ValueListenable<int> get swapRevisionListenable => _swapRevisionNotifier;
  ValueListenable<int> get unitTransitionTickListenable =>
      _unitTransitionTickNotifier;

  ConversionCategory get category => _categoryNotifier.value;
  PrecisionMode get precision => _precisionNotifier.value;
  AppLanguage get language => _languageNotifier.value;
  int get swapRevision => _swapRevisionNotifier.value;

  _CategoryState get _active => _categoryStates[_categoryNotifier.value]!;

  MeasurementUnit get sourceUnit => _active.sourceUnit;
  MeasurementUnit get targetUnit => _active.targetUnit;
  String get rawInput => _active.rawInput;
  ConversionResult get result => _resultNotifier.value;

  List<MeasurementUnit> get availableUnits =>
      MeasurementUnit.forCategory(_categoryNotifier.value);

  void setCategory(ConversionCategory next) {
    if (_categoryNotifier.value == next) return;
    _categoryNotifier.value = next;
    final _CategoryState active = _active;
    _sourceUnitNotifier.value = active.sourceUnit;
    _targetUnitNotifier.value = active.targetUnit;
    _rawInputNotifier.value = active.rawInput;
    _unitTransitionTickNotifier.value++;
    _recompute();
    notifyListeners();
  }

  void setSourceUnit(MeasurementUnit unit) {
    if (unit.category != _categoryNotifier.value ||
        _active.sourceUnit == unit) {
      return;
    }
    _active.sourceUnit = unit;
    _sourceUnitNotifier.value = unit;
    _unitTransitionTickNotifier.value++;
    _recompute();
    notifyListeners();
  }

  void setTargetUnit(MeasurementUnit unit) {
    if (unit.category != _categoryNotifier.value ||
        _active.targetUnit == unit) {
      return;
    }
    _active.targetUnit = unit;
    _targetUnitNotifier.value = unit;
    _unitTransitionTickNotifier.value++;
    _recompute();
    notifyListeners();
  }

  void setRawInput(String value) {
    if (_active.rawInput == value) return;
    _active.rawInput = value;
    _rawInputNotifier.value = value;
    _recompute();
    notifyListeners();
  }

  void swapUnits() {
    final MeasurementUnit previousSource = _active.sourceUnit;
    _active.sourceUnit = _active.targetUnit;
    _active.targetUnit = previousSource;
    _sourceUnitNotifier.value = _active.sourceUnit;
    _targetUnitNotifier.value = _active.targetUnit;
    _swapRevisionNotifier.value++;
    _unitTransitionTickNotifier.value++;
    _recompute();
    notifyListeners();
  }

  void setPrecision(PrecisionMode mode) {
    if (_precisionNotifier.value == mode) return;
    _precisionNotifier.value = mode;
    _unitTransitionTickNotifier.value++;
    _recompute();
    notifyListeners();
  }

  void setLanguage(AppLanguage nextLanguage) {
    if (_languageNotifier.value == nextLanguage) return;
    _languageNotifier.value = nextLanguage;
    notifyListeners();
  }

  void clearInput() {
    if (_active.rawInput.isEmpty) return;
    _active.rawInput = '';
    _rawInputNotifier.value = '';
    _recompute();
    notifyListeners();
  }

  ConversionResult _computeResult() {
    final _CategoryState active = _active;
    return ConverterEngine.evaluate(
      rawInput: active.rawInput,
      from: active.sourceUnit,
      to: active.targetUnit,
      precision: _precisionNotifier.value,
    );
  }

  void _recompute() {
    _resultNotifier.value = _computeResult();
  }

  @override
  void dispose() {
    _categoryNotifier.dispose();
    _precisionNotifier.dispose();
    _languageNotifier.dispose();
    _sourceUnitNotifier.dispose();
    _targetUnitNotifier.dispose();
    _rawInputNotifier.dispose();
    _resultNotifier.dispose();
    _swapRevisionNotifier.dispose();
    _unitTransitionTickNotifier.dispose();
    super.dispose();
  }
}
