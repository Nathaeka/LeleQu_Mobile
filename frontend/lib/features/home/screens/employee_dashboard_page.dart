import 'package:flutter/material.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/core/routes/role_guard.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/widgets/lelequ_logo.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';
import 'package:lelequ/features/ponds/screens/employee_pond_detail_page.dart';

class EmployeeDashboardPage extends StatelessWidget {
  final UserModel user;
  final PondMonitoringController controller;
  final ValueChanged<AppRouteId> onNavigate;
  final VoidCallback? onOpenMonitoringForm;
  final VoidCallback? onOpenMonitoringHistory;
  final ValueChanged<String>? onOpenMonitoringForPond;
  final VoidCallback? onOpenHarvestStatus;

  const EmployeeDashboardPage({
    super.key,
    required this.user,
    required this.controller,
    required this.onNavigate,
    this.onOpenMonitoringForm,
    this.onOpenMonitoringHistory,
    this.onOpenMonitoringForPond,
    this.onOpenHarvestStatus,
  });

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  String _todayLabel() {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String _formatDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} · $h:$min WIB';
  }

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

  void _openNotifications(
    BuildContext context,
    List<Pond> ponds,
    List<HarvestRecord> pendingHarvests,
  ) {
    final attentionPonds =
        ponds.where((p) => p.status != PondStatus.normal).toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Notifikasi Operasional',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Tutup'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (attentionPonds.isEmpty && pendingHarvests.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'Semua kolam tanggung jawab Anda dalam kondisi normal.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else ...[
              ...attentionPonds.map(
                (p) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warningBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.name} Perlu Perhatian',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.warningText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'pH ${p.waterPh.toStringAsFixed(1)} · ${p.waterNote}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.warningText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ...pendingHarvests.map(
                (h) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softGreenBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengajuan Panen ${h.pondName} Diproses',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDarkGreen,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Pengajuan panen seluruhnya masih menunggu konfirmasi dari Manager.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openPondDetail(BuildContext context, String pondId) {
    Navigator.of(context).push(
      LeleQuPageRoute<void>(
        builder: (_) => EmployeePondDetailPage(
          pondId: pondId,
          currentUser: user,
          controller: controller,
          onOpenMonitoringForPond: onOpenMonitoringForPond,
          onOpenHarvestStatus: onOpenHarvestStatus,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initials = user.fullName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final ponds = controller.visiblePondsFor(user);
        final normalCount =
            ponds.where((p) => p.status == PondStatus.normal).length;
        final attentionCount = ponds.length - normalCount;
        final logs = controller.visibleLogsFor(user).take(3).toList();
        final pendingHarvests = controller.pendingHarvestsFor(user);
        final hasNotifs = attentionCount > 0 || pendingHarvests.isNotEmpty;

        return Column(
          children: [
            // Exact Prototype Top Brand Bar
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const LeleQuLogo(
                    size: 36,
                    subtitle: 'Kolam Berkah Lele · Pegawai',
                  ),
                  Row(
                    children: [
                      LeleQuTapScale(
                        onTap: () => _openNotifications(
                          context,
                          ponds,
                          pendingHarvests,
                        ),
                        child: Stack(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.softGreenBackground,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.borderSoft),
                              ),
                              alignment: Alignment.center,
                              child: const LeleQuIcon(
                                LeleQuIconType.bell,
                                size: 19,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (hasNotifs)
                              Positioned(
                                top: 7,
                                right: 8,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppColors.warningAccent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      LeleQuTapScale(
                        onTap: () => onNavigate(AppRouteId.profile),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryDarkGreen,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initials,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderSoft),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  // Hero Greeting Banner with exact top-right decorative circle
                  LeleQuFadeSlide(
                    delayMs: 20,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            color: AppColors.primaryDarkGreen,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x26FFFFFF),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const LeleQuIcon(
                                        LeleQuIconType.calendar,
                                        size: 13,
                                        color: AppColors.mintSurface,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _todayLabel(),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.mintSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${_greetingText()}, ${user.fullName}',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.white,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  attentionCount > 0
                                      ? 'Ada $attentionCount kolam perlu perhatian hari ini. Cek kualitas air dan catat monitoring bila diperlukan.'
                                      : 'Semua kolam tanggung jawab Anda dalam kondisi normal hari ini.',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xE6DCFCE7),
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: LeleQuButton(
                                        onTap: () {
                                          if (onOpenMonitoringForm != null) {
                                            onOpenMonitoringForm!();
                                          } else {
                                            onNavigate(AppRouteId.ponds);
                                          }
                                        },
                                        backgroundColor: AppColors.accentGreen,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 10,
                                        ),
                                        child: const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            LeleQuIcon(
                                              LeleQuIconType.plus,
                                              size: 15,
                                              color: AppColors.white,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Catat Monitoring',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: LeleQuButton(
                                        onTap: () =>
                                            onNavigate(AppRouteId.harvest),
                                        backgroundColor:
                                            const Color(0x26FFFFFF),
                                        borderColor: const Color(0x38FFFFFF),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 10,
                                        ),
                                        child: const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            LeleQuIcon(
                                              LeleQuIconType.harvest,
                                              size: 15,
                                              color: AppColors.white,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Catat Panen',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: -24,
                            top: -24,
                            child: IgnorePointer(
                              child: Container(
                                width: 112,
                                height: 112,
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
                  ),
                  const SizedBox(height: 18),

                  // 3 Operational Summary Cards
                  const Text(
                    'RINGKASAN OPERASIONAL',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LeleQuFadeSlide(
                    delayMs: 70,
                    child: Row(
                      children: [
                        Expanded(
                          child: _OperationalKpiTile(
                            icon: LeleQuIconType.pond,
                            iconBg: AppColors.mintSurface,
                            iconColor: AppColors.primaryDarkGreen,
                            value: '${ponds.length}',
                            label: 'Kolam Tugas',
                            valueColor: AppColors.primaryDarkGreen,
                            onTap: () => onNavigate(AppRouteId.ponds),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _OperationalKpiTile(
                            icon: LeleQuIconType.check,
                            iconBg: AppColors.successBackground,
                            iconColor: AppColors.accentGreen,
                            value: '$normalCount',
                            label: 'Kolam Normal',
                            valueColor: AppColors.accentGreen,
                            onTap: () => onNavigate(AppRouteId.ponds),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _OperationalKpiTile(
                            icon: LeleQuIconType.alert,
                            iconBg: AppColors.warningBackground,
                            iconColor: AppColors.warningAccent,
                            value: '$attentionCount',
                            label: 'Perlu Perhatian',
                            valueColor: AppColors.warningText,
                            highlightBorder: attentionCount > 0,
                            onTap: () {
                              final attention = ponds.where(
                                (p) => p.status != PondStatus.normal,
                              );
                              if (attention.isNotEmpty) {
                                _openPondDetail(context, attention.first.id);
                              } else {
                                onNavigate(AppRouteId.ponds);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Daftar Kolam Tanggung Jawab
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kolam Tanggung Jawab',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => onNavigate(AppRouteId.ponds),
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDarkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...ponds.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final pond = entry.value;
                    final activePeriod =
                        controller.activePeriodForPond(pond.id);
                    final isNormal = pond.status == PondStatus.normal;
                    final isBadWater = pond.waterClarity
                        .toLowerCase()
                        .contains('buruk');
                    final hasPendingHarvest = pendingHarvests.any(
                      (h) =>
                          h.pondId == pond.id &&
                          h.confirmationStatus ==
                              HarvestConfirmationStatus.pendingConfirmation,
                    );
                    final estFish = activePeriod?.estimatedFishCount ?? 0;
                    final maxFish = (pond.maxCapacityKg * 8.5).round();
                    final fillRatio = maxFish > 0
                        ? (estFish / maxFish).clamp(0.0, 1.0)
                        : 0.0;

                    return LeleQuFadeSlide(
                      delayMs: 110 + (idx * 45),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isNormal
                                ? AppColors.borderSoft
                                : AppColors.warningBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            pond.name,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            pond.code,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'PJ: ${user.fullName}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    _ConditionPill(
                                      label: pond.status.label,
                                      isNormal: isNormal,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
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
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: 20, color: Color(0xFFF1F5F2)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Est. Populasi',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  '${_formatNumber(estFish)} / ${_formatNumber(maxFish)} ekor',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: fillRatio),
                              duration: const Duration(milliseconds: 520),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) => ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: value,
                                  minHeight: 6,
                                  backgroundColor: const Color(0xFFEAF2ED),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isNormal
                                        ? AppColors.accentGreen
                                        : AppColors.warningAccent,
                                  ),
                                ),
                              ),
                            ),
                            if (hasPendingHarvest) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warningBackground,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.warningBorder,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Menunggu Konfirmasi Manager',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.warningText,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => onOpenHarvestStatus != null
                                          ? onOpenHarvestStatus!()
                                          : onNavigate(AppRouteId.harvest),
                                      child: const Text(
                                        'Cek',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.warningText,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Air: ${isBadWater ? 'Buruk' : 'Baik'} · pH ${pond.waterPh.toStringAsFixed(1)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isBadWater
                                          ? AppColors.errorText
                                          : AppColors.textSecondary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                LeleQuButton(
                                  onTap: () =>
                                      _openPondDetail(context, pond.id),
                                  backgroundColor: AppColors.mintSurface,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  borderRadius: 11,
                                  child: const Text(
                                    'Lihat Detail',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryDarkGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 14),

                  // Monitoring Terbaru
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Monitoring Terbaru',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Bersifat opsional, catat saat diperlukan di lapangan.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (onOpenMonitoringHistory != null) {
                            onOpenMonitoringHistory!();
                          } else {
                            onNavigate(AppRouteId.ponds);
                          }
                        },
                        child: const Text(
                          'Riwayat',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDarkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (logs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.mintSurface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: const LeleQuIcon(
                              LeleQuIconType.monitoring,
                              size: 22,
                              color: AppColors.primaryDarkGreen,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Belum Ada Catatan Monitoring',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Monitoring bersifat opsional. Anda dapat mencatat kondisi air, pakan, atau kesehatan ikan kapan saja saat memeriksa kolam.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          LeleQuButton(
                            onTap: () {
                              if (onOpenMonitoringForm != null) {
                                onOpenMonitoringForm!();
                              } else {
                                onNavigate(AppRouteId.ponds);
                              }
                            },
                            backgroundColor: AppColors.primaryDarkGreen,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: const Text(
                              'Catat Monitoring Sekarang',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...logs.map((log) {
                      final isBad = log.waterCondition
                          .toLowerCase()
                          .contains('buruk');
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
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
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.mintSurface,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    log.pondName,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryDarkGreen,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _formatDateTime(log.recordedAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _MiniTag(
                                  label: isBad ? 'Air Buruk' : 'Air Baik',
                                  bg: isBad
                                      ? AppColors.errorBackground
                                      : AppColors.successBackground,
                                  fg: isBad
                                      ? AppColors.errorText
                                      : AppColors.successText,
                                ),
                                _MiniTag(
                                  label: log.fishActivity,
                                  bg: log.fishActivity == 'Sehat'
                                      ? AppColors.successBackground
                                      : AppColors.warningBackground,
                                  fg: log.fishActivity == 'Sehat'
                                      ? AppColors.successText
                                      : AppColors.warningText,
                                ),
                                _MiniTag(
                                  label: log.feedGiven == true &&
                                          log.feedAmountKg != null
                                      ? 'Pakan: ${log.feedAmountKg!.toStringAsFixed(1)} kg (${log.feedTimeLabel ?? '-'})'
                                      : 'Pakan: Belum',
                                  bg: AppColors.softGreenBackground,
                                  fg: AppColors.textPrimary,
                                ),
                                _MiniTag(
                                  label:
                                      'Mati terdeteksi: ${log.mortalityCount} ekor',
                                  bg: log.mortalityCount > 0
                                      ? AppColors.warningBackground
                                      : AppColors.softGreenBackground,
                                  fg: log.mortalityCount > 0
                                      ? AppColors.warningText
                                      : AppColors.textSecondary,
                                ),
                              ],
                            ),
                            if (log.notes.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                log.notes,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConditionPill extends StatelessWidget {
  final String label;
  final bool isNormal;

  const _ConditionPill({
    required this.label,
    required this.isNormal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: isNormal
            ? AppColors.successBackground
            : AppColors.warningBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isNormal ? const Color(0xFFBBF7D0) : AppColors.warningBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isNormal ? AppColors.accentGreen : AppColors.warningAccent,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isNormal ? AppColors.successText : AppColors.warningText,
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationalKpiTile extends StatelessWidget {
  final LeleQuIconType icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String label;
  final Color valueColor;
  final bool highlightBorder;
  final VoidCallback onTap;

  const _OperationalKpiTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.valueColor,
    this.highlightBorder = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LeleQuTapScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: highlightBorder ? const Color(0xFFFFFBEB) : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                highlightBorder ? AppColors.warningBorder : AppColors.borderSoft,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: LeleQuIcon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: valueColor,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _MiniTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
