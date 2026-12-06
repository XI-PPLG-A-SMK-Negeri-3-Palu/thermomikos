import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/measurement_unit.dart';
import 'animated_dropdown_menu.dart';

class UnitDropdown extends StatefulWidget {
  const UnitDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.language,
    required this.textColor,
    required this.dropdownBackgroundColor,
    required this.dropdownItemTextColor,
    required this.semanticLabel,
    required this.onChanged,
  });

  final MeasurementUnit value;
  final List<MeasurementUnit> items;
  final AppLanguage language;
  final Color textColor;
  final Color dropdownBackgroundColor;
  final Color dropdownItemTextColor;
  final String semanticLabel;
  final ValueChanged<MeasurementUnit> onChanged;

  @override
  State<UnitDropdown> createState() => _UnitDropdownState();
}

class _UnitDropdownState extends State<UnitDropdown> {
  final GlobalKey _anchorKey = GlobalKey();
  bool _isOpen = false;

  Future<void> _openMenu() async {
    FocusScope.of(context).unfocus();
    setState(() => _isOpen = true);

    final MeasurementUnit? selected =
        await showAnimatedDropdownMenu<MeasurementUnit>(
      context: context,
      anchorKey: _anchorKey,
      selectedValue: widget.value,
      backgroundColor: widget.dropdownBackgroundColor,
      textColor: widget.dropdownItemTextColor,
      minWidth: 184,
      options: widget.items
          .map(
            (MeasurementUnit unit) => DropdownMenuOption<MeasurementUnit>(
              value: unit,
              label: unit.label(widget.language),
              trailing: unit.symbol,
            ),
          )
          .toList(growable: false),
    );

    if (mounted) {
      setState(() => _isOpen = false);
      if (selected != null && selected != widget.value) {
        widget.onChanged(selected);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String activeLabel = widget.value.label(widget.language);

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: _anchorKey,
          onTap: _openMenu,
          borderRadius: BorderRadius.circular(10),
          splashColor: widget.textColor.withValues(alpha: 0.14),
          highlightColor: widget.textColor.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Row(
              children: [
                AnimatedRotation(
                  turns: _isOpen ? 0.5 : 0.0,
                  duration: AppMotion.unitSwitch,
                  curve: AppMotion.emphasized,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: widget.textColor,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppMotion.fast,
                    switchInCurve: AppMotion.standard,
                    switchOutCurve: AppMotion.standard,
                    layoutBuilder:
                        (Widget? currentChild, List<Widget> previousChildren) {
                      return Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    child: Text(
                      activeLabel,
                      key: ValueKey<String>(activeLabel),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: widget.textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
