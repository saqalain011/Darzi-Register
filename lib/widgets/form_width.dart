import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// Full-width form wrapper.
///
/// On phones fields span the whole screen minus the 16 dp directional margin.
/// Only wide screens (tablets) get a centred 560 dp maximum width.
class FormWidth extends StatelessWidget {
  const FormWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Widget form = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.formHorizontalPadding,
      ),
      child: child,
    );

    if (MediaQuery.sizeOf(context).width <= AppSpacing.tabletBreakpoint) {
      return form;
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.formMaxWidth),
        child: form,
      ),
    );
  }
}
