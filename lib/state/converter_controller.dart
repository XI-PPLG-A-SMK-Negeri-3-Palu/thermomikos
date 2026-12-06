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

class ConverterController extends ChangeNotifier {
  ConverterController({
    ConversionCategory initialCategory = ConversionCategory.temperature,
    PrecisionMode initialPrecision = PrecisionMode.auto,
    AppLanguage initialLanguage = AppLanguage.id,
  })  : _category = initialCategory,
        _precision = initialPrecision,
        _language = initialLanguage,
        _categoryStates = {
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
    _result = _computeResult();
  }

  final Map<ConversionCategory, _CategoryState> _categoryStates;

  ConversionCategory _category;
  PrecisionMode _precision;
  AppLanguage _language;
  int _swapRevision = 0;
  late ConversionResult _result;

  ConversionCategory get category => _category;
  PrecisionMode get precision => _precision;
  AppLanguage get language => _language;
  int get swapRevision => _swapRevision;

  _CategoryState get _active => _categoryStates[_category]!;

  MeasurementUnit get sourceUnit => _active.sourceUnit;
  MeasurementUnit get targetUnit => _active.targetUnit;
  String get rawInput => _active.rawInput;
  ConversionResult get result => _result;

  List<MeasurementUnit> get availableUnits =>
      MeasurementUnit.forCategory(_category);

  void setCategory(ConversionCategory next) {
    if (_category == next) return;
    _category = next;
    _recompute();
    notifyListeners();
  }

  void setSourceUnit(MeasurementUnit unit) {
    if (unit.category != _category || _active.sourceUnit == unit) {
      return;
    }
    if (unit == _active.targetUnit) {
      _active.targetUnit = _active.sourceUnit;
      _swapRevision++;
    }
    _active.sourceUnit = unit;
    _recompute();
    notifyListeners();
  }

  void setTargetUnit(MeasurementUnit unit) {
    if (unit.category != _category || _active.targetUnit == unit) {
      return;
    }
    if (unit == _active.sourceUnit) {
      _active.sourceUnit = _active.targetUnit;
      _swapRevision++;
    }
    _active.targetUnit = unit;
    _recompute();
    notifyListeners();
  }

  void setRawInput(String value) {
    if (_active.rawInput == value) return;
    _active.rawInput = value;
    _recompute();
    notifyListeners();
  }

  void swapUnits() {
    if (_active.sourceUnit == _active.targetUnit) return;
    final MeasurementUnit previousSource = _active.sourceUnit;
    _active.sourceUnit = _active.targetUnit;
    _active.targetUnit = previousSource;
    _swapRevision++;
    _recompute();
    notifyListeners();
  }

  void setPrecision(PrecisionMode mode) {
    if (_precision == mode) return;
    _precision = mode;
    _recompute();
    notifyListeners();
  }

  void setLanguage(AppLanguage nextLanguage) {
    if (_language == nextLanguage) return;
    _language = nextLanguage;
    notifyListeners();
  }

  void clearInput() {
    if (_active.rawInput.isEmpty) return;
    _active.rawInput = '';
    _recompute();
    notifyListeners();
  }

  ConversionResult _computeResult() {
    final _CategoryState active = _active;
    return ConverterEngine.evaluate(
      rawInput: active.rawInput,
      from: active.sourceUnit,
      to: active.targetUnit,
      precision: _precision,
    );
  }

  void _recompute() {
    _result = _computeResult();
  }
}
