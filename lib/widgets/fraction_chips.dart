import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/formatters.dart';

/// The three fraction options shown under a focused measurement field.
///
/// There is deliberately no "0" option.
class FractionChips extends StatelessWidget {
  const FractionChips({
    super.key,
    required this.step,
    required this.onSelected,
    this.selected,
  });

  final double step;
  final ValueChanged<double> onSelected;
  final double? selected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final int count = (1 / step).round();
    final List<double> fractions = List<double>.generate(
      count - 1,
      (int index) => (index + 1) * step,
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: <Widget>[
          for (final double fraction in fractions) ...<Widget>[
            if (fraction != fractions.first) const SizedBox(width: 4),
            Expanded(child: _chip(context, fraction, colors, theme, fractions)),
          ],
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    double fraction,
    ColorScheme colors,
    ThemeData theme,
    List<double> fractions,
  ) {
    final bool isSelected =
        selected != null && (selected! - fraction).abs() < 1e-9;

    return InkWell(
      onTap: () {
        onSelected(fraction);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40, minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (theme.brightness == Brightness.dark
                    ? colors.primaryContainer
                    : AppTheme.selectedChipTint)
              : colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Text(
          formatMeasurementText(fraction, step: step),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? colors.primary : colors.onSurface,
          ),
        ),
      ),
    );
  }
}
