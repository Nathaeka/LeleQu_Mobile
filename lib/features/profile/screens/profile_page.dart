import 'package:flutter/material.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';
import 'package:lelequ/features/ponds/screens/employee_pond_detail_page.dart';
import 'package:lelequ/features/ponds/screens/pond_detail_page.dart';

class ProfilePage extends StatefulWidget {
  final UserModel user;
  final PondMonitoringController? controller;
  final VoidCallback onLogout;
  final ValueChanged<String>? onOpenMonitoringForPond;
  final VoidCallback? onOpenHarvestStatus;

  const ProfilePage({
    super.key,
    required this.user,
    this.controller,
    required this.onLogout,
    this.onOpenMonitoringForPond,
    this.onOpenHarvestStatus,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Color _avatarColor = AppColors.accentGreen;

  String _formatNumber(int value) {
    final str = value.toString();
    final buf = StringBuffer();
    for (var i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buf.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return buf.toString();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Keluar dari Akun?'),
        content: Text(
          'Anda akan keluar dari sesi ${widget.user.fullName} dan kembali ke halaman login pegawai.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.errorText,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      widget.onLogout();
    }
  }

  Future<void> _showAccountInfoDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Informasi Penugasan'),
        content: Text(
          'Akun Anda terdaftar sebagai ${widget.user.jobTitle} (${widget.user.id}). '
          'Hak akses mencakup pengelolaan kolam tugas, monitoring, pemberian pakan, dan pencatatan panen.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangeAvatarDialog(
    BuildContext context,
    String initials,
  ) async {
    const colors = [
      AppColors.primaryDarkGreen,
      AppColors.accentGreen,
      Color(0xFF0F766E),
      Color(0xFF1D4ED8),
      Color(0xFFB45309),
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Ubah Warna Avatar Profil'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: colors
              .map(
                (color) => LeleQuTapScale(
                  onTap: () {
                    setState(() => _avatarColor = color);
                    Navigator.of(ctx).pop();
                    showLeleQuToast(
                      context,
                      'Foto profil berhasil diperbarui.',
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _avatarColor == color
                            ? AppColors.textPrimary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final oldPass = TextEditingController();
    final newPass = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Ubah Kata Sandi'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: oldPass,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Kata Sandi Lama'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: newPass,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Kata Sandi Baru'),
                validator: (v) =>
                    (v == null || v.length < 6) ? 'Minimal 6 karakter' : null,
              ),
            ],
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
              Navigator.of(ctx).pop();
              showLeleQuToast(context, 'Kata sandi berhasil diperbarui.');
            },
            child: const Text('Simpan Sandi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final initials = user.fullName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final ponds = widget.controller?.visiblePondsFor(user) ?? const <Pond>[];
    final isEmployee = user.role == UserRole.employee;

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        // Full-Bleed Curved Dark Green Header with decorative circle
        ClipRRect(
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(28)),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 24, 18, 34),
                color: AppColors.primaryDarkGreen,
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: _avatarColor,
                        borderRadius: BorderRadius.circular(18),
                        border:
                            Border.all(color: AppColors.mintSurface, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user.fullName,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.mintSurface,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  user.isActive ? 'Aktif' : 'Nonaktif',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDarkGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            user.jobTitle,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.mintSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'ID: ${user.id}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xBFFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: -32,
                top: -32,
                child: IgnorePointer(
                  child: Container(
                    width: 128,
                    height: 128,
                    decoration: const BoxDecoration(
                      color: Color(0x1AFFFFFF),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Overlapping Content Cards
        Transform.translate(
          offset: const Offset(0, -16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Informasi Akun
                LeleQuFadeSlide(
                  delayMs: 30,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Akun',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDarkGreen,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _InfoRow(
                          icon: LeleQuIconType.profile,
                          label: 'Nama Lengkap',
                          value: user.fullName,
                        ),
                        const Divider(height: 18, color: Color(0xFFF1F5F2)),
                        _InfoRow(
                          icon: LeleQuIconType.info,
                          label: 'ID Pegawai',
                          value: user.id,
                        ),
                        const Divider(height: 18, color: Color(0xFFF1F5F2)),
                        _InfoRow(
                          icon: LeleQuIconType.phone,
                          label: 'No. Telepon',
                          value: user.phone,
                        ),
                        const Divider(height: 18, color: Color(0xFFF1F5F2)),
                        _InfoRow(
                          icon: LeleQuIconType.mail,
                          label: 'Email',
                          value: user.email,
                        ),
                        const Divider(height: 18, color: Color(0xFFF1F5F2)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                LeleQuIcon(
                                  LeleQuIconType.check,
                                  size: 15,
                                  color: AppColors.textSecondary,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Status Akun',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successBackground,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                user.isActive ? 'Aktif' : 'Nonaktif',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.successText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Kolam Tanggung Jawab
                LeleQuFadeSlide(
                  delayMs: 80,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Kolam Tanggung Jawab',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDarkGreen,
                              ),
                            ),
                            Text(
                              '${ponds.isNotEmpty ? ponds.length : user.assignedPondNames.length} Kolam',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (ponds.isNotEmpty && widget.controller != null)
                          ...ponds.map((pond) {
                            final period =
                                widget.controller!.activePeriodForPond(pond.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: LeleQuTapScale(
                                onTap: () {
                                  Navigator.of(context).push(
                                    LeleQuPageRoute<void>(
                                      builder: (_) => isEmployee
                                          ? EmployeePondDetailPage(
                                              pondId: pond.id,
                                              currentUser: user,
                                              controller: widget.controller!,
                                              onOpenMonitoringForPond: widget
                                                  .onOpenMonitoringForPond,
                                              onOpenHarvestStatus:
                                                  widget.onOpenHarvestStatus,
                                            )
                                          : PondDetailPage(
                                              pondId: pond.id,
                                              currentUser: user,
                                              controller: widget.controller!,
                                            ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.softGreenBackground,
                                    borderRadius: BorderRadius.circular(12),
                                    border:
                                        Border.all(color: AppColors.borderSoft),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${pond.name} (${pond.code})',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Est. ${_formatNumber(period?.estimatedFishCount ?? 0)} ekor',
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
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: pond.operationalStatus ==
                                                  PondOperationalStatus.aktif
                                              ? AppColors.mintSurface
                                              : const Color(0xFFEFF6FF),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          pond.operationalStatus.label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: pond.operationalStatus ==
                                                    PondOperationalStatus.aktif
                                                ? AppColors.primaryDarkGreen
                                                : const Color(0xFF1D4ED8),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const LeleQuIcon(
                                        LeleQuIconType.chevronRight,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          })
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: user.assignedPondNames
                                .map(
                                  (pondName) => Chip(
                                    backgroundColor:
                                        AppColors.softGreenBackground,
                                    side: const BorderSide(
                                      color: AppColors.borderSoft,
                                    ),
                                    label: Text(pondName),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Pengaturan Akun
                LeleQuFadeSlide(
                  delayMs: 130,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
                          child: Text(
                            'Pengaturan Akun',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDarkGreen,
                            ),
                          ),
                        ),
                        _SettingTile(
                          icon: LeleQuIconType.info,
                          label: 'Informasi Akun & Penugasan',
                          onTap: () => _showAccountInfoDialog(context),
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F2)),
                        _SettingTile(
                          icon: LeleQuIconType.camera,
                          label: 'Ubah Foto Profil',
                          onTap: () =>
                              _showChangeAvatarDialog(context, initials),
                        ),
                        const Divider(height: 1, color: Color(0xFFF1F5F2)),
                        _SettingTile(
                          icon: LeleQuIconType.key,
                          label: 'Ubah Password',
                          onTap: () => _showChangePasswordDialog(context),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Tombol Keluar (Exact prototype soft-red button + scale)
                LeleQuFadeSlide(
                  delayMs: 170,
                  child: LeleQuButton(
                    onTap: () => _confirmLogout(context),
                    backgroundColor: const Color(0xFFFEF2F2),
                    borderColor: const Color(0xFFFECACA),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    borderRadius: 16,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LeleQuIcon(
                          LeleQuIconType.logout,
                          size: 16,
                          color: AppColors.errorText,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Keluar dari Aplikasi',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.errorText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final LeleQuIconType icon;
  final String label;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            LeleQuIcon(icon, size: 17, color: AppColors.primaryDarkGreen),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const LeleQuIcon(
              LeleQuIconType.chevronRight,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final LeleQuIconType icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        LeleQuIcon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
