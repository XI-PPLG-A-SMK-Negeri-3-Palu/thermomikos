import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

class DropdownMenuOption<T> {
  const DropdownMenuOption({
    required this.value,
    required this.label,
    this.trailing,
  });

  final T value;
  final String label;
  final String? trailing;
}

Future<T?> showAnimatedDropdownMenu<T>({
  required BuildContext context,
  required GlobalKey anchorKey,
  required List<DropdownMenuOption<T>> options,
  required T selectedValue,
  required Color backgroundColor,
  required Color textColor,
  double minWidth = 176,
  bool alignCenter = false,
}) {
  final RenderBox? renderBox =
      anchorKey.currentContext?.findRenderObject() as RenderBox?;
  if (renderBox == null || !renderBox.hasSize) {
    return Future<T?>.value(null);
  }

  final Offset origin = renderBox.localToGlobal(Offset.zero);
  final Size triggerSize = renderBox.size;
  final Size screenSize = MediaQuery.sizeOf(context);
  final EdgeInsets safePadding = MediaQuery.paddingOf(context);

  final double menuWidth = math.max(minWidth, triggerSize.width);
  const double edgeMargin = 12.0;

  double left = alignCenter
      ? origin.dx + (triggerSize.width - menuWidth) / 2
      : origin.dx;
  left = left.clamp(
    edgeMargin,
    math.max(edgeMargin, screenSize.width - menuWidth - edgeMargin),
  );

  final double estimatedHeight = math.min(280.0, options.length * 46.0 + 16.0);
  final double spaceBelow =
      screenSize.height - safePadding.bottom - (origin.dy + triggerSize.height) - edgeMargin;
  final bool openUpward =
      spaceBelow < estimatedHeight && origin.dy - safePadding.top > spaceBelow;

  final double top = openUpward
      ? math.max(
          safePadding.top + edgeMargin,
          origin.dy - estimatedHeight - 6,
        )
      : math.min(
          origin.dy + triggerSize.height + 6,
          screenSize.height - safePadding.bottom - estimatedHeight - edgeMargin,
        );

  final bool isDarkSurface = backgroundColor.computeLuminance() < 0.5;
  final Color selectedTileColor = isDarkSurface
      ? Colors.white.withValues(alpha: 0.16)
      : AppTheme.subtleInk.withValues(alpha: 0.06);
  final Color borderColor = isDarkSurface
      ? Colors.white.withValues(alpha: 0.16)
      : AppTheme.hairline;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.08),
    transitionDuration: AppMotion.unitSwitch,
    pageBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      return Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            width: menuWidth,
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 280),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: options.map((DropdownMenuOption<T> option) {
                      final bool isSelected = option.value == selectedValue;
                      return Material(
                        color: isSelected
                            ? selectedTileColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: () => Navigator.of(dialogContext).pop(option.value),
                          borderRadius: BorderRadius.circular(10),
                          splashColor: textColor.withValues(alpha: 0.12),
                          highlightColor: textColor.withValues(alpha: 0.06),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    option.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: textColor.withValues(
                                        alpha: isSelected ? 1.0 : 0.84,
                                      ),
                                      fontSize: 14.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                                if (option.trailing != null) ...[
                                  const SizedBox(width: 8),
                                  Text(
                                    option.trailing!,
                                    style: TextStyle(
                                      color: textColor.withValues(alpha: 0.62),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(growable: false),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final Animation<double> curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.emphasized,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: Offset(0, openUpward ? 0.03 : -0.03),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            alignment: openUpward ? Alignment.bottomCenter : Alignment.topCenter,
            child: child,
          ),
        ),
      );
    },
  );
}
