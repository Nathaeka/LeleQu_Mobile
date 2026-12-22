import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/ponds/models/period_start_request_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

Future<void> showStartPeriodSheet({
  required BuildContext context,
  required UserModel currentUser,
  required PondMonitoringController controller,
  required Pond pond,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _StartPeriodSheetBody(
      currentUser: currentUser,
      controller: controller,
      pond: pond,
    ),
  );
}

class _StartPeriodSheetBody extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;
  final Pond pond;

  const _StartPeriodSheetBody({
    required this.currentUser,
    required this.controller,
    required this.pond,
  });

  @override
  State<_StartPeriodSheetBody> createState() => _StartPeriodSheetBodyState();
}

class _StartPeriodSheetBodyState extends State<_StartPeriodSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _seedCountController = TextEditingController(text: '5000');
  final _initialWeightController = TextEditingController(text: '40');
  final _seedSourceController =
      TextEditingController(text: 'Unit Pembenihan LeleQu');
  final _notesController = TextEditingController();
  DateTime _plannedDate = DateTime.now().add(const Duration(days: 1));
  bool _confirmStockingNow = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _seedCountController.dispose();
    _initialWeightController.dispose();
    _seedSourceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _plannedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() => _plannedDate = picked);
    }
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final seedCount = int.tryParse(_seedCountController.text.trim()) ?? 0;
    final weightKg =
        double.tryParse(_initialWeightController.text.replaceAll(',', '.').trim()) ??
            0;
    final isManager = widget.currentUser.role == UserRole.manager;

    setState(() => _isSubmitting = true);
    String? error;
    try {
      if (isManager) {
        await widget.controller.syncCreatePeriodToApi({
          'pondId': widget.pond.id,
          'startDate': _plannedDate.toUtc().toIso8601String(),
          'seedSource': _seedSourceController.text.trim(),
          'initialSeedCount': seedCount,
          'estimatedWeightKg': weightKg,
        });
      } else {
        await widget.controller.syncCreatePeriodRequestToApi({
          'pondId': widget.pond.id,
          'seedCount': seedCount,
          'initialWeightKg': weightKg,
          'plannedStockingDate': _plannedDate.toUtc().toIso8601String(),
          'seedSource': _seedSourceController.text.trim(),
          'notes': _notesController.text.trim(),
        });
      }
    } catch (e) {
      error = 'Gagal menyimpan periode ke server: $e';
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.errorText),
      );
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isManager
              ? 'Periode baru ${widget.pond.name} berhasil dibuat.'
              : 'Pengajuan periode baru ${widget.pond.name} dikirim ke Manager.',
        ),
        backgroundColor: AppColors.primaryDarkGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isManager = widget.currentUser.role == UserRole.manager;
    final nextNum = widget.controller.nextPeriodNumberForPond(widget.pond.id);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderSoft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isManager
                    ? 'Mulai Periode $nextNum — ${widget.pond.name}'
                    : 'Ajukan Periode $nextNum — ${widget.pond.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isManager
                    ? 'Nomor periode otomatis bertambah. Satu kolam hanya dapat menjalankan 1 periode aktif.'
                    : 'Pengajuan akan ditinjau oleh Manager sebelum berstatus Menunggu Penebaran.',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _seedCountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Bibit (ekor)',
                      ),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n <= 0) return 'Isi > 0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _initialWeightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Berat Awal (kg)',
                      ),
                      validator: (v) {
                        final n = double.tryParse(
                          (v ?? '').replaceAll(',', '.').trim(),
                        );
                        if (n == null || n <= 0) return 'Isi > 0';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Rencana Tanggal Penebaran',
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                  ),
                  child: Text(_formatDate(_plannedDate)),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _seedSourceController,
                decoration: const InputDecoration(labelText: 'Sumber Bibit'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              if (isManager)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Konfirmasi Penebaran Langsung',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _confirmStockingNow
                        ? 'Periode langsung aktif (Pembesaran).'
                        : 'Periode masuk antrean Menunggu Penebaran.',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _confirmStockingNow,
                  onChanged: (val) => setState(() => _confirmStockingNow = val),
                )
              else
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Pengajuan (Opsional)',
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isManager
                            ? 'Buat Periode $nextNum'
                            : 'Kirim Pengajuan Periode',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showReviewRequestDialog({
  required BuildContext context,
  required UserModel currentUser,
  required PondMonitoringController controller,
  required PeriodStartRequest request,
}) {
  final noteController = TextEditingController();
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Tinjau Pengajuan — ${request.pondName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Periode ${request.proposedPeriodNumber} · Diajukan oleh ${request.requestedBy}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            'Bibit: ${request.seedCount} ekor (${request.initialWeightKg.toStringAsFixed(1)} kg)\n'
            'Sumber: ${request.seedSource}\n'
            'Catatan: ${request.notes}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            decoration: const InputDecoration(
              labelText: 'Catatan Persetujuan / Penolakan',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            String? err;
            try {
              await controller.syncRejectPeriodRequestToApi(request.id);
            } catch (e) {
              err = 'Gagal menolak pengajuan: $e';
            }
            if (ctx.mounted) Navigator.of(ctx).pop();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(err ?? 'Pengajuan ditolak.'),
                backgroundColor:
                    err != null ? AppColors.errorText : AppColors.warningText,
              ),
            );
          },
          child: const Text(
            'Tolak',
            style: TextStyle(color: AppColors.errorText),
          ),
        ),
        FilledButton(
          onPressed: () async {
            String? err;
            try {
              await controller.syncApprovePeriodRequestToApi(request.id);
            } catch (e) {
              err = 'Gagal menyetujui pengajuan: $e';
            }
            if (ctx.mounted) Navigator.of(ctx).pop();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  err ?? 'Pengajuan disetujui dan periode baru aktif.',
                ),
                backgroundColor: err != null
                    ? AppColors.errorText
                    : AppColors.primaryDarkGreen,
              ),
            );
          },
          child: const Text('Setujui'),
        ),
      ],
    ),
  );
}

Future<void> showConfirmStockingDialog({
  required BuildContext context,
  required UserModel currentUser,
  required PondMonitoringController controller,
  required CultivationPeriod period,
}) {
  final seedCtrl = TextEditingController(text: '${period.initialSeedCount}');
  final weightCtrl =
      TextEditingController(text: period.estimatedWeightKg.toStringAsFixed(1));

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Konfirmasi Penebaran — ${period.pondName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Konfirmasi penebaran aktual untuk Periode ${period.periodNumber} agar siklus aktif dan dapat dimonitoring.',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: seedCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Bibit Aktual (ekor)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: weightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Berat Awal (kg)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final err = controller.confirmPeriodStocking(
              actor: currentUser,
              periodId: period.id,
              actualSeedCount: int.tryParse(seedCtrl.text.trim()),
              actualWeightKg: double.tryParse(
                weightCtrl.text.replaceAll(',', '.').trim(),
              ),
            );
            Navigator.of(ctx).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  err ??
                      'Penebaran Periode ${period.periodNumber} dikonfirmasi aktif.',
                ),
                backgroundColor: err != null
                    ? AppColors.errorText
                    : AppColors.primaryDarkGreen,
              ),
            );
          },
          child: const Text('Konfirmasi Tebar'),
        ),
      ],
    ),
  );
}
