import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/conversion_result.dart';
import '../../domain/models/measurement_unit.dart';
import 'unit_dropdown.dart';

class OutputPane extends StatefulWidget {
  const OutputPane({
    super.key,
    required this.rawInput,
    required this.result,
    required this.showStatusNotice,
    required this.targetUnit,
    required this.availableUnits,
    required this.language,
    required this.accentColor,
    required this.accentLabelColor,
    required this.onInputChanged,
    required this.onClearInput,
    required this.onTargetUnitChanged,
  });

  final String rawInput;
  final ConversionResult result;
  final bool showStatusNotice;
  final MeasurementUnit targetUnit;
  final List<MeasurementUnit> availableUnits;
  final AppLanguage language;
  final Color accentColor;
  final Color accentLabelColor;
  final ValueChanged<String> onInputChanged;
  final VoidCallback onClearInput;
  final ValueChanged<MeasurementUnit> onTargetUnitChanged;

  @override
  State<OutputPane> createState() => _OutputPaneState();
}

class _OutputPaneState extends State<OutputPane> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.rawInput);
  }

  @override
  void didUpdateWidget(covariant OutputPane oldWidget) {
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
    final bool isId = widget.language == AppLanguage.id;
    final bool isMuted = !widget.result.isValid && !widget.showStatusNotice;
    final bool hasInput = widget.rawInput.isNotEmpty;
    final String? statusNotice = _statusMessage();
    final double fontSize = _fontSizeFor(widget.rawInput);

    final Color textColor = isMuted
        ? AppTheme.mutedSlate.withValues(alpha: 0.45)
        : widget.accentColor;

    final String footerText = widget.result.status == ConversionStatus.empty
        ? (isId
            ? 'Masukkan angka untuk mengonversi'
            : 'Enter a number to convert')
        : widget.result.formulaHint;

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 36, 26, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 11,
                child: Semantics(
                  label: isId
                      ? 'Nilai satuan tujuan'
                      : 'Target unit numeric value',
                  textField: true,
                  child: TextField(
                    key: const Key('bottom_numeric_input_field'),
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
                    cursorColor: widget.accentColor,
                    cursorWidth: 2,
                    style: TextStyle(
                      color: textColor,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                      height: 1.15,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.only(bottom: 8, top: 4),
                      hintText: '0',
                      hintStyle: TextStyle(
                        color: AppTheme.mutedSlate.withValues(alpha: 0.35),
                        fontSize: 42,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                      suffixIconConstraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      suffixIcon: AnimatedSwitcher(
                        duration: AppMotion.fast,
                        child: hasInput
                            ? IconButton(
                                key: const Key('clear_bottom_input_button'),
                                onPressed: widget.onClearInput,
                                tooltip: isId ? 'Hapus input' : 'Clear input',
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                  color: widget.accentColor
                                      .withValues(alpha: 0.7),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: isMuted
                              ? AppTheme.hairline
                              : widget.accentColor.withValues(alpha: 0.55),
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: widget.accentColor,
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
                    key: const Key('target_unit_dropdown'),
                    value: widget.targetUnit,
                    items: widget.availableUnits,
                    language: widget.language,
                    textColor: widget.accentLabelColor,
                    dropdownBackgroundColor: Colors.white,
                    dropdownItemTextColor: AppTheme.subtleInk,
                    semanticLabel:
                        isId ? 'Satuan tujuan' : 'Target measurement unit',
                    onChanged: widget.onTargetUnitChanged,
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
                            color: widget.accentColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              statusNotice,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: widget.accentColor,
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
          const Spacer(flex: 3),
          Text(
            key: const Key('formula_hint_text'),
            footerText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.mutedSlate,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
