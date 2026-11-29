import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// Keeps form fields centered and comfortably inset from the screen edges.
class FormWidth extends StatelessWidget {
  const FormWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.formMaxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.formHorizontalPadding,
          ),
          child: child,
        ),
      ),
    );
  }
}
