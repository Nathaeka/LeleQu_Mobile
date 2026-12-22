import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/monitoring/models/monitoring_record_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

Future<void> showMonitoringFormSheet({
  required BuildContext context,
  required UserModel currentUser,
  required PondMonitoringController controller,
  Pond? initialPond,
  MonitoringRecord? editingRecord,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return _MonitoringFormSheetBody(
        currentUser: currentUser,
        controller: controller,
        initialPond: initialPond,
        editingRecord: editingRecord,
      );
    },
  );
}

class _MonitoringFormSheetBody extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;
  final Pond? initialPond;
  final MonitoringRecord? editingRecord;

  const _MonitoringFormSheetBody({
    required this.currentUser,
    required this.controller,
    this.initialPond,
    this.editingRecord,
  });

  @override
  State<_MonitoringFormSheetBody> createState() =>
      _MonitoringFormSheetBodyState();
}

class _MonitoringFormSheetBodyState extends State<_MonitoringFormSheetBody> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedPondId;
  late DateTime _selectedDateTime;
  late TextEditingController _tempController;
  late TextEditingController _phController;
  late TextEditingController _symptomsController;
  late TextEditingController _suspectedIssueController;
  late TextEditingController _mortalityController;
  late TextEditingController _notesController;

  String _waterCondition = 'Jernih Hijau';
  String _waterCleanliness = 'Bersih';
  String _fishActivity = 'Aktif Merata';
  String _fishAppetite = 'Sangat Baik';
  String _feedResponse = 'Responsif Cepat';
  String _physicalCondition = 'Sehat & Mulus';
  PondStatus _resultStatus = PondStatus.normal;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final stockedPonds = widget.controller
        .visiblePondsFor(widget.currentUser)
        .where(
          (p) =>
              widget.controller.activePeriodForPond(p.id)?.status.isStocked ??
              false,
        )
        .toList();

    final editing = widget.editingRecord;
    Pond? defaultPond = widget.initialPond;
    if (defaultPond == null ||
        (widget.controller.activePeriodForPond(defaultPond.id)?.status.isStocked !=
                true &&
            editing == null)) {
      defaultPond = stockedPonds.isNotEmpty ? stockedPonds.first : widget.initialPond;
    }

    _selectedPondId = editing?.pondId ?? defaultPond?.id ?? '';
    _selectedDateTime = editing?.recordedAt ?? DateTime.now();

    _tempController = TextEditingController(
      text: (editing?.waterTempC ?? defaultPond?.waterTempC ?? 28.5).toString(),
    );
    _phController = TextEditingController(
      text: (editing?.waterPh ?? defaultPond?.waterPh ?? 7.2).toString(),
    );
    _symptomsController = TextEditingController(
      text: editing?.symptoms ?? '',
    );
    _suspectedIssueController = TextEditingController(
      text: editing?.suspectedIssue ?? '',
    );
    _mortalityController = TextEditingController(
      text: (editing?.mortalityCount ?? 0).toString(),
    );
    _notesController = TextEditingController(
      text: editing?.notes ?? '',
    );

    if (editing != null) {
      _waterCondition = editing.waterCondition;
      _waterCleanliness = editing.waterCleanliness;
      _fishActivity = editing.fishActivity;
      _fishAppetite = editing.fishAppetite;
      _feedResponse = editing.feedResponse;
      _physicalCondition = editing.physicalCondition;
      _resultStatus = editing.resultStatus;
    } else if (defaultPond != null) {
      _waterCondition = defaultPond.waterClarity;
      _waterCleanliness = defaultPond.waterCleanliness;
      _fishActivity = defaultPond.fishActivity;
      _fishAppetite = defaultPond.fishAppetite;
      _feedResponse = defaultPond.feedResponse;
      _physicalCondition = defaultPond.physicalCondition;
      _resultStatus = defaultPond.status;
    }
  }

  @override
  void dispose() {
    _tempController.dispose();
    _phController.dispose();
    _symptomsController.dispose();
    _suspectedIssueController.dispose();
    _mortalityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (pickedTime == null || !mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  Future<void> _confirmAndSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final pond = widget.controller.findPondById(_selectedPondId);
    if (pond == null) return;

    final activePeriod = widget.controller.activePeriodForPond(pond.id);
    if (widget.editingRecord == null &&
        (activePeriod == null || !activePeriod.status.isStocked)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kolam belum memiliki periode aktif yang sudah dikonfirmasi penebarannya.',
          ),
          backgroundColor: AppColors.errorText,
        ),
      );
      return;
    }

    final periodLabel = widget.editingRecord != null
        ? 'Periode ${widget.editingRecord!.periodNumber}'
        : 'Periode ${activePeriod!.periodNumber}';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Simpan Monitoring'),
        content: Text(
          'Simpan hasil pemeriksaan ${pond.name} ($periodLabel)?\n\n'
          'Suhu: ${_tempController.text}°C · pH: ${_phController.text}\n'
          'Kondisi air: $_waterCondition ($_waterCleanliness)\n'
          'Status pencatatan: ${_resultStatus.label}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Periksa Ulang'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final temp = double.parse(_tempController.text.replaceAll(',', '.'));
    final ph = double.parse(_phController.text.replaceAll(',', '.'));
    final mortality = int.tryParse(_mortalityController.text) ?? 0;

    final notesText = _notesController.text.trim().isEmpty
        ? 'Pemeriksaan rutin kolam.'
        : _notesController.text.trim();

    String? errorMsg;
    if (widget.editingRecord != null) {
      errorMsg = widget.controller.updateMonitoringRecord(
        widget.currentUser,
        widget.editingRecord!.copyWith(
          recordedAt: _selectedDateTime,
          waterTempC: temp,
          waterPh: ph,
          waterCondition: _waterCondition,
          waterCleanliness: _waterCleanliness,
          fishActivity: _fishActivity,
          fishAppetite: _fishAppetite,
          feedResponse: _feedResponse,
          physicalCondition: _physicalCondition,
          symptoms: _symptomsController.text.trim().isEmpty
              ? 'Tidak ada kelainan terlihat'
              : _symptomsController.text.trim(),
          suspectedIssue: _suspectedIssueController.text.trim().isEmpty
              ? 'Tidak ada'
              : _suspectedIssueController.text.trim(),
          mortalityCount: mortality,
          resultStatus: _resultStatus,
          notes: _notesController.text.trim(),
        ),
      );
    } else {
      setState(() => _isSubmitting = true);
      try {
        await widget.controller.syncCreateMonitoringToApi({
          'pondId': pond.id,
          'periodId': activePeriod?.id,
          'waterTempC': temp,
          'waterPh': ph,
          'waterCondition': _waterCondition,
          'fishActivity': _fishActivity,
          'fishAppetite': _fishAppetite,
          'mortalityCount': mortality,
          'resultStatus':
              _resultStatus == PondStatus.normal ? 'NORMAL' : 'ATTENTION',
          'notes': notesText,
          'recordedAt': _selectedDateTime.toUtc().toIso8601String(),
        });
      } catch (e) {
        errorMsg = 'Gagal menyimpan monitoring ke server: $e';
      } finally {
        if (mounted) {
          setState(() => _isSubmitting = false);
        }
      }
    }

    if (!mounted) return;

    if (errorMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.errorText,
        ),
      );
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Catatan monitoring ${pond.name} ($periodLabel) disimpan.'),
        backgroundColor: AppColors.primaryDarkGreen,
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final stockedPonds = widget.controller
        .visiblePondsFor(widget.currentUser)
        .where(
          (p) =>
              widget.controller.activePeriodForPond(p.id)?.status.isStocked ??
              false,
        )
        .toList();
    final selectedPeriod = _selectedPondId.isNotEmpty
        ? widget.controller.activePeriodForPond(_selectedPondId)
        : null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.88,
        maxChildSize: 0.95,
        minChildSize: 0.55,
        expand: false,
        builder: (context, scrollController) {
          return Form(
            key: _formKey,
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                  widget.editingRecord != null
                      ? 'Ubah Catatan Monitoring'
                      : 'Tambah Catatan Monitoring',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  selectedPeriod != null
                      ? 'Input manual kondisi air & kesehatan ikan untuk Periode ${selectedPeriod.periodNumber}.'
                      : 'Input manual kondisi air dan kesehatan ikan kolam aktif.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                if (stockedPonds.isEmpty && widget.editingRecord == null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warningBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Belum ada kolam dengan periode budidaya aktif yang sudah ditebar bibit.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.warningText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else ...[
                  DropdownButtonFormField<String>(
                    initialValue: stockedPonds.any((p) => p.id == _selectedPondId)
                        ? _selectedPondId
                        : (stockedPonds.isNotEmpty ? stockedPonds.first.id : null),
                    decoration: const InputDecoration(
                      labelText: 'Pilihan Kolam (Periode Aktif)',
                    ),
                    items: stockedPonds.map((p) {
                      final per = widget.controller.activePeriodForPond(p.id);
                      final pText =
                          per != null ? 'Periode ${per.periodNumber}' : p.category.label;
                      return DropdownMenuItem(
                        value: p.id,
                        child: Text('${p.name} ($pText)'),
                      );
                    }).toList(),
                    onChanged: widget.editingRecord != null
                        ? null
                        : (val) {
                            if (val != null) setState(() => _selectedPondId = val);
                          },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickDateTime,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal & Waktu Pemeriksaan',
                        suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                      ),
                      child: Text(_formatDateTime(_selectedDateTime)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _tempController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Suhu Air (°C)',
                          ),
                          validator: (val) {
                            final parsed = double.tryParse(
                              (val ?? '').replaceAll(',', '.'),
                            );
                            if (parsed == null || parsed < 10 || parsed > 45) {
                              return 'Suhu 10–45°C';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _phController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'pH Air',
                          ),
                          validator: (val) {
                            final parsed = double.tryParse(
                              (val ?? '').replaceAll(',', '.'),
                            );
                            if (parsed == null || parsed < 0 || parsed > 14) {
                              return 'pH 0–14';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _waterCondition,
                    decoration:
                        const InputDecoration(labelText: 'Warna / Kejernihan Air'),
                    items: const ['Jernih Hijau', 'Keruh Ringan', 'Keruh Pekat']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _waterCondition = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _waterCleanliness,
                    decoration: const InputDecoration(labelText: 'Kebersihan Air'),
                    items: const ['Bersih', 'Cukup Bersih', 'Perlu Pengurasan']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _waterCleanliness = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _fishActivity,
                    decoration: const InputDecoration(labelText: 'Aktivitas Ikan'),
                    items: const [
                      'Aktif Merata',
                      'Kurang Aktif',
                      'Lemas / Mengambang',
                    ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _fishActivity = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _fishAppetite,
                    decoration: const InputDecoration(labelText: 'Nafsu Makan Ikan'),
                    items: const ['Sangat Baik', 'Menurun', 'Tidak Mau Makan']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _fishAppetite = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _feedResponse,
                    decoration:
                        const InputDecoration(labelText: 'Respons Pemberian Pakan'),
                    items: const [
                      'Responsif Cepat',
                      'Lambat Merespons',
                      'Tidak Merespons',
                    ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _feedResponse = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _physicalCondition,
                    decoration: const InputDecoration(labelText: 'Kondisi Fisik Ikan'),
                    items: const [
                      'Sehat & Mulus',
                      'Luka Ringan / Sirip Rusak',
                      'Bercak / Jamur',
                    ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _physicalCondition = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<PondStatus>(
                          initialValue: _resultStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status Pencatatan',
                          ),
                          items: PondStatus.values
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _resultStatus = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _mortalityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Ikan Mati (ekor)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _symptomsController,
                    decoration: const InputDecoration(
                      labelText: 'Gejala / Kelainan Terlihat (Opsional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _suspectedIssueController,
                    decoration: const InputDecoration(
                      labelText: 'Dugaan Masalah Kesehatan (Opsional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Tambahan Petugas',
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isSubmitting ? null : _confirmAndSave,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Simpan Monitoring'),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
