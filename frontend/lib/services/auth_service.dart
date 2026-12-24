import 'package:lelequ/core/network/api_client.dart';
import 'package:lelequ/core/network/token_storage.dart';
import 'package:lelequ/features/auth/models/user_model.dart';

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? errorMessage;

  const AuthResult._({required this.success, this.user, this.errorMessage});

  factory AuthResult.ok(UserModel user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.failure(String message) =>
      AuthResult._(success: false, errorMessage: message);
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  static UserRole _parseRole(String? rawRole) {
    switch (rawRole?.toUpperCase()) {
      case 'ADMIN':
      case 'MANAGER':
        return UserRole.manager;
      default:
        return UserRole.employee;
    }
  }

  static UserModel userFromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      password: '',
      fullName: (json['fullName'] ?? json['username'] ?? '').toString(),
      jobTitle: (json['jobTitle'] ?? '').toString(),
      role: _parseRole(json['role']?.toString()),
      assignedPondNames: const [],
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
    );
  }

  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim();
    final cleanPassword = password;

    if (cleanUsername.isEmpty) {
      return AuthResult.failure('Username wajib diisi.');
    }
    if (cleanPassword.isEmpty) {
      return AuthResult.failure('Password wajib diisi.');
    }

    try {
      final response = await ApiClient.instance.post(
        '/auth/login',
        auth: false,
        body: {'username': cleanUsername, 'password': cleanPassword},
      );

      if (response is! Map<String, dynamic>) {
        return AuthResult.failure('Format respons login tidak valid.');
      }

      final token = response['accessToken']?.toString();
      final userJson = response['user'];
      if (token == null || token.isEmpty || userJson is! Map<String, dynamic>) {
        return AuthResult.failure('Data token atau pengguna tidak lengkap.');
      }

      await TokenStorage.instance.saveToken(token);
      final user = userFromJson(userJson);
      _currentUser = user;
      return AuthResult.ok(user);
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure('Gagal terhubung ke server: $e');
    }
  }

  Future<AuthResult> register({
    required String username,
    required String password,
    required String fullName,
    String? email,
    String? phone,
    String? jobTitle,
  }) async {
    final cleanUsername = username.trim();
    final cleanFullName = fullName.trim();
    final cleanEmail = email?.trim() ?? '';
    final cleanPhone = phone?.trim() ?? '';
    final cleanJobTitle = jobTitle?.trim() ?? '';

    if (cleanFullName.isEmpty) {
      return AuthResult.failure('Nama lengkap wajib diisi.');
    }
    if (cleanUsername.isEmpty) {
      return AuthResult.failure('Username wajib diisi.');
    }
    if (password.length < 6) {
      return AuthResult.failure('Password minimal 6 karakter.');
    }

    try {
      final response = await ApiClient.instance.post(
        '/auth/register',
        auth: false,
        body: {
          'username': cleanUsername,
          'password': password,
          'fullName': cleanFullName,
          if (cleanEmail.isNotEmpty) 'email': cleanEmail,
          if (cleanPhone.isNotEmpty) 'phone': cleanPhone,
          if (cleanJobTitle.isNotEmpty) 'jobTitle': cleanJobTitle,
        },
      );

      if (response is! Map<String, dynamic>) {
        return AuthResult.failure('Format respons registrasi tidak valid.');
      }

      final userJson = response['user'];
      if (userJson is! Map<String, dynamic>) {
        return AuthResult.failure('Data pengguna tidak lengkap.');
      }

      return AuthResult.ok(userFromJson(userJson));
    } on ApiException catch (e) {
      return AuthResult.failure(e.message);
    } catch (e) {
      return AuthResult.failure('Gagal terhubung ke server: $e');
    }
  }

  Future<UserModel?> fetchMe() async {
    final token = await TokenStorage.instance.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await ApiClient.instance.get('/auth/me');
      if (response is Map<String, dynamic>) {
        _currentUser = userFromJson(response);
        return _currentUser;
      }
      return null;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await logout();
        return null;
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await TokenStorage.instance.clearToken();
  }
}
