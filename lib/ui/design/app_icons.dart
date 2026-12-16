import 'package:flutter/material.dart';
import 'package:tabler_icons_plus/tabler_icons_plus.dart';

/// Single place where Settings icons are chosen.
///
/// All icons are outline variants from the approved Tabler set.
class AppIcons {
  const AppIcons._();

  static const IconData shop = TablerIcons.buildingStore;
  static const IconData camera = TablerIcons.camera;
  static const IconData language = TablerIcons.language;
  static const IconData theme = TablerIcons.moon;
  static const IconData backup = TablerIcons.cloudUpload;
  static const IconData upload = TablerIcons.cloudUpload;
  static const IconData restore = TablerIcons.cloudDownload;
  static const IconData google = TablerIcons.brandGoogle;
  static const IconData about = TablerIcons.infoCircle;
  static const IconData logout = TablerIcons.logout;
  static const IconData delete = TablerIcons.trash;
  static const IconData gallery = TablerIcons.photo;
  static const IconData search = TablerIcons.search;
  static const IconData order = TablerIcons.receipt2;
  static const IconData calendar = TablerIcons.calendar;
  static const IconData check = TablerIcons.check;
  static const IconData plus = TablerIcons.plus;
  static const IconData close = TablerIcons.x;
  static const IconData userPlus = TablerIcons.userPlus;
  static const IconData users = TablerIcons.users;
  static const IconData home = TablerIcons.layoutDashboard;
  static const IconData settings = TablerIcons.settings;
  static const IconData whatsapp = TablerIcons.brandWhatsapp;
  static const IconData cash = TablerIcons.cash;
  static const IconData newOrder = TablerIcons.filePlus;
  static const IconData clock = TablerIcons.clock;

  /// Icon fonts do not mirror themselves, so the chevron is chosen by direction.
  static IconData chevron(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl
      ? TablerIcons.chevronLeft
      : TablerIcons.chevronRight;
}
