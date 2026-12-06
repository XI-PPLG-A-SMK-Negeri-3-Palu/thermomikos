import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

class SwapSeamButton extends StatefulWidget {
  const SwapSeamButton({
    super.key,
    required this.accentColor,
    required this.tooltip,
    required this.onPressed,
  });

  final Color accentColor;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<SwapSeamButton> createState() => _SwapSeamButtonState();
}

class _SwapSeamButtonState extends State<SwapSeamButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: AnimatedScale(
          scale: _isPressed ? 0.94 : 1.0,
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          child: AnimatedContainer(
            duration: AppMotion.theme,
            curve: AppMotion.standard,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.05),
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.accentColor.withValues(alpha: 0.2),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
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
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: const Key('swap_units_button'),
                onTap: widget.onPressed,
                onTapDown: (_) => _setPressed(true),
                onTapUp: (_) => _setPressed(false),
                onTapCancel: () => _setPressed(false),
                borderRadius: BorderRadius.circular(12),
                splashColor: widget.accentColor.withValues(alpha: 0.14),
                highlightColor: widget.accentColor.withValues(alpha: 0.08),
                child: Center(
                  child: Icon(
                    Icons.swap_vert_rounded,
                    size: 24,
                    color: widget.accentColor,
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
