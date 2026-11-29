import 'package:darzi_register/utils/haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel('flutter/services');
  final List<MethodCall> calls = <MethodCall>[];

  setUp(() async {
    calls.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('all haptic methods do nothing when disabled', () async {
    await Haptics.setEnabled(false);

    Haptics.selection();
    Haptics.light();
    Haptics.success();
    Haptics.error();
    await Future<void>.delayed(Duration.zero);

    expect(Haptics.enabled, isFalse);
    expect(calls, isEmpty);
  });
}
