import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/conversion_result.dart';
import '../../domain/models/measurement_unit.dart';
import 'unit_dropdown.dart';

class InputPane extends StatefulWidget {
  const InputPane({
    super.key,
    required this.rawInput,
    required this.sourceUnit,
    required this.availableUnits,
    required this.language,
    required this.result,
    required this.showStatusNotice,
    required this.dropdownSurfaceColor,
    required this.header,
    required this.onInputChanged,
    required this.onClearInput,
    required this.onSourceUnitChanged,
  });

  final String rawInput;
  final MeasurementUnit sourceUnit;
  final List<MeasurementUnit> availableUnits;
  final AppLanguage language;
  final ConversionResult result;
  final bool showStatusNotice;
  final Color dropdownSurfaceColor;
  final Widget header;
  final ValueChanged<String> onInputChanged;
  final VoidCallback onClearInput;
  final ValueChanged<MeasurementUnit> onSourceUnitChanged;

  @override
  State<InputPane> createState() => _InputPaneState();
}

class _InputPaneState extends State<InputPane> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.rawInput);
  }

  @override
  void didUpdateWidget(covariant InputPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rawInput != _textController.text) {
      _textController.value = TextEditingValue(
        text: widget.rawInput,
        selection: TextSelection.collapsed(offset: widget.rawInput.length),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  String? _statusMessage() {
    if (!widget.showStatusNotice) return null;
    final bool isId = widget.language == AppLanguage.id;
    switch (widget.result.status) {
      case ConversionStatus.invalid:
        return isId
            ? 'Input harus berupa angka yang valid'
            : 'Please enter a valid number';
      case ConversionStatus.overflow:
        return isId
            ? 'Maksimal 1 miliar (1.000.000.000)'
            : 'Maximum allowed value is 1 billion';
      case ConversionStatus.valid:
        if (widget.result.isBelowAbsoluteZero) {
          return isId
              ? 'Di bawah nol mutlak (0 K)'
              : 'Below absolute zero (0 K)';
        }
        if (widget.result.isNegativeLength) {
          return isId
              ? 'Panjang umumnya bernilai positif'
              : 'Length is normally positive';
        }
        return null;
      case ConversionStatus.empty:
      case ConversionStatus.incomplete:
        return null;
    }
  }

  double _fontSizeFor(String text) {
    final int len = text.length;
    if (len <= 7) return 42;
    if (len <= 10) return 34;
    return 28;
  }

  @override
  Widget build(BuildContext context) {
    final String? statusNotice = _statusMessage();
    final bool isId = widget.language == AppLanguage.id;
    final bool hasInput = widget.rawInput.isNotEmpty;
    final double fontSize = _fontSizeFor(widget.rawInput);

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 16, 26, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.header,
          const Spacer(flex: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 11,
                child: Semantics(
                  label: isId ? 'Nilai input numerik' : 'Numeric input value',
                  textField: true,
                  child: TextField(
                    key: const Key('numeric_input_field'),
                    controller: _textController,
                    onChanged: widget.onInputChanged,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(15),
                    ],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    textInputAction: TextInputAction.done,
                    cursorColor: Colors.white,
                    cursorWidth: 2,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w300,
                      height: 1.15,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.only(bottom: 8, top: 4),
                      hintText: '0',
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.42),
                        fontSize: 42,
                        fontWeight: FontWeight.w300,
                      ),
                      suffixIconConstraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      suffixIcon: AnimatedSwitcher(
                        duration: AppMotion.fast,
                        child: hasInput
                            ? IconButton(
                                key: const Key('clear_input_button'),
                                onPressed: widget.onClearInput,
                                tooltip: isId ? 'Hapus input' : 'Clear input',
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.72),
                          width: 1.4,
                        ),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white,
                          width: 2.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 9,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: UnitDropdown(
                    key: const Key('source_unit_dropdown'),
                    value: widget.sourceUnit,
                    items: widget.availableUnits,
                    language: widget.language,
                    textColor: Colors.white,
                    dropdownBackgroundColor: widget.dropdownSurfaceColor,
                    dropdownItemTextColor: Colors.white,
                    semanticLabel:
                        isId ? 'Satuan asal' : 'Source measurement unit',
                    onChanged: widget.onSourceUnitChanged,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 20,
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              child: statusNotice == null
                  ? const SizedBox.shrink()
                  : Align(
                      key: ValueKey<String>(statusNotice),
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Icon(
                            widget.result.hasError
                                ? Icons.error_outline_rounded
                                : Icons.info_outline_rounded,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.94),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              statusNotice,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.94),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}
