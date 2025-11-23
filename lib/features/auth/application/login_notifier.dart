import 'package:flutter/foundation.dart';

import '../../../core/api/inspeksi_timah_api.dart';
import '../../../core/api/models/auth_session.dart';
import '../../../core/network/api_exception.dart';

class LoginState {
  const LoginState({
    this.isLoading = false,
    this.errorMessage,
    this.session,
  });

  final bool isLoading;
  final String? errorMessage;
  final AuthSession? session;

  LoginState copyWith({
    bool? isLoading,
    String? errorMessage,
    AuthSession? session,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      session: session ?? this.session,
    );
  }
}

class LoginNotifier extends ValueNotifier<LoginState> {
  LoginNotifier(this._api) : super(const LoginState());

  final InspeksiTimahApi _api;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      value = value.copyWith(errorMessage: 'Email dan kata sandi wajib diisi.');
      return;
    }

    value = value.copyWith(isLoading: true, errorMessage: null);

    try {
      final session = await _api.login(email: email, password: password);
      value = LoginState(isLoading: false, session: session);
    } on ApiException catch (error) {
      value = value.copyWith(isLoading: false, errorMessage: error.message);
    } catch (error) {
      value = value.copyWith(
        isLoading: false,
        errorMessage: 'Gagal masuk, coba beberapa saat lagi.',
      );
    }
  }
}
