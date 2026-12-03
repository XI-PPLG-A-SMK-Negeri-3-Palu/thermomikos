import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/conversion_result.dart';
import '../../domain/models/measurement_unit.dart';
import 'unit_dropdown.dart';

/// Lower white pane displaying the converted output, target unit, and formula hint.
class OutputPane extends StatelessWidget {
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

  Future<void> _copyResult(BuildContext context) async {
    if (!result.isValid) return;
    await Clipboard.setData(ClipboardData(text: result.formattedOutput));
    if (!context.mounted) return;
    final String copiedText = language == AppLanguage.id
        ? 'Hasil disalin: ${result.formattedOutput} ${targetUnit.symbol}'
        : 'Copied: ${result.formattedOutput} ${targetUnit.symbol}';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(copiedText),
          duration: const Duration(milliseconds: 1600),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bool isId = language == AppLanguage.id;
    final bool isMuted = !result.isValid;
    final Color outputColor =
        isMuted ? AppTheme.mutedSlate.withValues(alpha: 0.45) : accentColor;
    final Color underlineColor =
        isMuted ? AppTheme.hairline : accentColor.withValues(alpha: 0.65);

    final String footerText = result.status == ConversionStatus.empty
        ? (isId ? 'Masukkan angka untuk mengonversi' : 'Enter a number to convert')
        : result.formulaHint;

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
                      ? 'Hasil konversi: ${result.formattedOutput} ${targetUnit.label(language)}'
                      : 'Converted value: ${result.formattedOutput} ${targetUnit.label(language)}',
                  child: Tooltip(
                    message: result.isValid
                        ? (isId ? 'Ketuk untuk menyalin hasil' : 'Tap to copy result')
                        : '',
                    child: InkWell(
                      key: const Key('copy_output_area'),
                      onTap: result.isValid ? () => _copyResult(context) : null,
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
                                child: Text(
                                  key: const Key('conversion_output_text'),
                                  result.formattedOutput,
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
                          const SizedBox(height: 8),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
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
                    value: targetUnit,
                    items: availableUnits,
                    language: language,
                    textColor: accentLabelColor,
                    dropdownBackgroundColor: Colors.white,
                    dropdownItemTextColor: AppTheme.subtleInk,
                    semanticLabel:
                        isId ? 'Satuan tujuan' : 'Target measurement unit',
                    onChanged: onTargetUnitChanged,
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
              if (result.isValid)
                IconButton(
                  key: const Key('copy_output_button'),
                  onPressed: () => _copyResult(context),
                  icon: Icon(
                    Icons.content_copy_rounded,
                    size: 16,
                    color: AppTheme.mutedSlate.withValues(alpha: 0.85),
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
