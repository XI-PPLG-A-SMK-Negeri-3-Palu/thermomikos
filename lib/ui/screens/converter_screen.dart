import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../state/converter_controller.dart';
import '../widgets/converter_header.dart';
import '../widgets/input_pane.dart';
import '../widgets/output_pane.dart';
import '../widgets/preferences_sheet.dart';
import '../widgets/swap_seam_button.dart';

/// Main dual-tone split-canvas converter screen.
class ConverterScreen extends StatelessWidget {
  const ConverterScreen({
    super.key,
    required this.controller,
    this.displayDate,
  });

  final ConverterController controller;

  /// Optional date override for deterministic tests.
  final DateTime? displayDate;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final ConverterPalette palette =
            ConverterPalette.forCategory(controller.category);

        return Scaffold(
          body: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isWideViewport = constraints.maxWidth >= 600;
              if (!isWideViewport) {
                return _ResponsiveSplitSurface(
                  controller: controller,
                  palette: palette,
                  displayDate: displayDate,
                  isFramedCard: false,
                  availableHeight: constraints.maxHeight,
                );
              }

              final double cardHeight = math.min(
                740.0,
                math.max(460.0, constraints.maxHeight - 48.0),
              );

              return AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      palette.backdropStart,
                      palette.backdropEnd,
                    ],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, constraints.maxHeight - 48.0),
                    ),
                    child: Center(
                      child: Container(
                        width: 410,
                        height: cardHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: palette.accent.withValues(alpha: 0.14),
                              blurRadius: 42,
                              offset: const Offset(0, 18),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _ResponsiveSplitSurface(
                          controller: controller,
                          palette: palette,
                          displayDate: displayDate,
                          isFramedCard: true,
                          availableHeight: cardHeight,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ResponsiveSplitSurface extends StatelessWidget {
  const _ResponsiveSplitSurface({
    required this.controller,
    required this.palette,
    required this.isFramedCard,
    required this.availableHeight,
    this.displayDate,
  });

  final ConverterController controller;
  final ConverterPalette palette;
  final bool isFramedCard;
  final double availableHeight;
  final DateTime? displayDate;

  @override
  Widget build(BuildContext context) {
    final double topSafeInset =
        isFramedCard ? 0 : MediaQuery.paddingOf(context).top;
    final double bottomSafeInset =
        isFramedCard ? 0 : MediaQuery.paddingOf(context).bottom;

    // Ensure notched phones and soft keyboards never cause a vertical overflow.
    final double minInteractiveHeight = 460.0 + topSafeInset + bottomSafeInset;
    if (availableHeight < minInteractiveHeight) {
      return SingleChildScrollView(
        child: SizedBox(
          height: minInteractiveHeight,
          child: _buildSplitBody(
            context,
            minInteractiveHeight,
            topSafeInset: topSafeInset,
            bottomSafeInset: bottomSafeInset,
          ),
        ),
      );
    }
    return _buildSplitBody(
      context,
      availableHeight,
      topSafeInset: topSafeInset,
      bottomSafeInset: bottomSafeInset,
    );
  }

  Widget _buildSplitBody(
    BuildContext context,
    double totalHeight, {
    required double topSafeInset,
    required double bottomSafeInset,
  }) {
    final double contentHeight = totalHeight - topSafeInset - bottomSafeInset;
    final double topHeight =
        topSafeInset + (contentHeight * 0.48).roundToDouble();
    final double bottomHeight = totalHeight - topHeight;
    final bool isId = controller.language == AppLanguage.id;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Stack(
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                height: topHeight,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      palette.gradientStart,
                      palette.gradientEnd,
                    ],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: topSafeInset),
                  child: InputPane(
                    rawInput: controller.rawInput,
                    sourceUnit: controller.sourceUnit,
                    availableUnits: controller.availableUnits,
                    language: controller.language,
                    result: controller.result,
                    dropdownSurfaceColor: palette.dropdownSurface,
                    header: ConverterHeader(
                      category: controller.category,
                      language: controller.language,
                      dropdownBackgroundColor: palette.dropdownSurface,
                      displayDate: displayDate,
                      onCategoryChanged: controller.setCategory,
                      onOpenPreferences: () => PreferencesSheet.show(
                        context,
                        controller: controller,
                      ),
                    ),
                    onInputChanged: controller.setRawInput,
                    onSourceUnitChanged: controller.setSourceUnit,
                  ),
                ),
              ),
              Container(
                height: bottomHeight,
                width: double.infinity,
                color: AppTheme.surfaceWhite,
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottomSafeInset),
                  child: OutputPane(
                    result: controller.result,
                    targetUnit: controller.targetUnit,
                    availableUnits: controller.availableUnits,
                    language: controller.language,
                    accentColor: palette.accent,
                    accentLabelColor: palette.accentLabel,
                    onTargetUnitChanged: controller.setTargetUnit,
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: topHeight - 24,
            right: 26,
            child: SwapSeamButton(
              accentColor: palette.accent,
              swapRevision: controller.swapRevision,
              tooltip: isId
                  ? 'Tukar satuan asal dan tujuan'
                  : 'Swap source and target units',
              onPressed: controller.swapUnits,
            ),
          ),
        ],
      ),
    );
  }
}
