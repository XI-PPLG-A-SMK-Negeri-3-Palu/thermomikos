import 'package:flutter/material.dart';

import '../../domain/models/app_language.dart';
import '../../domain/models/measurement_unit.dart';

/// Minimalist unit selector matching the reference's left-chevron dropdown style.
class UnitDropdown extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MeasurementUnit>(
          value: value,
          isExpanded: true,
          dropdownColor: dropdownBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          elevation: 4,
          icon: const SizedBox.shrink(),
          iconSize: 0,
          menuMaxHeight: 280,
          onChanged: (MeasurementUnit? next) {
            if (next != null) {
              onChanged(next);
            }
          },
          selectedItemBuilder: (BuildContext context) {
            return items.map((MeasurementUnit unit) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 20,
                      color: textColor,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        unit.label(language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(growable: false);
          },
          items: items.map((MeasurementUnit unit) {
            final bool isSelected = unit == value;
            return DropdownMenuItem<MeasurementUnit>(
              value: unit,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      unit.label(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: dropdownItemTextColor.withValues(
                          alpha: isSelected ? 1.0 : 0.82,
                        ),
                        fontSize: 15,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    unit.symbol,
                    style: TextStyle(
                      color: dropdownItemTextColor.withValues(alpha: 0.65),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }).toList(growable: false),
        ),
      ),
    );
  }
}
