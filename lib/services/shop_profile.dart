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
  });

  final String shopName;
  final String mobile;
  final String email;
  final String address;
  final String ownerName;
  final String photoPath;

  @override
  bool operator ==(Object other) =>
      other is ShopProfile &&
      other.shopName == shopName &&
      other.mobile == mobile &&
      other.email == email &&
      other.address == address &&
      other.ownerName == ownerName &&
      other.photoPath == photoPath;

  @override
  int get hashCode =>
      Object.hash(shopName, mobile, email, address, ownerName, photoPath);

  bool get isEmpty =>
      shopName.isEmpty &&
      mobile.isEmpty &&
      email.isEmpty &&
      address.isEmpty &&
      ownerName.isEmpty &&
      photoPath.isEmpty;

  ShopProfile copyWith({
    String? shopName,
    String? mobile,
    String? email,
    String? address,
    String? ownerName,
    String? photoPath,
  }) {
    return ShopProfile(
      shopName: shopName ?? this.shopName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      address: address ?? this.address,
      ownerName: ownerName ?? this.ownerName,
      photoPath: photoPath ?? this.photoPath,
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
    ]);
    await deletePhotoFile(oldPath);
    notifier.value = const ShopProfile();
  }

  /// Deletes a saved photo file, ignoring an empty or already missing path.
  static Future<void> deletePhotoFile(String path) async {
    if (path.isEmpty) return;
    try {
      final File file = File(path);
      if (file.existsSync()) await file.delete();
    } catch (error) {
      debugPrint('Failed to delete shop photo: $error');
    }
  }
}
