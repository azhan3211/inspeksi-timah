import 'package:shared_preferences/shared_preferences.dart';

import '../api/inspeksi_timah_api.dart';
import '../network/api_client.dart';
import '../storage/token_storage.dart';

class AppDependencies {
  AppDependencies._();

  static late final SharedPreferences _prefs;
  static late final TokenStorage tokenStorage;
  static late final ApiClient apiClient;
  static late final InspeksiTimahApi api;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    tokenStorage = TokenStorage(_prefs);

    apiClient = ApiClient(
      tokenProvider: () => tokenStorage.readToken(),
    );

    api = InspeksiTimahApi(apiClient, tokenStorage: tokenStorage);
  }
}
