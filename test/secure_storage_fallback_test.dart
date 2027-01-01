import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/services/secure_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(
        code: 'Libsecret error',
        message: 'Failed to unlock the keyring',
      );
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('secure storage failures keep reads and writes on the local fallback',
      () async {
    final storage = SecureStorageService.instance;

    await storage.write('user_id_secure', 'user_fallback');
    expect(await storage.read('user_id_secure'), 'user_fallback');

    final migrated = await storage.readWithMigration(
      secureKey: 'display_name_user_fallback',
      legacyPrefsKey: 'display_name_user_fallback',
    );
    expect(migrated, isNull);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username_user_fallback', 'user_legacy');
    expect(
      await storage.readWithMigration(
        secureKey: 'username_user_fallback',
        legacyPrefsKey: 'username_user_fallback',
      ),
      'user_legacy',
    );
    expect(await storage.read('username_user_fallback'), 'user_legacy');
  });
}
