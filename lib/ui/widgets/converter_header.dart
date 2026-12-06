import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/conversion_category.dart';

class ConverterHeader extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final IconData categoryIcon = category == ConversionCategory.temperature
        ? Icons.thermostat_rounded
        : Icons.straighten_rounded;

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
                    key: ValueKey<ConversionCategory>(category),
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            label: language == AppLanguage.id
                ? 'Pilih kategori konversi'
                : 'Select conversion category',
            child: DropdownButtonHideUnderline(
              child: DropdownButton<ConversionCategory>(
                key: const Key('category_dropdown'),
                value: category,
                dropdownColor: dropdownBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                elevation: 4,
                icon: const SizedBox.shrink(),
                iconSize: 0,
                onChanged: (ConversionCategory? next) {
                  if (next != null) {
                    onCategoryChanged(next);
                  }
                },
                selectedItemBuilder: (BuildContext context) {
                  return ConversionCategory.values.map((ConversionCategory c) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          c.label(language),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    );
                  }).toList(growable: false);
                },
                items: ConversionCategory.values.map((ConversionCategory c) {
                  final bool isSelected = c == category;
                  return DropdownMenuItem<ConversionCategory>(
                    value: c,
                    child: Text(
                      c.label(language),
                      style: TextStyle(
                        color: Colors.white.withValues(
                          alpha: isSelected ? 1.0 : 0.84,
                        ),
                        fontSize: 15,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Tooltip(
              message: language == AppLanguage.id
                  ? 'Preferensi & rumus'
                  : 'Preferences & formulas',
              child: InkWell(
                key: const Key('preferences_button'),
                onTap: onOpenPreferences,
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
