import 'package:flutter/material.dart';

import 'app_icons.dart';
import 'design_tokens.dart';

/// A grouped settings row with a tinted 32dp icon tile and an end-aligned
/// trailing group (value + chevron). All paddings/alignments are directional.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.below,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.minHeight = DesignTokens.rowMinHeight,
    this.danger = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? below;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final double minHeight;
  final bool danger;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color titleColor = danger
        ? colors.error
        : enabled
        ? colors.onSurface
        : colors.onSurfaceVariant;
    final Color iconColor = danger
        ? colors.error
        : enabled
        ? colors.primary
        : colors.onSurfaceVariant;
    final Color tileColor = danger
        ? colors.errorContainer
        : enabled
        ? DesignTokens.tint(context)
        : colors.surfaceContainerHighest;

    final Widget label = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DesignTokens.rowTitle(titleColor),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DesignTokens.rowSubtitle(colors.onSurfaceVariant),
            ),
          ],
          if (below != null) ...<Widget>[
            const SizedBox(height: DesignTokens.space1),
            below!,
          ],
        ],
      ),
    );

    final Widget end = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (trailing != null) ...<Widget>[
          Flexible(child: trailing!),
          const SizedBox(width: DesignTokens.space1),
        ],
        if (showChevron)
          Icon(
            AppIcons.chevron(context),
            size: DesignTokens.chevronSize,
            color: colors.onSurfaceVariant,
          ),
      ],
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // At large text scales a long value can be wider than the row. Cap the
        // end group so the title keeps its space and the value ellipsizes.
        final double maxEnd = constraints.hasBoundedWidth
            ? constraints.maxWidth * 0.5
            : double.infinity;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            highlightColor: colors.primary.withValues(alpha: 0.08),
            splashColor: colors.primary.withValues(alpha: 0.12),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: DesignTokens.space2,
                ).copyWith(top: DesignTokens.space1, bottom: DesignTokens.space1),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: DesignTokens.iconTileSize,
                      height: DesignTokens.iconTileSize,
                      decoration: BoxDecoration(
                        color: tileColor,
                        borderRadius: BorderRadius.circular(
                          DesignTokens.iconTileRadius,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          icon,
                          size: DesignTokens.iconSize,
                          color: iconColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: DesignTokens.space1 + 4),
                    label,
                    const SizedBox(width: DesignTokens.space1),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxEnd),
                      child: end,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
