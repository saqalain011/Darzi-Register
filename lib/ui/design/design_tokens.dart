import 'package:flutter/material.dart';

import '../../theme.dart';

/// Shared spacing, colour and type tokens for the Settings design system.
///
/// Spacing follows an 8dp grid so grouped cards stay visually calm.
class DesignTokens {
  const DesignTokens._();

  /// WhatsApp support number in international format (wa.me).
  static const String supportNumber = '923249845077';

  /// Splash/native launch logo. Replace this asset only, not the reference.
  static const String splashLogoAsset = 'assets/icons/iconapp.png';

  static const double space1 = 8;
  static const double space2 = 16;
  static const double space3 = 24;
  static const double space4 = 32;

  static const double heroMinHeight = 170;
  static const double rowMinHeight = 56;
  static const double iconTileSize = 32;
  static const double iconTileRadius = 8;
  static const double iconSize = 18;
  static const double chevronSize = 20;
  static const double cameraSize = 20;
  static const double dividerInset = 60;

  static const Duration motion = Duration(milliseconds: 200);

  static Color tint(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Theme.of(context).colorScheme.primaryContainer
      : AppTheme.selectedChipTint;

  static Color track(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Theme.of(context).colorScheme.surfaceContainerHighest
      : AppTheme.segmentedTrack;

  static Color hairline(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Theme.of(context).colorScheme.outlineVariant
      : AppTheme.hairline;

  /// Success/positive text that stays readable on light and black backgrounds.
  static Color positive(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF15803D);

  /// Warning/pending text that stays readable on light and black backgrounds.
  static Color warning(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFFBBF24)
      : const Color(0xFFB45309);

  static TextStyle screenTitle(Color color) =>
      TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color);

  static TextStyle sectionLabel(Color color) =>
      TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color);

  static TextStyle rowTitle(Color color) =>
      TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: color);

  static TextStyle rowSubtitle(Color color) =>
      TextStyle(fontSize: 15, color: color);

  static TextStyle caption(Color color) =>
      TextStyle(fontSize: 13, color: color);

  static TextStyle heroName(Color color) =>
      TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color);

  static TextStyle heroSubtitle(Color color) =>
      TextStyle(fontSize: 15, color: color);
}
