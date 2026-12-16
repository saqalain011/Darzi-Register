import 'dart:convert';

import 'package:darzi_register/services/shop_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shop identity round-trips through the backup manifest', () {
    const ShopProfile profile = ShopProfile(
      shopName: 'Karim Tailors',
      mobile: '03001234567',
      email: 'shop@example.com',
      address: 'Main Bazaar',
      ownerName: 'Karim',
      photoPath: '/data/shop/photo.jpg',
      openingTime: '09:00',
      closingTime: '20:00',
    );

    // The manifest is stored as JSON, so the entry must survive a round trip.
    final Map<String, Object?> stored =
        jsonDecode(jsonEncode(profile.toBackupJson()))
            as Map<String, Object?>;

    final ShopProfile restored = const ShopProfile().mergeBackupJson(stored);
    expect(restored.shopName, 'Karim Tailors');
    expect(restored.mobile, '03001234567');
    expect(restored.email, 'shop@example.com');
    expect(restored.address, 'Main Bazaar');
    expect(restored.openingTime, '09:00');
    expect(restored.closingTime, '20:00');
    // The photo has its own file in the backup; local-only fields stay local.
    expect(restored.photoPath, isEmpty);
    expect(restored.ownerName, isEmpty);
  });

  test('missing manifest fields keep the current profile values', () {
    const ShopProfile current = ShopProfile(
      shopName: 'Current Shop',
      photoPath: '/data/shop/photo.jpg',
      ownerName: 'Owner',
    );

    final ShopProfile merged = current.mergeBackupJson(
      <String, Object?>{'name': 'Backed Up Shop'},
    );
    expect(merged.shopName, 'Backed Up Shop');
    expect(merged.mobile, isEmpty);
    expect(merged.photoPath, '/data/shop/photo.jpg');
    expect(merged.ownerName, 'Owner');
  });
}
