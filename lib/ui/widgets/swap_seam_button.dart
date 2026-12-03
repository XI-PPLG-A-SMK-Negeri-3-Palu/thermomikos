import 'package:flutter/material.dart';

/// Floating rounded-square button straddling the split boundary to swap units.
class SwapSeamButton extends StatelessWidget {
  const SwapSeamButton({
    super.key,
    required this.accentColor,
    required this.swapRevision,
    required this.tooltip,
    required this.onPressed,
  });

  final Color accentColor;
  final int swapRevision;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.05),
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              key: const Key('swap_units_button'),
              onTap: onPressed,
              borderRadius: BorderRadius.circular(10),
              splashColor: accentColor.withValues(alpha: 0.14),
              highlightColor: accentColor.withValues(alpha: 0.08),
              child: Center(
                child: AnimatedRotation(
                  turns: swapRevision * 0.5,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    Icons.swap_vert_rounded,
                    size: 24,
                    color: accentColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
