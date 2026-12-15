import 'package:lelequ/features/auth/models/user_model.dart';

const List<UserModel> dummyUsers = [
  UserModel(
    id: 'usr-manager-1',
    username: 'manager',
    password: '123456',
    fullName: 'Hendra Wijaya',
    jobTitle: 'Manager Operasional Tambak',
    role: UserRole.manager,
    phone: '+62 811-2200-8811',
    email: 'hendra.wijaya@leleku.id',
    assignedPondNames: [
      'Kolam A1',
      'Kolam A2',
      'Kolam B1',
      'Kolam B2',
      'Kolam C1',
    ],
  ),
  UserModel(
    id: 'EMP-2024-014',
    username: 'pegawai',
    password: '123456',
    fullName: 'Budi Santoso',
    jobTitle: 'Operator Budidaya Lapangan',
    role: UserRole.employee,
    phone: '+62 812-3456-7890',
    email: 'budi.santoso@leleku.id',
    assignedPondNames: [
      'Kolam A1',
      'Kolam A2',
      'Kolam B1',
      'Kolam B2',
    ],
  ),
];
