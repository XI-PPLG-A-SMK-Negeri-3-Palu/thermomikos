import 'dart:async';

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
    required this.result,
    required this.targetUnit,
    required this.availableUnits,
    required this.language,
    required this.accentColor,
    required this.accentLabelColor,
    required this.onTargetUnitChanged,
  });

  final ConversionResult result;
  final MeasurementUnit targetUnit;
  final List<MeasurementUnit> availableUnits;
  final AppLanguage language;
  final Color accentColor;
  final Color accentLabelColor;
  final ValueChanged<MeasurementUnit> onTargetUnitChanged;

  @override
  State<OutputPane> createState() => _OutputPaneState();
}

class _OutputPaneState extends State<OutputPane> {
  bool _recentlyCopied = false;
  Timer? _copiedResetTimer;

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyResult(BuildContext context) async {
    if (!widget.result.isValid) return;
    await Clipboard.setData(ClipboardData(text: widget.result.formattedOutput));
    if (!context.mounted) return;

    _copiedResetTimer?.cancel();
    setState(() => _recentlyCopied = true);
    _copiedResetTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _recentlyCopied = false);
      }
    });

    final String copiedText = widget.language == AppLanguage.id
        ? 'Hasil disalin: ${widget.result.formattedOutput} ${widget.targetUnit.symbol}'
        : 'Copied: ${widget.result.formattedOutput} ${widget.targetUnit.symbol}';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Text(copiedText),
          duration: const Duration(milliseconds: 1600),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bool isId = widget.language == AppLanguage.id;
    final bool isMuted = !widget.result.isValid;
    final Color outputColor = isMuted
        ? AppTheme.mutedSlate.withValues(alpha: 0.45)
        : widget.accentColor;
    final Color underlineColor = isMuted
        ? AppTheme.hairline
        : widget.accentColor.withValues(alpha: 0.65);

    final String footerText = widget.result.status == ConversionStatus.empty
        ? (isId
            ? 'Masukkan angka untuk mengonversi'
            : 'Enter a number to convert')
        : widget.result.formulaHint;

    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 28, 26, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(flex: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 11,
                child: Semantics(
                  liveRegion: true,
                  label: isId
                      ? 'Hasil konversi: ${widget.result.formattedOutput} ${widget.targetUnit.label(widget.language)}'
                      : 'Converted value: ${widget.result.formattedOutput} ${widget.targetUnit.label(widget.language)}',
                  child: Tooltip(
                    message: widget.result.isValid
                        ? (isId
                            ? 'Ketuk untuk menyalin hasil'
                            : 'Tap to copy result')
                        : '',
                    child: InkWell(
                      key: const Key('copy_output_area'),
                      onTap: widget.result.isValid
                          ? () => _copyResult(context)
                          : null,
                      borderRadius: BorderRadius.circular(6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 52,
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: AnimatedSwitcher(
                                  duration: AppMotion.unitSwitch,
                                  switchInCurve: AppMotion.standard,
                                  switchOutCurve: AppMotion.standard,
                                  transitionBuilder: (
                                    Widget child,
                                    Animation<double> animation,
                                  ) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.14),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    widget.result.formattedOutput,
                                    key: ValueKey<String>(
                                      '${widget.result.formattedOutput}_${outputColor.toARGB32()}',
                                    ),
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: outputColor,
                                      fontSize: 42,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FontStyle.italic,
                                      height: 1.15,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AnimatedContainer(
                            duration: AppMotion.unitSwitch,
                            curve: AppMotion.standard,
                            height: 1.5,
                            color: underlineColor,
                          ),
                        ],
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
          const Spacer(flex: 3),
          Row(
            children: [
              Expanded(
                child: Text(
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
              ),
              if (widget.result.isValid)
                IconButton(
                  key: const Key('copy_output_button'),
                  onPressed: () => _copyResult(context),
                  icon: AnimatedSwitcher(
                    duration: AppMotion.fast,
                    switchInCurve: AppMotion.standard,
                    child: Icon(
                      _recentlyCopied
                          ? Icons.check_rounded
                          : Icons.content_copy_rounded,
                      key: ValueKey<bool>(_recentlyCopied),
                      size: 16,
                      color: _recentlyCopied
                          ? widget.accentColor
                          : AppTheme.mutedSlate.withValues(alpha: 0.85),
                    ),
                  ),
                  tooltip: isId ? 'Salin hasil' : 'Copy result',
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
