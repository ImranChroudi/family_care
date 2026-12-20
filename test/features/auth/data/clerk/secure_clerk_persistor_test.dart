import 'package:app_medicament/features/auth/data/clerk/secure_clerk_persistor.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('writes, reads, and deletes values through secure storage', () async {
    final persistor = SecureClerkPersistor();
    await persistor.initialize();

    await persistor.write<Map<String, dynamic>>('client', {
      'id': 'fake_client',
    });
    await persistor.write<String>('session', 'fake-session-value');

    expect(await persistor.read<Map<String, dynamic>>('client'), {
      'id': 'fake_client',
    });
    expect(await persistor.read<String>('session'), 'fake-session-value');

    await persistor.delete('client');

    expect(await persistor.read<Map<String, dynamic>>('client'), isNull);
    expect(await persistor.read<String>('session'), 'fake-session-value');
    persistor.terminate();
  });

  test('drops malformed cached data and returns null', () async {
    FlutterSecureStorage.setMockInitialValues({
      'clerk_sdk_v1_client': 'not-json',
    });
    final persistor = SecureClerkPersistor();

    expect(await persistor.read<Map<String, dynamic>>('client'), isNull);
    expect(
      await const FlutterSecureStorage().read(key: 'clerk_sdk_v1_client'),
      isNull,
    );
  });

  test('returns null for values of a different type', () async {
    final persistor = SecureClerkPersistor();
    await persistor.write<Map<String, dynamic>>('client', {'id': 'fake'});

    expect(await persistor.read<String>('client'), isNull);
  });
}
