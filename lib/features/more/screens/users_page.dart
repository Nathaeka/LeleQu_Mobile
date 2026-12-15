import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class UsersPage extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;

  const UsersPage({
    super.key,
    required this.currentUser,
    required this.controller,
  });

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  Future<void> _openAddEmployeeDialog() async {
    final nameCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    final jobCtrl = TextEditingController(text: 'Pegawai Operasional Kolam');
    final phoneCtrl = TextEditingController();
    final pondNames =
        widget.controller.allPonds.map((p) => p.name).toList();
    final selectedPonds = <String>{
      if (pondNames.isNotEmpty) pondNames.first,
    };
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Akun Pegawai'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: userCtrl,
                    decoration: const InputDecoration(labelText: 'Username'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: jobCtrl,
                    decoration: const InputDecoration(labelText: 'Jabatan'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'No. Telepon'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Penugasan Kolam:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: pondNames.map((pName) {
                      final isSel = selectedPonds.contains(pName);
                      return FilterChip(
                        label: Text(pName),
                        selected: isSel,
                        onSelected: (_) {
                          setDialogState(() {
                            if (isSel) {
                              selectedPonds.remove(pName);
                            } else {
                              selectedPonds.add(pName);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final err = widget.controller.addEmployee(
                  actor: widget.currentUser,
                  fullName: nameCtrl.text.trim(),
                  username: userCtrl.text.trim(),
                  jobTitle: jobCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  assignedPondNames: selectedPonds.toList(),
                );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      err ?? 'Akun pegawai berhasil ditambahkan.',
                    ),
                    backgroundColor: err != null
                        ? AppColors.errorText
                        : AppColors.primaryDarkGreen,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Pegawai'),
        actions: [
          IconButton(
            tooltip: 'Tambah Pegawai',
            onPressed: _openAddEmployeeDialog,
            icon: const Icon(Icons.person_add_outlined),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.borderSoft),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final users = widget.controller.employees;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FilledButton.icon(
                onPressed: _openAddEmployeeDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah Akun Pegawai'),
              ),
              const SizedBox(height: 14),
              ...users.map((emp) {
                final isManager = emp.role == UserRole.manager;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  emp.role.displayName,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDarkGreen,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  emp.fullName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  emp.jobTitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: emp.active
                                  ? AppColors.successBackground
                                  : AppColors.errorBackground,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              emp.active ? 'Aktif' : 'Nonaktif',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: emp.active
                                    ? AppColors.successText
                                    : AppColors.errorText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20, color: AppColors.borderSoft),
                      Text(
                        'Username: ${emp.username} · Telp: ${emp.phone.isEmpty ? '-' : emp.phone}\n'
                        'Kolam tugas: ${emp.assignedPondNames.isEmpty ? 'Belum ditugaskan' : emp.assignedPondNames.join(', ')}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      if (!isManager) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: () {
                            widget.controller.toggleEmployeeActive(
                              widget.currentUser,
                              emp.id,
                            );
                          },
                          child: Text(
                            emp.active ? 'Nonaktifkan Akun' : 'Aktifkan Akun',
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
