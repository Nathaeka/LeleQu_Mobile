import '../../models/user_model.dart';

const List<UserModel> dummyUsers = [
  UserModel(
    id: 'usr-manager-1',
    username: 'manager',
    password: '123456',
    fullName: 'Hendra Wijaya',
    jobTitle: 'Manager Operasional Tambak',
    role: UserRole.manager,
    assignedPondNames: [
      'Kolam A',
      'Kolam B',
      'Kolam C',
      'Kolam E',
      'Kolam F',
    ],
  ),
  UserModel(
    id: 'usr-employee-1',
    username: 'pegawai',
    password: '123456',
    fullName: 'Budi Santoso',
    jobTitle: 'Pegawai Operasional Kolam',
    role: UserRole.employee,
    assignedPondNames: [
      'Kolam A',
      'Kolam B',
      'Kolam C',
      'Kolam E',
    ],
  ),
];
