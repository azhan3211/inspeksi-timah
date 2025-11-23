import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../api/models/auth_session.dart';
import '../config/app_config.dart';

class TokenStorage {
  TokenStorage(this._prefs);

  final SharedPreferences _prefs;

  String? readToken() => _prefs.getString(AppConfig.tokenStorageKey);

  DateTime? readExpiry() {
    final raw = _prefs.getString(AppConfig.tokenExpiryKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  AuthSession? readSession() {
    final raw = _prefs.getString(AppConfig.sessionCacheKey);
    if (raw == null) return null;

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final session = AuthSession.fromJson(map);
      final token = readToken() ?? session.token;
      final normalized = AuthSession(
        token: token,
        tokenType: session.tokenType,
        expiresAt: session.expiresAt,
        user: session.user,
      );

      if (normalized.isExpired) {
        clear();
        return null;
      }

      return normalized;
    } catch (_) {
      clear();
      return null;
    }
  }

  Future<void> saveSession(AuthSession session) async {
    await _saveToken(
      token: session.token,
      expiresAt: session.expiresAt,
    );
    await _prefs.setString(AppConfig.tokenTypeKey, session.tokenType);
    await _prefs.setString(AppConfig.sessionCacheKey, jsonEncode(session.toJson()));
  }

  Future<void> _saveToken({
    required String token,
    DateTime? expiresAt,
  }) async {
    await _prefs.setString(AppConfig.tokenStorageKey, token);
    if (expiresAt != null) {
      await _prefs.setString(AppConfig.tokenExpiryKey, expiresAt.toIso8601String());
    } else {
      await _prefs.remove(AppConfig.tokenExpiryKey);
    }
  }

  Future<void> clear() async {
    await _prefs.remove(AppConfig.tokenStorageKey);
    await _prefs.remove(AppConfig.tokenExpiryKey);
    await _prefs.remove(AppConfig.tokenTypeKey);
    await _prefs.remove(AppConfig.sessionCacheKey);
  }
}
