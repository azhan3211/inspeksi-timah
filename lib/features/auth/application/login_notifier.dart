import 'package:flutter/foundation.dart';

class LoginState {
  const LoginState({
    this.isLoading = false,
    this.errorMessage,
  });

  final bool isLoading;
  final String? errorMessage;

  LoginState copyWith({
    bool? isLoading,
    String? errorMessage,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class LoginNotifier extends ValueNotifier<LoginState> {
  LoginNotifier() : super(const LoginState());

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    value = value.copyWith(isLoading: true, errorMessage: null);

    await Future<void>.delayed(const Duration(seconds: 1));

    if (username.isEmpty || password.isEmpty) {
      value = value.copyWith(
        isLoading: false,
        errorMessage: 'Username and password are required.',
      );
      return;
    }

    value = value.copyWith(isLoading: false, errorMessage: null);
  }
}
