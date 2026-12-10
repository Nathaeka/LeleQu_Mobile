import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/cultivation_period_model.dart';
import '../../models/monitoring_record_model.dart';
import '../../models/pond_model.dart';
import '../../models/user_model.dart';
import '../../controllers/pond_state.dart';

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

  static const _waterConditions = [
    'Jernih Hijau',
    'Keruh Ringan',
    'Keruh Pekat',
  ];
  static const _waterCleanlinessOptions = [
    'Bersih',
    'Cukup Bersih',
    'Perlu Pengurasan',
  ];
  static const _fishActivities = [
    'Aktif Merata',
    'Kurang Aktif',
    'Lemas / Mengambang',
  ];
  static const _fishAppetites = [
    'Sangat Baik',
    'Menurun',
    'Tidak Mau Makan',
  ];
  static const _feedResponses = [
    'Responsif Cepat',
    'Lambat Merespons',
    'Tidak Merespons',
  ];
  static const _physicalConditions = [
    'Sehat & Mulus',
    'Luka Ringan / Sirip Rusak',
    'Bercak / Jamur',
  ];

  String _waterCondition = 'Jernih Hijau';
  String _waterCleanliness = 'Bersih';
  String _fishActivity = 'Aktif Merata';
  String _fishAppetite = 'Sangat Baik';
  String _feedResponse = 'Responsif Cepat';
  String _physicalCondition = 'Sehat & Mulus';
  PondStatus _resultStatus = PondStatus.normal;

  String _sanitizeOption(String value, List<String> options) {
    return options.contains(value) ? value : options.first;
  }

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
      _waterCondition = _sanitizeOption(editing.waterCondition, _waterConditions);
      _waterCleanliness =
          _sanitizeOption(editing.waterCleanliness, _waterCleanlinessOptions);
      _fishActivity = _sanitizeOption(editing.fishActivity, _fishActivities);
      _fishAppetite = _sanitizeOption(editing.fishAppetite, _fishAppetites);
      _feedResponse = _sanitizeOption(editing.feedResponse, _feedResponses);
      _physicalCondition =
          _sanitizeOption(editing.physicalCondition, _physicalConditions);
      _resultStatus = editing.resultStatus;
    } else if (defaultPond != null) {
      _waterCondition =
          _sanitizeOption(defaultPond.waterClarity, _waterConditions);
      _waterCleanliness = _sanitizeOption(
        defaultPond.waterCleanliness,
        _waterCleanlinessOptions,
      );
      _fishActivity =
          _sanitizeOption(defaultPond.fishActivity, _fishActivities);
      _fishAppetite =
          _sanitizeOption(defaultPond.fishAppetite, _fishAppetites);
      _feedResponse =
          _sanitizeOption(defaultPond.feedResponse, _feedResponses);
      _physicalCondition = _sanitizeOption(
        defaultPond.physicalCondition,
        _physicalConditions,
      );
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
      errorMsg = widget.controller.addMonitoringRecord(
        widget.currentUser,
        MonitoringRecord(
          id: 'mon-${DateTime.now().millisecondsSinceEpoch}',
          pondId: pond.id,
          pondName: pond.name,
          periodId: activePeriod!.id,
          periodNumber: activePeriod.periodNumber,
          recordedAt: _selectedDateTime,
          officerName: widget.currentUser.fullName,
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
          notes: _notesController.text.trim().isEmpty
              ? 'Pemeriksaan rutin kolam.'
              : _notesController.text.trim(),
        ),
      );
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
                    value: stockedPonds.any((p) => p.id == _selectedPondId)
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
                    value: _waterCondition,
                    decoration:
                        const InputDecoration(labelText: 'Warna / Kejernihan Air'),
                    items: _waterConditions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _waterCondition = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _waterCleanliness,
                    decoration: const InputDecoration(labelText: 'Kebersihan Air'),
                    items: _waterCleanlinessOptions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _waterCleanliness = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _fishActivity,
                    decoration: const InputDecoration(labelText: 'Aktivitas Ikan'),
                    items: _fishActivities
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _fishActivity = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _fishAppetite,
                    decoration: const InputDecoration(labelText: 'Nafsu Makan Ikan'),
                    items: _fishAppetites
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _fishAppetite = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _feedResponse,
                    decoration:
                        const InputDecoration(labelText: 'Respons Pemberian Pakan'),
                    items: _feedResponses
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _feedResponse = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _physicalCondition,
                    decoration: const InputDecoration(labelText: 'Kondisi Fisik Ikan'),
                    items: _physicalConditions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _physicalCondition = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<PondStatus>(
                          value: _resultStatus,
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
                    onPressed: _confirmAndSave,
                    child: const Text('Simpan Monitoring'),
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
