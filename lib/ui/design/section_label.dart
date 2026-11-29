import 'package:flutter/material.dart';

import '../../widgets/app_spacing.dart';
import 'design_tokens.dart';

/// Muted sentence-case caption above a grouped card.
class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.listHorizontalPadding,
        vertical: DesignTokens.space1,
      ),
      child: Text(
        text,
        textAlign: TextAlign.start,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DesignTokens.sectionLabel(colors.onSurfaceVariant),
      ),
    );
  }
}
