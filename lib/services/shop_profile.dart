import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local shop profile. Empty by default.
///
/// TODO: fill shopName from the signed-in Google account once login exists.
class ShopProfile {
  const ShopProfile({
    this.shopName = '',
    this.mobile = '',
    this.email = '',
    this.address = '',
    this.ownerName = '',
    this.photoPath = '',
    this.openingTime = '',
    this.closingTime = '',
  });

  static const String defaultOpeningTime = '09:00';
  static const String defaultClosingTime = '20:00';

  final String shopName;
  final String mobile;
  final String email;
  final String address;
  final String ownerName;
  final String photoPath;
  final String openingTime;
  final String closingTime;

  @override
  bool operator ==(Object other) =>
      other is ShopProfile &&
      other.shopName == shopName &&
      other.mobile == mobile &&
      other.email == email &&
      other.address == address &&
      other.ownerName == ownerName &&
      other.photoPath == photoPath &&
      other.openingTime == openingTime &&
      other.closingTime == closingTime;

  @override
  int get hashCode => Object.hash(
    shopName,
    mobile,
    email,
    address,
    ownerName,
    photoPath,
    openingTime,
    closingTime,
  );

  bool get isEmpty =>
      shopName.isEmpty &&
      mobile.isEmpty &&
      email.isEmpty &&
      address.isEmpty &&
      ownerName.isEmpty &&
      photoPath.isEmpty &&
      openingTime.isEmpty &&
      closingTime.isEmpty;

  ShopProfile copyWith({
    String? shopName,
    String? mobile,
    String? email,
    String? address,
    String? ownerName,
    String? photoPath,
    String? openingTime,
    String? closingTime,
  }) {
    return ShopProfile(
      shopName: shopName ?? this.shopName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      address: address ?? this.address,
      ownerName: ownerName ?? this.ownerName,
      photoPath: photoPath ?? this.photoPath,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
    );
  }
}

/// Tiny local store backed by SharedPreferences.
///
/// The static [notifier] is the single source of truth, so the Settings hero,
/// Customers app bar and measurement slip update as soon as a save happens.
class ShopProfileStore {
  const ShopProfileStore();

  static const String _prefix = 'shop_profile.';
  static const ShopProfileStore instance = ShopProfileStore();
  static final ValueNotifier<ShopProfile> notifier = ValueNotifier<ShopProfile>(
    const ShopProfile(),
  );

  Future<ShopProfile> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ShopProfile profile = ShopProfile(
      shopName: prefs.getString('${_prefix}shopName') ?? '',
      mobile: prefs.getString('${_prefix}mobile') ?? '',
      email: prefs.getString('${_prefix}email') ?? '',
      address: prefs.getString('${_prefix}address') ?? '',
      ownerName: prefs.getString('${_prefix}ownerName') ?? '',
      photoPath: prefs.getString('${_prefix}photoPath') ?? '',
      openingTime: prefs.getString('${_prefix}openingTime') ?? '',
      closingTime: prefs.getString('${_prefix}closingTime') ?? '',
    );
    notifier.value = profile;
    return profile;
  }

  Future<void> save(ShopProfile profile) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_prefix}shopName', profile.shopName);
    await prefs.setString('${_prefix}mobile', profile.mobile);
    await prefs.setString('${_prefix}email', profile.email);
    await prefs.setString('${_prefix}address', profile.address);
    await prefs.setString('${_prefix}ownerName', profile.ownerName);
    await prefs.setString('${_prefix}photoPath', profile.photoPath);
    await prefs.setString('${_prefix}openingTime', profile.openingTime);
    await prefs.setString('${_prefix}closingTime', profile.closingTime);
    notifier.value = profile;
  }

  Future<void> clear() async {
    final String oldPath = notifier.value.photoPath;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await Future.wait<void>(<Future<bool>>[
      prefs.remove('${_prefix}shopName'),
      prefs.remove('${_prefix}mobile'),
      prefs.remove('${_prefix}email'),
      prefs.remove('${_prefix}address'),
      prefs.remove('${_prefix}ownerName'),
      prefs.remove('${_prefix}photoPath'),
      prefs.remove('${_prefix}openingTime'),
      prefs.remove('${_prefix}closingTime'),
    ]);
    await deletePhotoFile(oldPath);
    notifier.value = const ShopProfile();
  }

  /// Deletes a saved photo file, ignoring an empty or already missing path.
  static Future<void> deletePhotoFile(String path) async {
    if (path.isEmpty) return;
    try {
      final File file = File(path);
      if (file.existsSync()) file.deleteSync();
    } catch (error) {
      debugPrint('Failed to delete shop photo: $error');
    }
  }
}
