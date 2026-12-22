import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

Future<void> showHarvestFormSheet({
  required BuildContext context,
  required UserModel currentUser,
  required PondMonitoringController controller,
  required Pond pond,
  required CultivationPeriod activePeriod,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _HarvestFormSheetBody(
      currentUser: currentUser,
      controller: controller,
      pond: pond,
      activePeriod: activePeriod,
    ),
  );
}

class _HarvestFormSheetBody extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;
  final Pond pond;
  final CultivationPeriod activePeriod;

  const _HarvestFormSheetBody({
    required this.currentUser,
    required this.controller,
    required this.pond,
    required this.activePeriod,
  });

  @override
  State<_HarvestFormSheetBody> createState() => _HarvestFormSheetBodyState();
}

class _HarvestFormSheetBodyState extends State<_HarvestFormSheetBody> {
  final _formKey = GlobalKey<FormState>();
  HarvestType _harvestType = HarvestType.partial;
  DateTime _harvestDate = DateTime.now();
  late TextEditingController _weightController;
  late TextEditingController _fishCountController;
  late TextEditingController _notesController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _fishCountController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _fishCountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _harvestDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_harvestDate),
    );
    if (pickedTime == null || !mounted) return;
    setState(() {
      _harvestDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final weightKg =
        double.parse(_weightController.text.replaceAll(',', '.').trim());
    final rawFish = _fishCountController.text.trim();
    final fishCount = rawFish.isEmpty ? null : int.tryParse(rawFish);
    final isManager = widget.currentUser.role == UserRole.manager;

    final consequence = _harvestType == HarvestType.partial
        ? 'Periode budidaya tetap berjalan dan estimasi populasi/berat kolam akan dikurangi sesuai hasil panen.'
        : isManager
            ? 'Periode ${widget.activePeriod.periodNumber} akan langsung ditutup (Selesai) dan kolam masuk status Pasca Panen.'
            : 'Pengajuan panen seluruhnya akan dikirim ke Admin/Manager untuk konfirmasi penutupan periode.';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          _harvestType == HarvestType.full && !isManager
              ? 'Konfirmasi Pengajuan Panen Seluruhnya'
              : 'Konfirmasi ${_harvestType.label}',
        ),
        content: Text(
          'Kolam: ${widget.pond.name} (Periode ${widget.activePeriod.periodNumber})\n'
          'Berat Panen: ${weightKg.toStringAsFixed(1)} kg\n'
          'Jumlah Ekor: ${fishCount != null ? '$fishCount ekor' : 'Tidak dihitung'}\n\n'
          '$consequence',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              _harvestType == HarvestType.full && !isManager
                  ? 'Ajukan Sekarang'
                  : 'Catat Panen',
            ),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    setState(() => _isSubmitting = true);
    String? error;
    try {
      await widget.controller.syncCreateHarvestToApi({
        'pondId': widget.pond.id,
        'periodId': widget.activePeriod.id,
        'harvestType': _harvestType == HarvestType.full ? 'FULL' : 'PARTIAL',
        'fishCount': ?fishCount,
        'weightKg': weightKg,
        'notes': _notesController.text.trim(),
        'harvestDate': _harvestDate.toUtc().toIso8601String(),
      });
    } catch (e) {
      error = 'Gagal menyimpan panen ke server: $e';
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
          _harvestType == HarvestType.full && !isManager
              ? 'Pengajuan panen seluruhnya dikirim. Menunggu konfirmasi Manager untuk penutupan periode.'
              : '${_harvestType.label} berhasil dicatat dan disinkronkan ke stok.',
        ),
        backgroundColor: AppColors.primaryDarkGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isManager = widget.currentUser.role == UserRole.manager;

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
                'Pencatatan Panen — ${widget.pond.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Periode ${widget.activePeriod.periodNumber} · Est. ${widget.activePeriod.estimatedFishCount} ekor (${widget.activePeriod.estimatedWeightKg.toStringAsFixed(1)} kg).',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<HarvestType>(
                initialValue: _harvestType,
                decoration: const InputDecoration(labelText: 'Jenis Panen'),
                items: HarvestType.values
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _harvestType = val);
                },
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _harvestType == HarvestType.full && !isManager
                      ? AppColors.warningBackground
                      : AppColors.mintSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _harvestType == HarvestType.partial
                      ? 'Panen Sebagian: Mencatat hasil panen bertahap sementara periode budidaya tetap jalan.'
                      : isManager
                          ? 'Panen Seluruhnya: Mengonfirmasi hasil akhir dan langsung menutup periode menjadi Selesai.'
                          : 'Panen Seluruhnya: Diajukan ke Manager dan menunggu konfirmasi sebelum periode ditutup.',
                  style: TextStyle(
                    fontSize: 12,
                    color: _harvestType == HarvestType.full && !isManager
                        ? AppColors.warningText
                        : AppColors.primaryDarkGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDateTime,
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal & Waktu Panen',
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                  ),
                  child: Text(_formatDateTime(_harvestDate)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Berat Panen (kg)',
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(
                          (v ?? '').replaceAll(',', '.').trim(),
                        );
                        if (parsed == null || parsed <= 0) {
                          return 'Isi berat > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _fishCountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Ekor (Opsional)',
                      ),
                      validator: (v) {
                        final raw = (v ?? '').trim();
                        if (raw.isEmpty) return null;
                        final parsed = int.tryParse(raw);
                        if (parsed == null || parsed <= 0) {
                          return 'Isi angka > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Keterangan Panen (Opsional)',
                  hintText:
                      'Contoh: Sortir ukuran 8 ekor/kg untuk pengiriman...',
                ),
              ),
              const SizedBox(height: 18),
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
                        _harvestType == HarvestType.full && !isManager
                            ? 'Ajukan Panen Seluruhnya'
                            : 'Simpan ${_harvestType.label}',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
