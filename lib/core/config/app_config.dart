class AppConfig {
  const AppConfig._();

  /// Default base URL for the Laravel backend. Override at build time with
  /// `--dart-define=API_BASE_URL=https://example.com/api`.
  static const apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000/api');

  /// Storage key used to persist tokens in [SharedPreferences].
  static const tokenStorageKey = 'inspeksi_timah_token';

  static const tokenExpiryKey = 'inspeksi_timah_token_expiry';

  static const tokenTypeKey = 'inspeksi_timah_token_type';

  static const sessionCacheKey = 'inspeksi_timah_session';
}
