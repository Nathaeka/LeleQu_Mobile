enum UserRole {
  manager,
  employee,
}

extension UserRoleLabel on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.manager:
        return 'Admin / Manager';
      case UserRole.employee:
        return 'Pegawai';
    }
  }
}

class UserModel {
  final String id;
  final String username;
  final String password;
  final String fullName;
  final String jobTitle;
  final UserRole role;
  final List<String> assignedPondNames;
  final String phone;
  final String email;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
    required this.jobTitle,
    required this.role,
    required this.assignedPondNames,
    this.phone = '+62 812-3456-7890',
    this.email = 'pegawai@leleku.id',
    this.isActive = true,
  });
}
