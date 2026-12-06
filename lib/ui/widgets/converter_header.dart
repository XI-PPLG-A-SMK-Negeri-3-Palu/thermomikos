import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/conversion_category.dart';
import 'animated_dropdown_menu.dart';

class ConverterHeader extends StatefulWidget {
  const ConverterHeader({
    super.key,
    required this.category,
    required this.language,
    required this.dropdownBackgroundColor,
    required this.onCategoryChanged,
    required this.onOpenPreferences,
  });

  final ConversionCategory category;
  final AppLanguage language;
  final Color dropdownBackgroundColor;
  final ValueChanged<ConversionCategory> onCategoryChanged;
  final VoidCallback onOpenPreferences;

  @override
  State<ConverterHeader> createState() => _ConverterHeaderState();
}

class _ConverterHeaderState extends State<ConverterHeader> {
  final GlobalKey _categoryAnchorKey = GlobalKey();
  bool _isCategoryOpen = false;

  Future<void> _openCategoryMenu() async {
    FocusScope.of(context).unfocus();
    setState(() => _isCategoryOpen = true);

    final ConversionCategory? selected =
        await showAnimatedDropdownMenu<ConversionCategory>(
      context: context,
      anchorKey: _categoryAnchorKey,
      selectedValue: widget.category,
      backgroundColor: widget.dropdownBackgroundColor,
      textColor: Colors.white,
      minWidth: 164,
      alignCenter: true,
      options: ConversionCategory.values
          .map(
            (ConversionCategory c) => DropdownMenuOption<ConversionCategory>(
              value: c,
              label: c.label(widget.language),
            ),
          )
          .toList(growable: false),
    );

    if (mounted) {
      setState(() => _isCategoryOpen = false);
      if (selected != null && selected != widget.category) {
        widget.onCategoryChanged(selected);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData categoryIcon =
        widget.category == ConversionCategory.temperature
            ? Icons.thermostat_rounded
            : Icons.straighten_rounded;
    final String categoryLabel = widget.category.label(widget.language);

    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Tooltip(
              message: 'Thermomikos',
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AnimatedSwitcher(
                  duration: AppMotion.unitSwitch,
                  switchInCurve: AppMotion.standard,
                  switchOutCurve: AppMotion.standard,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Icon(
                    categoryIcon,
                    key: ValueKey<ConversionCategory>(widget.category),
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: widget.language == AppLanguage.id
                ? 'Pilih kategori konversi'
                : 'Select conversion category',
            child: Container(
              key: _categoryAnchorKey,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('category_dropdown'),
                  onTap: _openCategoryMenu,
                  borderRadius: BorderRadius.circular(12),
                  splashColor: Colors.white.withValues(alpha: 0.16),
                  highlightColor: Colors.white.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedSwitcher(
                          duration: AppMotion.fast,
                          switchInCurve: AppMotion.standard,
                          switchOutCurve: AppMotion.standard,
                          child: Text(
                            categoryLabel,
                            key: ValueKey<String>(categoryLabel),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: _isCategoryOpen ? 0.5 : 0.0,
                          duration: AppMotion.unitSwitch,
                          curve: AppMotion.emphasized,
                          child: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Tooltip(
              message: widget.language == AppLanguage.id
                  ? 'Preferensi & rumus'
                  : 'Preferences & formulas',
              child: InkWell(
                key: const Key('preferences_button'),
                onTap: widget.onOpenPreferences,
                borderRadius: BorderRadius.circular(10),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: CustomPaint(
                      size: Size(20, 14),
                      painter: _AsymmetricMenuPainter(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AsymmetricMenuPainter extends CustomPainter {
  const _AsymmetricMenuPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    const double topY = 2;
    final double midY = size.height / 2;
    final double botY = size.height - 2;

    canvas.drawLine(const Offset(0, topY), Offset(size.width, topY), paint);
    canvas.drawLine(
      Offset(size.width * 0.28, midY),
      Offset(size.width, midY),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.56, botY),
      Offset(size.width, botY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
