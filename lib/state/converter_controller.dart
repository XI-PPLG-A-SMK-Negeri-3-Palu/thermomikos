import 'package:flutter/foundation.dart';

import '../domain/models/app_language.dart';
import '../domain/models/conversion_category.dart';
import '../domain/models/conversion_result.dart';
import '../domain/models/measurement_unit.dart';
import '../domain/services/converter_engine.dart';

enum ActiveField { top, bottom }

class _CategoryState {
  _CategoryState({
    required this.sourceUnit,
    required this.targetUnit,
    required this.topInput,
    required this.bottomInput,
  });

  MeasurementUnit sourceUnit;
  MeasurementUnit targetUnit;
  String topInput;
  String bottomInput;
  ActiveField activeField = ActiveField.top;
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
            topInput: '10',
            bottomInput: '50',
          ),
          ConversionCategory.length: _CategoryState(
            sourceUnit: MeasurementUnit.meter,
            targetUnit: MeasurementUnit.centimeter,
            topInput: '1',
            bottomInput: '100',
          ),
        } {
    _recompute();
  }

  final Map<ConversionCategory, _CategoryState> _categoryStates;

  ConversionCategory _category;
  PrecisionMode _precision;
  AppLanguage _language;
  late ConversionResult _result;

  ConversionCategory get category => _category;
  PrecisionMode get precision => _precision;
  AppLanguage get language => _language;

  _CategoryState get _active => _categoryStates[_category]!;

  MeasurementUnit get sourceUnit => _active.sourceUnit;
  MeasurementUnit get targetUnit => _active.targetUnit;
  ActiveField get activeField => _active.activeField;
  String get topInput => _active.topInput;
  String get bottomInput => _active.bottomInput;
  String get rawInput => _active.topInput;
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
    }
    _active.targetUnit = unit;
    _recompute();
    notifyListeners();
  }

  void setTopInput(String value) {
    if (_active.activeField == ActiveField.top && _active.topInput == value) {
      return;
    }
    _active.activeField = ActiveField.top;
    _active.topInput = value;
    _recompute();
    notifyListeners();
  }

  void setBottomInput(String value) {
    if (_active.activeField == ActiveField.bottom &&
        _active.bottomInput == value) {
      return;
    }
    _active.activeField = ActiveField.bottom;
    _active.bottomInput = value;
    _recompute();
    notifyListeners();
  }

  void setRawInput(String value) => setTopInput(value);

  void swapUnits() {
    if (_active.sourceUnit == _active.targetUnit) return;
    final MeasurementUnit previousSource = _active.sourceUnit;
    _active.sourceUnit = _active.targetUnit;
    _active.targetUnit = previousSource;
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
    if (_active.topInput.isEmpty && _active.bottomInput.isEmpty) return;
    _active.topInput = '';
    _active.bottomInput = '';
    _recompute();
    notifyListeners();
  }

  String _derivedTextFor(ConversionResult evaluated) {
    if (evaluated.isValid) return evaluated.formattedOutput;
    if (evaluated.status == ConversionStatus.empty ||
        evaluated.status == ConversionStatus.incomplete) {
      return '';
    }
    return '—';
  }

  void _recompute() {
    final _CategoryState active = _active;
    if (active.activeField == ActiveField.top) {
      _result = ConverterEngine.evaluate(
        rawInput: active.topInput,
        from: active.sourceUnit,
        to: active.targetUnit,
        precision: _precision,
      );
      active.bottomInput = _derivedTextFor(_result);
    } else {
      _result = ConverterEngine.evaluate(
        rawInput: active.bottomInput,
        from: active.targetUnit,
        to: active.sourceUnit,
        precision: _precision,
      );
      active.topInput = _derivedTextFor(_result);
    }
  }
}
