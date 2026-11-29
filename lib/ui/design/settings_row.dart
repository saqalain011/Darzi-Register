import 'package:flutter/material.dart';

import 'app_icons.dart';
import 'design_tokens.dart';

/// A grouped settings row with a tinted 32dp icon tile and optional trailing.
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
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? below;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color titleColor = enabled
        ? colors.onSurface
        : colors.onSurfaceVariant;
    final Color iconColor = enabled ? colors.primary : colors.onSurfaceVariant;
    final Color tileColor = enabled
        ? DesignTokens.tint(context)
        : colors.surfaceContainerHighest;

    final Widget content = Row(
      children: <Widget>[
        Container(
          width: DesignTokens.iconTileSize,
          height: DesignTokens.iconTileSize,
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
          ),
          child: Center(
            child: Icon(icon, size: DesignTokens.iconSize, color: iconColor),
          ),
        ),
        const SizedBox(width: DesignTokens.space1 + 4),
        Expanded(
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
        ),
        const SizedBox(width: DesignTokens.space1),
        trailing ??
            Icon(
              AppIcons.chevron(context),
              size: DesignTokens.chevronSize,
              color: colors.onSurfaceVariant,
            ),
      ],
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        highlightColor: colors.primary.withValues(alpha: 0.08),
        splashColor: colors.primary.withValues(alpha: 0.12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DesignTokens.rowMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: DesignTokens.space2,
              end: DesignTokens.space2,
              top: DesignTokens.space1,
              bottom: DesignTokens.space1,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
