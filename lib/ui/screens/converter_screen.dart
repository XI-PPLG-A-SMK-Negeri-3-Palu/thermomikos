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

class ConverterScreen extends StatelessWidget {
  const ConverterScreen({
    super.key,
    required this.controller,
  });

  final ConverterController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final ConverterPalette palette =
            ConverterPalette.forCategory(controller.category);

        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool isWideViewport = constraints.maxWidth >= 600;
              if (!isWideViewport) {
                return _ResponsiveSplitSurface(
                  controller: controller,
                  palette: palette,
                  isFramedCard: false,
                  availableHeight: constraints.maxHeight,
                );
              }

              final double cardHeight = math.min(
                740.0,
                math.max(460.0, constraints.maxHeight - 48.0),
              );

              return AnimatedContainer(
                duration: AppMotion.theme,
                curve: AppMotion.standard,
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
                      child: SizedBox(
                        width: 410,
                        height: cardHeight,
                        child: AnimatedContainer(
                          duration: AppMotion.theme,
                          curve: AppMotion.standard,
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
                            isFramedCard: true,
                            availableHeight: cardHeight,
                          ),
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
  });

  final ConverterController controller;
  final ConverterPalette palette;
  final bool isFramedCard;
  final double availableHeight;

  @override
  Widget build(BuildContext context) {
    final double topSafeInset =
        isFramedCard ? 0 : MediaQuery.paddingOf(context).top;
    final double bottomSafeInset =
        isFramedCard ? 0 : MediaQuery.paddingOf(context).bottom;

    final double minInteractiveHeight = 420.0 + topSafeInset + bottomSafeInset;
    final double totalHeight = math.max(availableHeight, minInteractiveHeight);
    final bool needsScroll = availableHeight < minInteractiveHeight;

    final double contentHeight = totalHeight - topSafeInset - bottomSafeInset;
    final double topHeight =
        topSafeInset + (contentHeight * 0.45).roundToDouble();
    final double bottomHeight = totalHeight - topHeight;
    final bool isId = controller.language == AppLanguage.id;

    return SingleChildScrollView(
      physics: needsScroll
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      child: SizedBox(
        height: totalHeight,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: topHeight,
                    width: double.infinity,
                    child: AnimatedContainer(
                      duration: AppMotion.theme,
                      curve: AppMotion.standard,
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
                          rawInput: controller.topInput,
                          sourceUnit: controller.sourceUnit,
                          availableUnits: controller.availableUnits,
                          language: controller.language,
                          result: controller.result,
                          showStatusNotice:
                              controller.activeField == ActiveField.top,
                          dropdownSurfaceColor: palette.dropdownSurface,
                          header: ConverterHeader(
                            category: controller.category,
                            language: controller.language,
                            dropdownBackgroundColor: palette.dropdownSurface,
                            onCategoryChanged: controller.setCategory,
                            onOpenPreferences: () => PreferencesSheet.show(
                              context,
                              controller: controller,
                            ),
                          ),
                          onInputChanged: controller.setTopInput,
                          onClearInput: controller.clearInput,
                          onSourceUnitChanged: controller.setSourceUnit,
                        ),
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
                        rawInput: controller.bottomInput,
                        result: controller.result,
                        showStatusNotice:
                            controller.activeField == ActiveField.bottom,
                        targetUnit: controller.targetUnit,
                        availableUnits: controller.availableUnits,
                        language: controller.language,
                        accentColor: palette.accent,
                        accentLabelColor: palette.accentLabel,
                        onInputChanged: controller.setBottomInput,
                        onClearInput: controller.clearInput,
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
                  tooltip: isId
                      ? 'Tukar satuan asal dan tujuan'
                      : 'Swap source and target units',
                  onPressed: controller.swapUnits,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
