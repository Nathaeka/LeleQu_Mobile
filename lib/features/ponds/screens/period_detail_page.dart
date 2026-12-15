import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class PeriodDetailPage extends StatelessWidget {
  final String periodId;
  final UserModel currentUser;
  final PondMonitoringController controller;

  const PeriodDetailPage({
    super.key,
    required this.periodId,
    required this.currentUser,
    required this.controller,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Belum ditebar';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  String _formatDateTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${_formatDate(dt)} $h:$min';
  }

  Future<void> _openHistoricalCorrectionDialog(
    BuildContext context,
    CultivationPeriod period,
  ) async {
    final seedCtrl = TextEditingController(text: '${period.initialSeedCount}');
    final harvestWeightCtrl = TextEditingController(
      text: period.totalHarvestedWeightKg.toStringAsFixed(1),
    );
    final mortalityCtrl =
        TextEditingController(text: '${period.totalMortalityCount}');
    final noteCtrl = TextEditingController(text: period.harvestNote);
    final reasonCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Koreksi Data Historis — Periode ${period.periodNumber}'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Periode selesai bersifat read-only. Perubahan hanya diperbolehkan oleh Manager dengan alasan audit yang jelas.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: seedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Bibit Awal (ekor)',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: harvestWeightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Total Hasil Panen (kg)',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: mortalityCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Total Kematian (ekor)',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Panen Periode',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: reasonCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alasan Koreksi (Wajib)',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Alasan koreksi wajib diisi'
                      : null,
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
              final err = controller.correctCompletedPeriod(
                actor: currentUser,
                periodId: period.id,
                initialSeedCount:
                    int.tryParse(seedCtrl.text.trim()) ?? period.initialSeedCount,
                totalHarvestedWeightKg: double.tryParse(
                      harvestWeightCtrl.text.replaceAll(',', '.').trim(),
                    ) ??
                    period.totalHarvestedWeightKg,
                totalMortalityCount: int.tryParse(mortalityCtrl.text.trim()) ??
                    period.totalMortalityCount,
                harvestNote: noteCtrl.text.trim(),
                reason: reasonCtrl.text.trim(),
              );
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err ?? 'Koreksi historis tersimpan dengan jejak audit.'),
                  backgroundColor: err != null
                      ? AppColors.errorText
                      : AppColors.primaryDarkGreen,
                ),
              );
            },
            child: const Text('Simpan Koreksi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isManager = currentUser.role == UserRole.manager;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final period = controller.findPeriodById(periodId);
        if (period == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Periode')),
            body: const Center(child: Text('Periode tidak ditemukan.')),
          );
        }

        final harvests = controller.harvestsForPeriod(period.id);
        final logs = controller.logsForPeriod(period.id);
        final activities = controller.activitiesForPeriod(period.id);
        final isCompleted = period.status == PeriodStatus.selesai;

        return Scaffold(
          appBar: AppBar(
            title: Text('${period.pondName} — Periode ${period.periodNumber}'),
            actions: [
              if (isCompleted && isManager)
                TextButton.icon(
                  onPressed: () =>
                      _openHistoricalCorrectionDialog(context, period),
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Koreksi'),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.borderSoft),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (isCompleted)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.mintSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: AppColors.primaryDarkGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isManager
                              ? 'Periode selesai (Read-Only). Gunakan tombol Koreksi jika ada pembaruan audit resmi.'
                              : 'Periode selesai (Read-Only). Riwayat tersimpan permanen untuk arsip budidaya.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryDarkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Ringkasan Periode
              _CardBlock(
                title: 'Ringkasan Periode ${period.periodNumber}',
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.mintSurface
                        : AppColors.successBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    period.status.label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDarkGreen,
                    ),
                  ),
                ),
                children: [
                  _RowItem('Tanggal Tebar', _formatDate(period.startDate)),
                  _RowItem(
                    'Tanggal Selesai',
                    period.endDate != null
                        ? _formatDate(period.endDate)
                        : 'Masih berjalan (${period.cultureDays} hari)',
                  ),
                  _RowItem('Sumber Bibit', period.seedSource),
                  _RowItem('Bibit Awal (Aktual)', '${period.initialSeedCount} ekor'),
                  _RowItem(
                    'Estimasi Populasi Berjalan',
                    '~${period.estimatedFishCount} ekor',
                  ),
                  _RowItem(
                    'Estimasi Berat Berjalan',
                    '~${period.estimatedWeightKg.toStringAsFixed(1)} kg',
                  ),
                  _RowItem(
                    'Total Panen Periode',
                    '${period.totalHarvestedWeightKg.toStringAsFixed(1)} kg (${period.totalHarvestedFishCount} ekor)',
                  ),
                  _RowItem(
                    'Total Kematian (Terpisah dari Panen)',
                    '${period.totalMortalityCount} ekor',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Riwayat Panen
              _CardBlock(
                title: 'Riwayat Panen Periode (${harvests.length})',
                children: [
                  if (harvests.isEmpty)
                    const Text(
                      'Belum ada catatan panen pada periode ini.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    )
                  else
                    ...harvests.map((h) {
                      final isPending = h.confirmationStatus ==
                          HarvestConfirmationStatus.pendingConfirmation;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${h.harvestType.label} · ${h.weightKg.toStringAsFixed(1)} kg',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  h.confirmationStatus.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isPending
                                        ? AppColors.warningText
                                        : AppColors.successText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_formatDateTime(h.harvestDate)} · Petugas: ${h.officerName}'
                              '${h.fishCount != null ? ' · ${h.fishCount} ekor' : ''}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (h.notes.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                h.notes,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                            if (isPending && isManager) ...[
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: () {
                                  final err = controller.confirmHarvestRecord(
                                    currentUser,
                                    h.id,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        err ??
                                            'Panen dikonfirmasi & stok disinkronkan.',
                                      ),
                                      backgroundColor: err != null
                                          ? AppColors.errorText
                                          : AppColors.primaryDarkGreen,
                                    ),
                                  );
                                },
                                child: const Text('Konfirmasi & Tutup Periode'),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                ],
              ),
              const SizedBox(height: 14),

              // Riwayat Monitoring Periode
              _CardBlock(
                title: 'Monitoring Periode (${logs.length})',
                children: [
                  if (logs.isEmpty)
                    const Text(
                      'Belum ada catatan monitoring pada periode ini.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    )
                  else
                    ...logs.map(
                      (log) => Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.borderSoft),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${log.resultStatus.label} · ${log.officerName}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  _formatDateTime(log.recordedAt),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Suhu ${log.waterTempC}°C · pH ${log.waterPh} · ${log.waterCondition} · Mati ${log.mortalityCount} ekor',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (log.notes.isNotEmpty)
                              Text(
                                log.notes,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              if (period.historicalCorrections.isNotEmpty) ...[
                const SizedBox(height: 14),
                _CardBlock(
                  title:
                      'Log Koreksi Historis (${period.historicalCorrections.length})',
                  children: period.historicalCorrections
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            '• ${_formatDateTime(c.correctedAt)} oleh ${c.correctedBy}\n'
                            '  Alasan: ${c.reason}\n  ${c.summary}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],

              if (activities.isNotEmpty) ...[
                const SizedBox(height: 14),
                _CardBlock(
                  title: 'Aktivitas Terkait Periode (${activities.length})',
                  children: activities
                      .map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${a.title} · ${_formatDateTime(a.timestamp)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${a.detail} (${a.actorName})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CardBlock extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final List<Widget> children;

  const _CardBlock({
    required this.title,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;

  const _RowItem(this.label, this.value);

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
