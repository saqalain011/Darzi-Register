import 'package:flutter/material.dart';

/// Single place where Settings icons are chosen.
///
/// The initial implementation uses Material icons as placeholders; Task 2b
/// swaps these getters to the approved Tabler outline set.
class AppIcons {
  const AppIcons._();

  static const IconData shop = Icons.store_outlined;
  static const IconData camera = Icons.photo_camera_outlined;
  static const IconData language = Icons.language;
  static const IconData theme = Icons.dark_mode_outlined;
  static const IconData backup = Icons.cloud_upload_outlined;
  static const IconData about = Icons.info_outline;
  static const IconData logout = Icons.logout;
  static const IconData delete = Icons.delete_outline;
  static const IconData gallery = Icons.photo_outlined;

  static IconData chevron(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl
      ? Icons.chevron_left
      : Icons.chevron_right;
}
