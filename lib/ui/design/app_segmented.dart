import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets/app_spacing.dart';
import 'design_tokens.dart';

/// Compact equal-width segmented control with a 200ms selection animation.
class AppSegmented extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: DesignTokens.track(context),
        borderRadius: BorderRadius.circular(AppSpacing.fieldRadius),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: <Widget>[
          for (int index = 0; index < options.length; index++) ...<Widget>[
            Expanded(
              child: AnimatedContainer(
                duration: DesignTokens.motion,
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: index == selectedIndex
                      ? (dark ? colors.surfaceContainerHigh : AppTheme.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    DesignTokens.iconTileRadius,
                  ),
                  border: index == selectedIndex
                      ? Border.all(color: colors.outlineVariant)
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onChanged(index),
                    borderRadius: BorderRadius.circular(
                      DesignTokens.iconTileRadius,
                    ),
                    child: SizedBox(
                      height: 32,
                      child: Center(
                        child: Text(
                          options[index],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: index == selectedIndex
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: index == selectedIndex
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
