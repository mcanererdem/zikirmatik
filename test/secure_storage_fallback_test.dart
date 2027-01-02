import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/services/secure_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final store = <String, String>{};

  setUp(() {
    store.clear();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  void mockSecureStorage({required bool fail}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (fail) {
        throw PlatformException(
          code: 'Libsecret error',
          message: 'Failed to unlock the keyring',
        );
      }
      final args = Map<String, dynamic>.from(call.arguments as Map);
      final key = args['key'] as String?;
      switch (call.method) {
        case 'write':
          store[key!] = args['value'] as String;
          return null;
        case 'read':
          return store[key];
        case 'delete':
          store.remove(key);
          return null;
        default:
          return null;
      }
    });
  }

  test('secure storage failures keep reads and writes on the local fallback',
      () async {
    mockSecureStorage(fail: true);
    final storage = SecureStorageService.instance;

    await storage.write('user_id_secure', 'user_fallback');
    expect(await storage.read('user_id_secure'), 'user_fallback');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('secure_fallback_user_id_secure'), 'user_fallback');

    final migrated = await storage.readWithMigration(
      secureKey: 'display_name_user_fallback',
      legacyPrefsKey: 'display_name_user_fallback',
    );
    expect(migrated, isNull);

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

  test('successful secure writes do not copy into SharedPreferences and clear leftovers',
      () async {
    mockSecureStorage(fail: false);
    SharedPreferences.setMockInitialValues({
      'secure_fallback_user_id_secure': 'stale_fallback',
    });
    final storage = SecureStorageService.instance;

    await storage.write('user_id_secure', 'user_secure');
    expect(await storage.read('user_id_secure'), 'user_secure');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('secure_fallback_user_id_secure'), isNull);
    expect(store['user_id_secure'], 'user_secure');
  });

  test('successful secure reads are not copied into SharedPreferences', () async {
    mockSecureStorage(fail: false);
    store['user_id_secure'] = 'user_secure';
    final storage = SecureStorageService.instance;

    expect(await storage.read('user_id_secure'), 'user_secure');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('secure_fallback_user_id_secure'), isNull);
  });
}
