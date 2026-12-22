import 'package:flutter/material.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';

String _formatDateIndo(DateTime dt) {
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

String _formatNum(int value) {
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

class EmployeePartialHarvestPage extends StatefulWidget {
  final String initialPondId;
  final UserModel currentUser;
  final PondMonitoringController controller;

  const EmployeePartialHarvestPage({
    super.key,
    required this.initialPondId,
    required this.currentUser,
    required this.controller,
  });

  @override
  State<EmployeePartialHarvestPage> createState() =>
      _EmployeePartialHarvestPageState();
}

class _EmployeePartialHarvestPageState
    extends State<EmployeePartialHarvestPage> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedPondId;
  DateTime _selectedDate = DateTime.now();
  final _kgController = TextEditingController();
  final _fishController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedPondId = widget.initialPondId;
  }

  @override
  void dispose() {
    _kgController.dispose();
    _fishController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSubmit(Pond pond) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final kg = double.parse(_kgController.text.replaceAll(',', '.').trim());
    final fish = int.tryParse(_fishController.text.trim());

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Konfirmasi Panen Sebagian'),
        content: Text(
          'Catat panen sebagian untuk ${pond.name} sebanyak ${kg.toStringAsFixed(1)} kg'
          '${fish != null && fish > 0 ? ' (${_formatNum(fish)} ekor)' : ''}?\n\n'
          'Periode budidaya akan tetap AKTIF.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Periksa Lagi'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Simpan'),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final err = widget.controller.recordHarvest(
      actor: widget.currentUser,
      pondId: pond.id,
      harvestType: HarvestType.partial,
      harvestDate: _selectedDate,
      fishCount: fish,
      weightKg: kg,
      notes: _noteController.text.trim(),
    );

    if (err != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.errorText),
      );
      return;
    }

    Navigator.of(context).pop(true);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Panen sebagian ${pond.name} (${kg.toStringAsFixed(1)} kg) tersimpan. Periode tetap AKTIF.',
        ),
        backgroundColor: AppColors.primaryDarkGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activePonds = widget.controller
        .visiblePondsFor(widget.currentUser)
        .where((p) {
      final per = widget.controller.activePeriodForPond(p.id);
      return per != null && per.status.isStocked;
    }).toList();

    final pond = activePonds.firstWhere(
      (p) => p.id == _selectedPondId,
      orElse: () => activePonds.first,
    );

    return Scaffold(
      backgroundColor: AppColors.softGreenBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Sticky Header
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Form Panen Sebagian',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Periode Budidaya Tetap AKTIF',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentGreen,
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
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    // Green Info Banner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAFBF0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LeleQuIcon(
                            LeleQuIconType.check,
                            size: 16,
                            color: AppColors.primaryDarkGreen,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Panen Sebagian: Hasil panen akan masuk ke riwayat dan estimasi populasi diperbarui, sementara periode budidaya kolam tetap berjalan aktif.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.primaryDarkGreen,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Form Card
                    Container(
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
                            'Kolam yang Dipanen',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: pond.id,
                            decoration: const InputDecoration(),
                            items: activePonds.map((p) {
                              final per =
                                  widget.controller.activePeriodForPond(p.id)!;
                              return DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${p.name} (${p.code}) — Est. ${_formatNum(per.estimatedFishCount)} ekor',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDarkGreen,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedPondId = val);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Tanggal Panen',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate,
                                firstDate: DateTime(2025),
                                lastDate: DateTime(2030),
                              );
                              if (picked != null) {
                                setState(() => _selectedDate = picked);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                suffixIcon: Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                ),
                              ),
                              child: Text(
                                _formatDateIndo(_selectedDate),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _kgController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Jumlah Panen (kg) *',
                                    hintText: 'Mis. 25',
                                  ),
                                  validator: (v) {
                                    final parsed = double.tryParse(
                                      (v ?? '').replaceAll(',', '.'),
                                    );
                                    if (parsed == null || parsed <= 0) {
                                      return 'Isi > 0';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _fishController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Jumlah Ikan (ekor)',
                                    hintText: 'Opsional',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _noteController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Catatan Tambahan (opsional)',
                              hintText:
                                  'Contoh: Panen sortir ukuran konsumsi (8-9 ekor/kg)',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: LeleQuButton(
                            onTap: () => Navigator.of(context).pop(),
                            backgroundColor: AppColors.white,
                            borderColor: const Color(0xFFDCE6DF),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: const Center(
                              child: Text(
                                'Batalkan',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LeleQuButton(
                            onTap: () => _confirmAndSubmit(pond),
                            backgroundColor: AppColors.primaryDarkGreen,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: const Center(
                              child: Text(
                                'Simpan Panen Sebagian',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmployeeFullHarvestRequestPage extends StatefulWidget {
  final String initialPondId;
  final UserModel currentUser;
  final PondMonitoringController controller;

  const EmployeeFullHarvestRequestPage({
    super.key,
    required this.initialPondId,
    required this.currentUser,
    required this.controller,
  });

  @override
  State<EmployeeFullHarvestRequestPage> createState() =>
      _EmployeeFullHarvestRequestPageState();
}

class _EmployeeFullHarvestRequestPageState
    extends State<EmployeeFullHarvestRequestPage> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedPondId;
  DateTime _selectedDate = DateTime.now();
  late TextEditingController _kgController;
  late TextEditingController _fishController;
  final _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedPondId = widget.initialPondId;
    final per = widget.controller.activePeriodForPond(_selectedPondId);
    _kgController = TextEditingController(
      text: per != null ? per.estimatedWeightKg.toStringAsFixed(0) : '',
    );
    _fishController = TextEditingController(
      text: per != null ? per.estimatedFishCount.toString() : '',
    );
  }

  @override
  void dispose() {
    _kgController.dispose();
    _fishController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSubmit(Pond pond) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final kg = double.parse(_kgController.text.replaceAll(',', '.').trim());
    final fish = int.tryParse(_fishController.text.trim());

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Kirim Pengajuan Panen Seluruhnya?'),
        content: Text(
          'Pengajuan untuk ${pond.name} (estimasi ${kg.toStringAsFixed(0)} kg) akan berstatus "Menunggu Konfirmasi Manager".\n\n'
          'Periode tidak akan ditutup sebelum Manager menyetujui.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.warningAccent,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Kirim Pengajuan'),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final err = widget.controller.recordHarvest(
      actor: widget.currentUser,
      pondId: pond.id,
      harvestType: HarvestType.full,
      harvestDate: _selectedDate,
      fishCount: fish,
      weightKg: kg,
      notes: _reasonController.text.trim().isEmpty
          ? 'Pengajuan panen seluruhnya dari petugas lapangan.'
          : _reasonController.text.trim(),
    );

    if (err != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.errorText),
      );
      return;
    }

    Navigator.of(context).pop(true);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Pengajuan panen penuh ${pond.name} terkirim. Menunggu Konfirmasi Manager.',
        ),
        backgroundColor: AppColors.warningAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activePonds = widget.controller
        .visiblePondsFor(widget.currentUser)
        .where((p) {
      final per = widget.controller.activePeriodForPond(p.id);
      return per != null && per.status.isStocked;
    }).toList();

    final pond = activePonds.firstWhere(
      (p) => p.id == _selectedPondId,
      orElse: () => activePonds.first,
    );

    return Scaffold(
      backgroundColor: AppColors.softGreenBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Sticky Amber-Accented Header
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  LeleQuTapScale(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.warningBorder),
                      ),
                      alignment: Alignment.center,
                      child: const LeleQuIcon(
                        LeleQuIconType.back,
                        size: 19,
                        color: AppColors.warningText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ajukan Panen Seluruhnya',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.warningText,
                          ),
                        ),
                        Text(
                          'Memerlukan Konfirmasi Manager',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warningAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.warningBorder),

            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    // Strong Warning Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.warningBorder),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LeleQuIcon(
                            LeleQuIconType.alert,
                            size: 16,
                            color: AppColors.warningText,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Perhatian — Penutupan Periode: Tindakan ini digunakan jika seluruh ikan akan dipanen dan periode diakhiri. Pegawai tidak dapat menutup periode sendiri; Manager wajib mengonfirmasi terlebih dahulu.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.warningText,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Form Card
                    Container(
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
                            'Kolam yang Akan Dipanen',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: pond.id,
                            decoration: const InputDecoration(),
                            items: activePonds.map((p) {
                              final per =
                                  widget.controller.activePeriodForPond(p.id)!;
                              return DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${p.name} (${p.code}) — Est. ${_formatNum(per.estimatedFishCount)} ekor',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                final nextPer =
                                    widget.controller.activePeriodForPond(val);
                                setState(() {
                                  _selectedPondId = val;
                                  if (nextPer != null) {
                                    _kgController.text = nextPer
                                        .estimatedWeightKg
                                        .toStringAsFixed(0);
                                    _fishController.text =
                                        nextPer.estimatedFishCount.toString();
                                  }
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Tanggal Pengajuan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate,
                                firstDate: DateTime(2025),
                                lastDate: DateTime(2030),
                              );
                              if (picked != null) {
                                setState(() => _selectedDate = picked);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                suffixIcon: Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                ),
                              ),
                              child: Text(
                                _formatDateIndo(_selectedDate),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _kgController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Estimasi Panen (kg) *',
                                  ),
                                  validator: (v) {
                                    final parsed = double.tryParse(
                                      (v ?? '').replaceAll(',', '.'),
                                    );
                                    if (parsed == null || parsed <= 0) {
                                      return 'Isi > 0';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _fishController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Est. Jumlah (ekor)',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _reasonController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Alasan / Catatan Pengajuan (opsional)',
                              hintText:
                                  'Contoh: Usia budidaya sudah matang dan ukuran ikan seragam siap panen total...',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: LeleQuButton(
                            onTap: () => Navigator.of(context).pop(),
                            backgroundColor: AppColors.white,
                            borderColor: const Color(0xFFDCE6DF),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: const Center(
                              child: Text(
                                'Batalkan',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LeleQuButton(
                            onTap: () => _confirmAndSubmit(pond),
                            backgroundColor: AppColors.warningAccent,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            child: const Center(
                              child: Text(
                                'Ajukan Panen Seluruhnya',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
