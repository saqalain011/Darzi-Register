import 'package:flutter/material.dart';

/// Shared layout values. Change these once to adjust the whole app.
class AppSpacing {
  const AppSpacing._();

  /// Horizontal margin for lists and cards.
  static const double listHorizontalPadding = 16;

  /// Maximum width for list content on very wide screens.
  static const double listMaxWidth = 600;

  /// Horizontal screen margin for form fields (same as list cards).
  static const double formHorizontalPadding = 16;

  /// Forms stretch full width on phones; only tablets are capped and centred.
  static const double formMaxWidth = 560;
  static const double tabletBreakpoint = 600;

  /// Shared corner radii.
  static const double cardRadius = 12;
  static const double fieldRadius = 12;
  static const double popupRadius = 12;
  static const double dialogRadius = 16;
  static const double sheetRadius = 20;

  /// Gap between rows/content blocks.
  static const double rowGap = 12;

  /// Gap between two stacked form fields.
  static const double fieldGap = 16;

  /// Gap between the two columns of a form row.
  static const double columnGap = 12;

  /// Inner padding of a form section card.
  static const double cardInnerPadding = 12;

  /// Gap between a section title and its first field row.
  static const double cardTitleGap = 8;

  /// Gap between two form section cards.
  static const double sectionGap = 16;

  /// Gap between the last field and the wizard buttons (and below them).
  static const double buttonTopGap = 32;

  /// Diameter of one wizard step circle.
  static const double stepCircleDiameter = 28;

  /// Screen margin for the wizard step header (wider than the form column).
  static const double stepHeaderHorizontalPadding = 20;
}

/// Centered, full-width container for lists and cards.
///
/// No horizontal padding here: [AppCard] supplies the 16dp margin.
class ListWidth extends StatelessWidget {
  const ListWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.listMaxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
