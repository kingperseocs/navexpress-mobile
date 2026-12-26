import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/app_user.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => const SecureSessionStore());

abstract interface class SessionStore {
  Future<Session?> read();
  Future<void> write(Session session);
  Future<void> clear();
}

/// The session, encrypted with a key that lives in Android's Keystore.
class SecureSessionStore implements SessionStore {
  const SecureSessionStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'session';

  final FlutterSecureStorage _storage;

  @override
  Future<Session?> read() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null) return null;
      return Session.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (error) {
      // Unreadable (another version, a reset Keystore): sign in again.
      debugPrint('Saved session unreadable: ${error.runtimeType}');
      return null;
    }
  }

  @override
  Future<void> write(Session session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
