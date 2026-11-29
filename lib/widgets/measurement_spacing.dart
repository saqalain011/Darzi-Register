/// Spacing values for the Measurement step, measured as proportions of the
/// screenshot's field height (about 54 px in `reference/mesurement.jpeg`).
///
/// Keeping them together makes the compact layout easy to tweak later.
class MeasurementSpacing {
  const MeasurementSpacing._();

  /// Height of one outlined field in the screenshot (~54 px).
  static const double fieldHeight = 56;

  /// Height of one fraction chip row (~28 px, about half a field).
  static const double chipHeight = 28;

  /// Section title banner -> first field row (~12 px, ~0.22 x field).
  static const double titleGap = 12;

  /// Section card title row -> first field row inside the card.
  static const double cardTitleGap = 8;

  /// One field row -> next field row (~8 px, ~0.15 x field).
  static const double rowGap = 8;

  /// Field -> its fraction chips (~6 px, ~0.11 x field).
  static const double chipGap = 6;

  /// Last field of a section -> next section banner.
  static const double sectionGap = 16;
}
