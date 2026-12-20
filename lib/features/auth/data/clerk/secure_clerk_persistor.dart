import 'dart:convert';

import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores Clerk's session/client cache in the platform secure keystore
/// instead of Clerk's default unencrypted documents-directory file.
class SecureClerkPersistor implements clerk.Persistor {
  SecureClerkPersistor({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _keyPrefix = 'clerk_sdk_v1_';

  final FlutterSecureStorage _storage;

  @override
  Future<void> initialize() async {}

  @override
  void terminate() {}

  @override
  Future<T?> read<T>(String key) async {
    final raw = await _storage.read(key: _storageKey(key));
    if (raw == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      return decoded is T ? decoded : null;
    } on FormatException {
      await delete(key);
      return null;
    }
  }

  @override
  Future<void> write<T>(String key, T value) async {
    await _storage.write(key: _storageKey(key), value: jsonEncode(value));
  }

  @override
  Future<void> delete(String key) async {
    await _storage.delete(key: _storageKey(key));
  }

  String _storageKey(String key) => '$_keyPrefix$key';
}
