import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/ponds/models/period_start_request_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/harvest/widgets/harvest_form_sheet.dart';
import 'package:lelequ/features/monitoring/widgets/monitoring_form_sheet.dart';
import 'package:lelequ/features/ponds/screens/period_detail_page.dart';
import 'package:lelequ/features/ponds/widgets/period_request_sheet.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class PondDetailPage extends StatelessWidget {
  final String pondId;
  final UserModel currentUser;
  final PondMonitoringController controller;
  final VoidCallback? onEditPond;

  const PondDetailPage({
    super.key,
    required this.pondId,
    required this.currentUser,
    required this.controller,
    this.onEditPond,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String _formatDateTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${_formatDate(dt)} $h:$min';
  }

  Color _statusBg(PondStatus status) {
    switch (status) {
      case PondStatus.normal:
        return AppColors.successBackground;
      case PondStatus.attention:
        return AppColors.warningBackground;
      case PondStatus.critical:
        return AppColors.errorBackground;
    }
  }

  Color _statusText(PondStatus status) {
    switch (status) {
      case PondStatus.normal:
        return AppColors.successText;
      case PondStatus.attention:
        return AppColors.warningText;
      case PondStatus.critical:
        return AppColors.errorText;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final pond = controller.findPondById(pondId);
        if (pond == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Kolam')),
            body: const Center(child: Text('Data kolam tidak ditemukan.')),
          );
        }

        final isManager = currentUser.role == UserRole.manager;
        final activePeriod = controller.activePeriodForPond(pond.id);
        final allPeriods = controller.periodsForPond(pond.id);
        final pendingReq = controller.pendingRequestForPond(pond.id);
        final activeHarvests = activePeriod != null
            ? controller.harvestsForPeriod(activePeriod.id)
            : <HarvestRecord>[];
        final pendingHarvests = activeHarvests
            .where(
              (h) =>
                  h.confirmationStatus ==
                  HarvestConfirmationStatus.pendingConfirmation,
            )
            .toList();
        final logs = controller.logsForPond(pond.id);
        final isStocked = activePeriod?.status.isStocked ?? false;

        return Scaffold(
          appBar: AppBar(
            title: Text(pond.name),
            actions: [
              if (isManager && onEditPond != null)
                IconButton(
                  tooltip: 'Ubah Informasi Kolam',
                  onPressed: onEditPond,
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.borderSoft),
            ),
          ),
          floatingActionButton: isStocked
              ? FloatingActionButton.extended(
                  backgroundColor: AppColors.primaryDarkGreen,
                  foregroundColor: AppColors.white,
                  onPressed: () {
                    showMonitoringFormSheet(
                      context: context,
                      currentUser: currentUser,
                      controller: controller,
                      initialPond: pond,
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah Monitoring'),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
            children: [
              // A. Informasi Permanen Kolam & Status Operasional
              _SectionCard(
                title: 'A. Identitas Permanen & Status Kolam',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBg(pond.status),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    pond.status.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusText(pond.status),
                    ),
                  ),
                ),
                children: [
                  _DetailRow(label: 'Nama Kolam', value: pond.name),
                  _DetailRow(label: 'ID Kolam', value: pond.code),
                  _DetailRow(label: 'Tipe / Konstruksi', value: pond.type),
                  _DetailRow(label: 'Lokasi Kolam', value: pond.location),
                  _DetailRow(label: 'Kategori Kolam', value: pond.category.label),
                  _DetailRow(
                    label: 'Status Operasional Kolam',
                    value: pond.operationalStatus.label,
                  ),
                  if (isManager) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: PondOperationalStatus.values.map((st) {
                        final selected = pond.operationalStatus == st;
                        return ChoiceChip(
                          label: Text(st.label),
                          selected: selected,
                          onSelected: (_) {
                            final err = controller.updatePondOperationalStatus(
                              currentUser,
                              pond.id,
                              st,
                            );
                            if (err != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(err),
                                  backgroundColor: AppColors.errorText,
                                ),
                              );
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // B. Periode Budidaya Aktif & Aksi Siklus
              _SectionCard(
                title: activePeriod != null
                    ? 'B. Periode Aktif — Periode ${activePeriod.periodNumber}'
                    : 'B. Siklus Budidaya Kolam',
                subtitle: activePeriod != null
                    ? 'Status Periode: ${activePeriod.status.label}'
                    : 'Tidak ada periode aktif. Identitas kolam tetap tersimpan untuk periode berikutnya.',
                children: [
                  if (pendingHarvests.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Panen Seluruhnya Menunggu Konfirmasi Manager (${pendingHarvests.first.weightKg.toStringAsFixed(1)} kg oleh ${pendingHarvests.first.officerName})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warningText,
                            ),
                          ),
                          if (isManager) ...[
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed: () {
                                final err = controller.confirmHarvestRecord(
                                  currentUser,
                                  pendingHarvests.first.id,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err ??
                                          'Panen penuh dikonfirmasi, stok masuk 1x & periode ditutup.',
                                    ),
                                    backgroundColor: err != null
                                        ? AppColors.errorText
                                        : AppColors.primaryDarkGreen,
                                  ),
                                );
                              },
                              child: const Text('Konfirmasi Panen & Tutup Periode'),
                            ),
                          ],
                        ],
                      ),
                    ),

                  if (activePeriod == null) ...[
                    if (pendingReq != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warningBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengajuan Periode ${pendingReq.proposedPeriodNumber} (${pendingReq.status.label})',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warningText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Diajukan oleh ${pendingReq.requestedBy}: ${pendingReq.seedCount} ekor (${pendingReq.initialWeightKg.toStringAsFixed(1)} kg)\n'
                              'Rencana tebar: ${_formatDate(pendingReq.plannedStockingDate)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (isManager) ...[
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: () => showReviewRequestDialog(
                                  context: context,
                                  currentUser: currentUser,
                                  controller: controller,
                                  request: pendingReq,
                                ),
                                child: const Text('Tinjau Pengajuan'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ] else ...[
                      FilledButton.icon(
                        onPressed: () => showStartPeriodSheet(
                          context: context,
                          currentUser: currentUser,
                          controller: controller,
                          pond: pond,
                        ),
                        icon: const Icon(Icons.play_circle_outline_rounded),
                        label: Text(
                          isManager
                              ? 'Mulai Periode ${controller.nextPeriodNumberForPond(pond.id)}'
                              : 'Ajukan Periode ${controller.nextPeriodNumberForPond(pond.id)}',
                        ),
                      ),
                    ],
                  ] else ...[
                    _DetailRow(
                      label: 'Status Periode',
                      value: activePeriod.status.label,
                    ),
                    _DetailRow(
                      label: 'Tanggal Penebaran',
                      value: activePeriod.startDate != null
                          ? _formatDate(activePeriod.startDate)
                          : 'Menunggu Konfirmasi (Rencana ${_formatDate(activePeriod.plannedStockingDate)})',
                    ),
                    _DetailRow(
                      label: 'Lama Masa Budidaya',
                      value: '${activePeriod.cultureDays} hari',
                    ),
                    _DetailRow(
                      label: 'Sumber Bibit',
                      value: activePeriod.seedSource,
                    ),
                    _DetailRow(
                      label: 'Bibit Awal (Aktual)',
                      value: '${activePeriod.initialSeedCount} ekor',
                    ),
                    _DetailRow(
                      label: 'Estimasi Populasi Berjalan',
                      value: '~${activePeriod.estimatedFishCount} ekor',
                    ),
                    _DetailRow(
                      label: 'Estimasi Berat Total',
                      value:
                          '~${activePeriod.estimatedWeightKg.toStringAsFixed(1)} kg',
                    ),
                    _DetailRow(
                      label: 'Total Panen Periode Ini',
                      value:
                          '${activePeriod.totalHarvestedWeightKg.toStringAsFixed(1)} kg (${activePeriod.totalHarvestedFishCount} ekor)',
                    ),
                    _DetailRow(
                      label: 'Catatan Kematian (Terpisah)',
                      value: activePeriod.mortalityNote,
                    ),
                    _DetailRow(
                      label: 'Catatan Panen',
                      value: activePeriod.harvestNote,
                    ),
                    const SizedBox(height: 12),

                    // Tombol aksi siklus aktif
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (activePeriod.status ==
                                PeriodStatus.menungguPenebaran &&
                            isManager)
                          FilledButton.icon(
                            onPressed: () => showConfirmStockingDialog(
                              context: context,
                              currentUser: currentUser,
                              controller: controller,
                              period: activePeriod,
                            ),
                            icon: const Icon(Icons.check_circle_outline, size: 18),
                            label: const Text('Konfirmasi Penebaran Bibit'),
                          ),
                        if (isStocked)
                          FilledButton.icon(
                            onPressed: () => showHarvestFormSheet(
                              context: context,
                              currentUser: currentUser,
                              controller: controller,
                              pond: pond,
                              activePeriod: activePeriod,
                            ),
                            icon: const Icon(Icons.inventory_outlined, size: 18),
                            label: const Text('Catat Panen'),
                          ),
                        if (isManager && isStocked) ...[
                          if (activePeriod.status != PeriodStatus.siapPanen)
                            OutlinedButton(
                              onPressed: () => controller.updateActivePeriodStage(
                                actor: currentUser,
                                periodId: activePeriod.id,
                                newStatus: PeriodStatus.siapPanen,
                              ),
                              child: const Text('Tandai Siap Panen'),
                            ),
                          if (activePeriod.status == PeriodStatus.siapPanen)
                            OutlinedButton(
                              onPressed: () => controller.updateActivePeriodStage(
                                actor: currentUser,
                                periodId: activePeriod.id,
                                newStatus: PeriodStatus.pembesaran,
                              ),
                              child: const Text('Kembalikan ke Pembesaran'),
                            ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              // C. Riwayat Periode Budidaya
              _SectionCard(
                title: 'C. Riwayat Periode Budidaya (${allPeriods.length})',
                subtitle:
                    'Riwayat setiap siklus tersimpan terpisah dan periode Selesai bersifat read-only.',
                children: [
                  if (allPeriods.isEmpty)
                    const Text(
                      'Belum ada periode budidaya tercatat.',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  else
                    ...allPeriods.map((per) {
                      final isDone = per.status == PeriodStatus.selesai;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PeriodDetailPage(
                                  periodId: per.id,
                                  currentUser: currentUser,
                                  controller: controller,
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.softGreenBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderSoft),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Periode ${per.periodNumber}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDone
                                            ? AppColors.mintSurface
                                            : AppColors.successBackground,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        per.status.label,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryDarkGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tebar: ${_formatDate(per.startDate)} · Selesai: ${per.endDate != null ? _formatDate(per.endDate) : 'Aktif'}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  'Bibit awal: ${per.initialSeedCount} ekor · Total panen: ${per.totalHarvestedWeightKg.toStringAsFixed(1)} kg',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
              const SizedBox(height: 14),

              // D. Pemeriksaan Kesehatan & Kondisi Air Manual (Tanpa DO & Tanpa Amonia)
              _SectionCard(
                title: 'D. Kondisi Air & Kesehatan Terbaru (Manual)',
                subtitle:
                    'Terakhir diperiksa ${_formatDateTime(pond.lastMonitoredAt)} oleh ${pond.lastMonitoredBy}',
                children: [
                  _DetailRow(
                    label: 'Suhu Air',
                    value: '${pond.waterTempC.toStringAsFixed(1)} °C',
                  ),
                  _DetailRow(
                    label: 'pH Air',
                    value: pond.waterPh.toStringAsFixed(1),
                  ),
                  _DetailRow(
                    label: 'Kejernihan / Warna Air',
                    value: pond.waterClarity,
                  ),
                  _DetailRow(
                    label: 'Kebersihan Air',
                    value: pond.waterCleanliness,
                  ),
                  _DetailRow(label: 'Aktivitas Ikan', value: pond.fishActivity),
                  _DetailRow(label: 'Nafsu Makan', value: pond.fishAppetite),
                  _DetailRow(
                    label: 'Kondisi Fisik Ikan',
                    value: pond.physicalCondition,
                  ),
                  _DetailRow(
                    label: 'Catatan Pemeriksaan',
                    value: pond.healthSummaryNote,
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // E. Riwayat Monitoring
              _SectionCard(
                title: 'E. Riwayat Monitoring (${logs.length})',
                children: [
                  if (logs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Belum ada riwayat monitoring untuk kolam ini.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  else
                    ...List.generate(logs.length, (index) {
                      final log = logs[index];
                      final isLast = index == logs.length - 1;
                      final logPeriod = controller.findPeriodById(log.periodId);
                      final isPeriodReadOnly =
                          logPeriod?.status == PeriodStatus.selesai;

                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: isLast
                              ? null
                              : const Border(
                                  bottom: BorderSide(color: AppColors.borderSoft),
                                ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _statusBg(log.resultStatus),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        log.resultStatus.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _statusText(log.resultStatus),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.mintSurface,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Periode ${log.periodNumber}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryDarkGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Text(
                                      _formatDateTime(log.recordedAt),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    if (isManager && !isPeriodReadOnly) ...[
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: 'Ubah Catatan',
                                        onPressed: () {
                                          showMonitoringFormSheet(
                                            context: context,
                                            currentUser: currentUser,
                                            controller: controller,
                                            initialPond: pond,
                                            editingRecord: log,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        tooltip: 'Hapus Catatan',
                                        onPressed: () async {
                                          final ok = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: const Text(
                                                'Hapus Catatan Monitoring',
                                              ),
                                              content: const Text(
                                                'Yakin ingin menghapus catatan monitoring ini?',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.of(ctx).pop(false),
                                                  child: const Text('Batal'),
                                                ),
                                                FilledButton(
                                                  onPressed: () =>
                                                      Navigator.of(ctx).pop(true),
                                                  child: const Text('Hapus'),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (ok == true) {
                                            controller.deleteMonitoringRecord(
                                              currentUser,
                                              log.id,
                                            );
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: AppColors.errorText,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Petugas: ${log.officerName}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Air: Suhu ${log.waterTempC}°C · pH ${log.waterPh} · ${log.waterCondition} (${log.waterCleanliness})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              'Kesehatan: ${log.fishActivity} · Nafsu makan ${log.fishAppetite} · Mati ${log.mortalityCount} ekor',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (log.notes.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Catatan: ${log.notes}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    this.subtitle,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 155,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
