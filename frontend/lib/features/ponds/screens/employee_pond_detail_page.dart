import 'package:flutter/material.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';
import 'package:lelequ/features/harvest/screens/employee_harvest_forms.dart';
import 'package:lelequ/features/ponds/screens/employee_period_history_page.dart';

class EmployeePondDetailPage extends StatelessWidget {
  final String pondId;
  final UserModel currentUser;
  final PondMonitoringController controller;
  final ValueChanged<String>? onOpenMonitoringForPond;
  final VoidCallback? onOpenHarvestStatus;

  const EmployeePondDetailPage({
    super.key,
    required this.pondId,
    required this.currentUser,
    required this.controller,
    this.onOpenMonitoringForPond,
    this.onOpenHarvestStatus,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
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
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${_formatDate(dt)}, $h:$m WIB';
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final pond = controller.findPondById(pondId);
        if (pond == null) {
          return const Scaffold(
            body: Center(child: Text('Kolam tidak ditemukan.')),
          );
        }

        final activePeriod = controller.activePeriodForPond(pond.id);
        final completedPeriods = controller
            .periodsForPond(pond.id)
            .where((p) => p.status == PeriodStatus.selesai)
            .toList();
        final pendingHarvests = controller
            .pendingHarvestsFor(currentUser)
            .where((h) => h.pondId == pond.id)
            .toList();
        final pendingReq =
            pendingHarvests.isNotEmpty ? pendingHarvests.first : null;
        final isNormal = pond.status == PondStatus.normal;
        final isBadWater = pond.waterClarity.toLowerCase().contains('buruk') ||
            pond.waterClarity.toLowerCase().contains('keruh');
        final runningDays = activePeriod?.cultureDays ?? 0;

        return Scaffold(
          backgroundColor: AppColors.softGreenBackground,
          body: SafeArea(
            child: Column(
              children: [
                // Sticky Sub-Header (matches Prototype Screen 3)
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      LeleQuTapScale(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.softGreenBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderSoft),
                          ),
                          alignment: Alignment.center,
                          child: const LeleQuIcon(
                            LeleQuIconType.back,
                            size: 19,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Detail ${pond.name}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${pond.code} · Hari ke-$runningDays',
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
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isNormal
                              ? AppColors.successBackground
                              : AppColors.warningBackground,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isNormal
                                ? const Color(0xFFBBF7D0)
                                : AppColors.warningBorder,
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
                                color: isNormal
                                    ? AppColors.accentGreen
                                    : AppColors.warningAccent,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              pond.status.label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isNormal
                                    ? AppColors.successText
                                    : AppColors.warningText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderSoft),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                    children: [
                      if (pendingReq != null) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.warningBackground,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.warningBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 18,
                                color: AppColors.warningText,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Menunggu Konfirmasi Manager',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.warningText,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Pengajuan panen seluruhnya telah dikirim (${_formatDate(pendingReq.harvestDate)}). Periode belum resmi berakhir.',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.warningText,
                                        height: 1.38,
                                      ),
                                    ),
                                    if (onOpenHarvestStatus != null) ...[
                                      const SizedBox(height: 6),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.of(context).pop();
                                          onOpenHarvestStatus!();
                                        },
                                        child: const Text(
                                          'Lihat Status Pengajuan →',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.warningText,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Quick Field Actions
                      LeleQuFadeSlide(
                        delayMs: 20,
                        child: Row(
                          children: [
                            Expanded(
                              child: LeleQuButton(
                                onTap: () {
                                  Navigator.of(context).pop();
                                  onOpenMonitoringForPond?.call(pond.id);
                                },
                                backgroundColor: AppColors.primaryDarkGreen,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 11,
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    LeleQuIcon(
                                      LeleQuIconType.monitoring,
                                      size: 16,
                                      color: AppColors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Catat Monitoring',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: LeleQuButton(
                                onTap: () {
                                  if (activePeriod == null ||
                                      !activePeriod.status.isStocked) {
                                    showLeleQuToast(
                                      context,
                                      'Kolam sedang dalam tahap Persiapan, belum dapat dipanen.',
                                      isWarning: true,
                                    );
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    LeleQuPageRoute<void>(
                                      builder: (_) => EmployeePartialHarvestPage(
                                        initialPondId: pond.id,
                                        currentUser: currentUser,
                                        controller: controller,
                                      ),
                                    ),
                                  );
                                },
                                backgroundColor:
                                    (activePeriod?.status.isStocked ?? false)
                                        ? AppColors.mintSurface
                                        : const Color(0xFFF3F4F6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 11,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    LeleQuIcon(
                                      LeleQuIconType.harvest,
                                      size: 16,
                                      color: (activePeriod?.status.isStocked ??
                                              false)
                                          ? AppColors.primaryDarkGreen
                                          : AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Catat Panen',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: (activePeriod?.status.isStocked ??
                                                false)
                                            ? AppColors.primaryDarkGreen
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // A. Informasi Kolam
                      _CardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'A. Informasi Kolam',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDarkGreen,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.mintSurface,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    pond.operationalStatus.label,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryDarkGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _DetailKeyValue(
                              label: 'Nama & Kode Kolam',
                              value: '${pond.name} (${pond.code})',
                              bold: true,
                            ),
                            const Divider(height: 18, color: Color(0xFFF1F5F2)),
                            _DetailKeyValue(
                              label: 'Status Operasional',
                              value:
                                  '${pond.operationalStatus.label} · ${pond.status.label}',
                            ),
                            const Divider(height: 18, color: Color(0xFFF1F5F2)),
                            _DetailKeyValue(
                              label: 'Penanggung Jawab',
                              value: currentUser.fullName,
                            ),
                            const Divider(height: 18, color: Color(0xFFF1F5F2)),
                            _DetailKeyValue(
                              label: 'Tanggal Mulai Periode',
                              value: _formatDate(activePeriod?.startDate),
                            ),
                            const Divider(height: 18, color: Color(0xFFF1F5F2)),
                            _DetailKeyValue(
                              label: 'Lama Periode Berjalan',
                              value: '$runningDays Hari',
                              valueColor: AppColors.primaryDarkGreen,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // B. Informasi Populasi
                      _CardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'B. Informasi Populasi',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDarkGreen,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _PopMetricTile(
                                    label: 'Populasi Awal Tebar',
                                    value:
                                        '${_formatNumber(activePeriod?.initialSeedCount ?? 0)} ekor',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _PopMetricTile(
                                    label: 'Estimasi Saat Ini',
                                    value:
                                        '${_formatNumber(activePeriod?.estimatedFishCount ?? 0)} ekor',
                                    bg: const Color(0xFFEAFBF0),
                                    borderColor: const Color(0xFFBBF7D0),
                                    labelColor: AppColors.primaryDarkGreen,
                                    valueColor: AppColors.primaryDarkGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _PopMetricTile(
                                    label: 'Kematian Terdeteksi',
                                    value:
                                        '${_formatNumber(activePeriod?.totalMortalityCount ?? 0)} ekor',
                                    bg: const Color(0xFFFFFBEB),
                                    borderColor: AppColors.warningBorder,
                                    labelColor: AppColors.warningText,
                                    valueColor: AppColors.warningText,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _PopMetricTile(
                                    label: 'Panen Sebagian',
                                    value:
                                        '${(activePeriod?.totalHarvestedWeightKg ?? 0).toStringAsFixed(0)} kg (${_formatNumber(activePeriod?.totalHarvestedFishCount ?? 0)})',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LeleQuIcon(
                                  LeleQuIconType.info,
                                  size: 15,
                                  color: AppColors.primaryDarkGreen,
                                ),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Populasi saat ini adalah angka estimasi berdasarkan tebar awal, kematian terdeteksi, dan panen sebagian.',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                      height: 1.38,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // C. Kualitas Air
                      _CardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'C. Kualitas Air',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDarkGreen,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isBadWater
                                        ? AppColors.errorBackground
                                        : AppColors.successBackground,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    isBadWater ? 'Air Buruk' : 'Air Baik',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: isBadWater
                                          ? AppColors.errorText
                                          : AppColors.successText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.softGreenBackground,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderSoft,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'pH Air',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          pond.waterPh.toStringAsFixed(1),
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: (pond.waterPh < 6.5 ||
                                                    pond.waterPh > 8.5)
                                                ? AppColors.errorText
                                                : AppColors.primaryDarkGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.softGreenBackground,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderSoft,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Suhu Air',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Text(
                                          '${pond.waterTempC.toStringAsFixed(1)}°C',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const LeleQuIcon(
                                  LeleQuIconType.clock,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Monitoring terakhir: ${_formatTime(pond.lastMonitoredAt)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // D. Riwayat Periode Sebelumnya (READ-ONLY)
                      _CardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    'D. Riwayat Periode Sebelumnya',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryDarkGreen,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      LeleQuIcon(
                                        LeleQuIconType.lock,
                                        size: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Read-Only',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Data historis periode selesai tidak dapat diubah oleh pegawai.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (completedPeriods.isEmpty)
                              const Text(
                                'Belum ada riwayat periode selesai.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            else
                              ...completedPeriods.map(
                                (per) => IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(
                                        width: 18,
                                        child: Column(
                                          children: [
                                            const SizedBox(height: 12),
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: const BoxDecoration(
                                                color: AppColors.accentGreen,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            Expanded(
                                              child: Container(
                                                width: 2,
                                                color: AppColors.mintSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Container(
                                          margin:
                                              const EdgeInsets.only(bottom: 10),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color:
                                                AppColors.softGreenBackground,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: AppColors.borderSoft,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    'Periode #${per.periodNumber} · ${(per.endDate ?? per.plannedStockingDate).year}',
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors
                                                          .primaryDarkGreen,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${per.cultureDays} hari',
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${_formatDate(per.startDate)} – ${_formatDate(per.endDate)}',
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                              const Divider(
                                                height: 14,
                                                color: AppColors.borderSoft,
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      'Masuk: ${_formatNumber(per.initialSeedCount)} ekor',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: AppColors
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      'Panen: ${per.totalHarvestedWeightKg.toStringAsFixed(0)} kg',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: AppColors
                                                            .accentGreen,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                per.harvestNote,
                                                style: const TextStyle(
                                                  fontSize: 11.5,
                                                  color:
                                                      AppColors.textSecondary,
                                                  height: 1.35,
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
                            const SizedBox(height: 8),
                            LeleQuButton(
                              onTap: () {
                                Navigator.of(context).push(
                                  LeleQuPageRoute<void>(
                                    builder: (_) => EmployeePeriodHistoryPage(
                                      initialPondId: pond.id,
                                      currentUser: currentUser,
                                      controller: controller,
                                    ),
                                  ),
                                );
                              },
                              backgroundColor: AppColors.softGreenBackground,
                              borderColor: const Color(0xFFDCE6DF),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: const Center(
                                child: Text(
                                  'Lihat Halaman Riwayat Periode Lengkap',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDarkGreen,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardContainer extends StatelessWidget {
  final Widget child;

  const _CardContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: child,
    );
  }
}

class _DetailKeyValue extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _DetailKeyValue({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PopMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? bg;
  final Color? borderColor;
  final Color? labelColor;
  final Color? valueColor;

  const _PopMetricTile({
    required this.label,
    required this.value,
    this.bg,
    this.borderColor,
    this.labelColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: bg ?? AppColors.softGreenBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor ?? AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: labelColor ?? AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
