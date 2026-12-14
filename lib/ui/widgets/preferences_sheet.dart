import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/conversion_category.dart';
import '../../domain/models/conversion_result.dart';
import '../../domain/services/converter_engine.dart';
import '../../state/converter_controller.dart';

class PreferencesSheet extends StatelessWidget {
  const PreferencesSheet({
    super.key,
    required this.controller,
  });

  final ConverterController controller;

  static Future<void> show(
    BuildContext context, {
    required ConverterController controller,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 460),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PreferencesSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final bool isId = controller.language == AppLanguage.id;
        final ConverterPalette palette =
            ConverterPalette.forCategory(controller.category);
        final bool isTopActive = controller.activeField == ActiveField.top;
        final String genericFormula = ConverterEngine.genericFormula(
          from: isTopActive ? controller.sourceUnit : controller.targetUnit,
          to: isTopActive ? controller.targetUnit : controller.sourceUnit,
        );

        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.hairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      isId ? 'Pengaturan Konverter' : 'Converter Settings',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                      color: AppTheme.mutedSlate,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionLabel(label: isId ? 'Kategori' : 'Category'),
                const SizedBox(height: 8),
                SegmentedButton<ConversionCategory>(
                  key: const Key('category_segmented_button'),
                  showSelectedIcon: false,
                  style: _segmentedStyle(palette.accent),
                  segments: ConversionCategory.values.map((c) {
                    return ButtonSegment<ConversionCategory>(
                      value: c,
                      label: Text(c.label(controller.language)),
                    );
                  }).toList(growable: false),
                  selected: {controller.category},
                  onSelectionChanged: (Set<ConversionCategory> selection) {
                    controller.setCategory(selection.first);
                  },
                ),
                const SizedBox(height: 16),
                _SectionLabel(label: isId ? 'Presisi Desimal' : 'Decimal Precision'),
                const SizedBox(height: 8),
                SegmentedButton<PrecisionMode>(
                  key: const Key('precision_segmented_button'),
                  showSelectedIcon: false,
                  style: _segmentedStyle(palette.accent),
                  segments: [
                    const ButtonSegment<PrecisionMode>(
                      value: PrecisionMode.auto,
                      label: Text('Auto'),
                    ),
                    ButtonSegment<PrecisionMode>(
                      value: PrecisionMode.twoDecimals,
                      label: Text(isId ? '2 Desimal' : '2 Decimals'),
                    ),
                    ButtonSegment<PrecisionMode>(
                      value: PrecisionMode.fourDecimals,
                      label: Text(isId ? '4 Desimal' : '4 Decimals'),
                    ),
                  ],
                  selected: {controller.precision},
                  onSelectionChanged: (Set<PrecisionMode> selection) {
                    controller.setPrecision(selection.first);
                  },
                ),
                const SizedBox(height: 16),
                _SectionLabel(label: isId ? 'Bahasa' : 'Language'),
                const SizedBox(height: 8),
                SegmentedButton<AppLanguage>(
                  key: const Key('language_segmented_button'),
                  showSelectedIcon: false,
                  style: _segmentedStyle(palette.accent),
                  segments: AppLanguage.values.map((lang) {
                    return ButtonSegment<AppLanguage>(
                      value: lang,
                      label: Text(lang.displayName),
                    );
                  }).toList(growable: false),
                  selected: {controller.language},
                  onSelectionChanged: (Set<AppLanguage> selection) {
                    controller.setLanguage(selection.first);
                  },
                ),
                const SizedBox(height: 18),
                AnimatedContainer(
                  duration: AppMotion.theme,
                  curve: AppMotion.standard,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.functions_rounded,
                        size: 18,
                        color: palette.accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          genericFormula,
                          style: const TextStyle(
                            color: AppTheme.subtleInk,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ButtonStyle _segmentedStyle(Color accent) {
    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return AppTheme.subtleInk;
        },
      ),
      backgroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return accent;
          }
          return Colors.white;
        },
      ),
      side: WidgetStateProperty.all(
        const BorderSide(color: AppTheme.hairline),
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: AppTheme.mutedSlate,
      ),
    );
  }
}
