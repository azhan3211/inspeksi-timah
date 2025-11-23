import '../../utils/json_utils.dart';
import 'user_model.dart';

class AuthSession {
  const AuthSession({
    required this.token,
    required this.tokenType,
    this.expiresAt,
    required this.user,
  });

  final String token;
  final String tokenType;
  final DateTime? expiresAt;
  final UserModel user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final userJson = JsonUtils.asMap(json['user']);
    if (userJson == null) {
      throw const FormatException('Missing user payload on session response.');
    }

    return AuthSession(
      token: json['token'] as String,
      tokenType: json['token_type'] as String,
      expiresAt: JsonUtils.asDate(json['expires_at']),
      user: UserModel.fromJson(userJson),
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'token_type': tokenType,
        'expires_at': expiresAt?.toIso8601String(),
        'user': user.toJson(),
      };

  bool get isExpired => expiresAt != null && expiresAt!.isBefore(DateTime.now());
}
