import 'package:lelequ/data/datasources/dummy_users.dart';
import 'package:lelequ/features/auth/models/user_model.dart';

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? errorMessage;

  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
  });

  factory AuthResult.ok(UserModel user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.failure(String message) =>
      AuthResult._(success: false, errorMessage: message);
}

class AuthService {
  AuthResult authenticate({
    required String username,
    required String password,
  }) {
    final cleanUsername = username.trim().toLowerCase();
    final cleanPassword = password.trim();

    if (cleanUsername.isEmpty) {
      return AuthResult.failure('Username wajib diisi.');
    }
    if (cleanPassword.isEmpty) {
      return AuthResult.failure('Password wajib diisi.');
    }

    for (final user in dummyUsers) {
      if (user.username.toLowerCase() == cleanUsername) {
        if (user.password == cleanPassword) {
          return AuthResult.ok(user);
        }
        return AuthResult.failure('Password salah. Silakan periksa kembali.');
      }
    }

    return AuthResult.failure('Username tidak terdaftar pada akun simulasi.');
  }
}
