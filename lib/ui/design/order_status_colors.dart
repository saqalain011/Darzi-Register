import 'package:flutter/material.dart';

import '../../models/order.dart';

/// Status pill and money colours, supplied through [ThemeData.extensions].
@immutable
class OrderStatusColors extends ThemeExtension<OrderStatusColors> {
  const OrderStatusColors({
    required this.pendingBg,
    required this.pendingText,
    required this.inProgressBg,
    required this.inProgressText,
    required this.readyBg,
    required this.readyText,
    required this.deliveredBg,
    required this.deliveredText,
    required this.lateBg,
    required this.lateText,
    required this.paidText,
    required this.progressTrack,
    required this.iconTile,
    required this.selectedChipBg,
    required this.selectedChipText,
    required this.badgeBg,
    required this.badgeText,
    required this.readyBorder,
    required this.busy,
    required this.busyText,
    required this.barTint,
    required this.heroBlue,
    required this.heroText,
  });

  final Color pendingBg;
  final Color pendingText;
  final Color inProgressBg;
  final Color inProgressText;
  final Color readyBg;
  final Color readyText;
  final Color deliveredBg;
  final Color deliveredText;
  final Color lateBg;
  final Color lateText;
  final Color paidText;
  final Color progressTrack;
  final Color iconTile;
  final Color selectedChipBg;
  final Color selectedChipText;
  final Color badgeBg;
  final Color badgeText;
  final Color readyBorder;
  final Color busy;
  final Color busyText;
  final Color barTint;
  final Color heroBlue;
  final Color heroText;

  static const OrderStatusColors light = OrderStatusColors(
    pendingBg: Color(0xFFE6EAF1),
    pendingText: Color(0xFF4B5563),
    inProgressBg: Color(0xFFE3EBFA),
    inProgressText: Color(0xFF1B438F),
    readyBg: Color(0xFFE6F4EA),
    readyText: Color(0xFF1E6B3A),
    deliveredBg: Color(0xFFEEF1F6),
    deliveredText: Color(0xFF6B7280),
    lateBg: Color(0xFFFDECEA),
    lateText: Color(0xFFB42318),
    paidText: Color(0xFF1E6B3A),
    progressTrack: Color(0xFFDCE3EF),
    iconTile: Color(0xFFE3EBFA),
    selectedChipBg: Color(0xFFE3EBFA),
    selectedChipText: Color(0xFF1B438F),
    badgeBg: Color(0xFFB42318),
    badgeText: Color(0xFFFFFFFF),
    readyBorder: Color(0xFFBFE3CB),
    busy: Color(0xFFE8A33D),
    busyText: Color(0xFF9A5B00),
    barTint: Color(0xFFB9CCF0),
    heroBlue: Color(0xFF2457C5),
    heroText: Color(0xFFFFFFFF),
  );

  static const OrderStatusColors dark = OrderStatusColors(
    pendingBg: Color(0xFF2B3342),
    pendingText: Color(0xFFCBD5E1),
    inProgressBg: Color(0xFF1D355F),
    inProgressText: Color(0xFFBFDBFE),
    readyBg: Color(0xFF1B3B2E),
    readyText: Color(0xFF86EFAC),
    deliveredBg: Color(0xFF2A3342),
    deliveredText: Color(0xFF9CA3AF),
    lateBg: Color(0xFF4A1D1D),
    lateText: Color(0xFFFCA5A5),
    paidText: Color(0xFF86EFAC),
    progressTrack: Color(0xFF374151),
    iconTile: Color(0xFF24395F),
    selectedChipBg: Color(0xFF1D355F),
    selectedChipText: Color(0xFFBFDBFE),
    badgeBg: Color(0xFFB42318),
    badgeText: Color(0xFFFFFFFF),
    readyBorder: Color(0xFF2F6B4A),
    busy: Color(0xFFE8A33D),
    busyText: Color(0xFFFCD9A0),
    barTint: Color(0xFF3D5480),
    heroBlue: Color(0xFF2457C5),
    heroText: Color(0xFFFFFFFF),
  );

  static OrderStatusColors of(BuildContext context) =>
      Theme.of(context).extension<OrderStatusColors>() ?? light;

  (Color background, Color foreground) colorsFor(String status) =>
      switch (status) {
        OrderStatus.pending => (pendingBg, pendingText),
        OrderStatus.inProgress => (inProgressBg, inProgressText),
        OrderStatus.ready => (readyBg, readyText),
        OrderStatus.delivered => (deliveredBg, deliveredText),
        _ => (pendingBg, pendingText),
      };

  @override
  OrderStatusColors copyWith({
    Color? pendingBg,
    Color? pendingText,
    Color? inProgressBg,
    Color? inProgressText,
    Color? readyBg,
    Color? readyText,
    Color? deliveredBg,
    Color? deliveredText,
    Color? lateBg,
    Color? lateText,
    Color? paidText,
    Color? progressTrack,
    Color? iconTile,
    Color? selectedChipBg,
    Color? selectedChipText,
    Color? badgeBg,
    Color? badgeText,
    Color? readyBorder,
    Color? busy,
    Color? busyText,
    Color? barTint,
    Color? heroBlue,
    Color? heroText,
  }) {
    return OrderStatusColors(
      pendingBg: pendingBg ?? this.pendingBg,
      pendingText: pendingText ?? this.pendingText,
      inProgressBg: inProgressBg ?? this.inProgressBg,
      inProgressText: inProgressText ?? this.inProgressText,
      readyBg: readyBg ?? this.readyBg,
      readyText: readyText ?? this.readyText,
      deliveredBg: deliveredBg ?? this.deliveredBg,
      deliveredText: deliveredText ?? this.deliveredText,
      lateBg: lateBg ?? this.lateBg,
      lateText: lateText ?? this.lateText,
      paidText: paidText ?? this.paidText,
      progressTrack: progressTrack ?? this.progressTrack,
      iconTile: iconTile ?? this.iconTile,
      selectedChipBg: selectedChipBg ?? this.selectedChipBg,
      selectedChipText: selectedChipText ?? this.selectedChipText,
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      readyBorder: readyBorder ?? this.readyBorder,
      busy: busy ?? this.busy,
      busyText: busyText ?? this.busyText,
      barTint: barTint ?? this.barTint,
      heroBlue: heroBlue ?? this.heroBlue,
      heroText: heroText ?? this.heroText,
    );
  }

  @override
  OrderStatusColors lerp(ThemeExtension<OrderStatusColors>? other, double t) {
    if (other is! OrderStatusColors) return this;
    return OrderStatusColors(
      pendingBg: Color.lerp(pendingBg, other.pendingBg, t)!,
      pendingText: Color.lerp(pendingText, other.pendingText, t)!,
      inProgressBg: Color.lerp(inProgressBg, other.inProgressBg, t)!,
      inProgressText: Color.lerp(inProgressText, other.inProgressText, t)!,
      readyBg: Color.lerp(readyBg, other.readyBg, t)!,
      readyText: Color.lerp(readyText, other.readyText, t)!,
      deliveredBg: Color.lerp(deliveredBg, other.deliveredBg, t)!,
      deliveredText: Color.lerp(deliveredText, other.deliveredText, t)!,
      lateBg: Color.lerp(lateBg, other.lateBg, t)!,
      lateText: Color.lerp(lateText, other.lateText, t)!,
      paidText: Color.lerp(paidText, other.paidText, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      selectedChipBg: Color.lerp(selectedChipBg, other.selectedChipBg, t)!,
      selectedChipText: Color.lerp(
        selectedChipText,
        other.selectedChipText,
        t,
      )!,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      readyBorder: Color.lerp(readyBorder, other.readyBorder, t)!,
      busy: Color.lerp(busy, other.busy, t)!,
      busyText: Color.lerp(busyText, other.busyText, t)!,
      barTint: Color.lerp(barTint, other.barTint, t)!,
      heroBlue: Color.lerp(heroBlue, other.heroBlue, t)!,
      heroText: Color.lerp(heroText, other.heroText, t)!,
    );
  }
}
