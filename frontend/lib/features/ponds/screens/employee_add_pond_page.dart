import 'package:flutter/material.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';

class EmployeeAddPondPage extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;

  const EmployeeAddPondPage({
    super.key,
    required this.currentUser,
    required this.controller,
  });

  @override
  State<EmployeeAddPondPage> createState() => _EmployeeAddPondPageState();
}

class _EmployeeAddPondPageState extends State<EmployeeAddPondPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _locationController = TextEditingController(text: 'Blok B · Sleman');
  final _capacityController = TextEditingController(text: '3000');
  final _initialPopController = TextEditingController(text: '2500');
  final _notesController = TextEditingController();

  String _pondType = 'Bioflok';
  PondOperationalStatus _operationalStatus = PondOperationalStatus.persiapan;
  DateTime _startDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final nextNum = widget.controller.visiblePondsFor(widget.currentUser).length + 1;
    _nameController.text = 'Kolam B$nextNum';
    _codeController.text = 'KLM-B$nextNum';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _initialPopController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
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

  void _handleSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final capacity = int.tryParse(_capacityController.text.trim()) ?? 0;
    final initialPop = _operationalStatus == PondOperationalStatus.aktif
        ? (int.tryParse(_initialPopController.text.trim()) ?? 0)
        : 0;

    final err = widget.controller.addEmployeePond(
      actor: widget.currentUser,
      name: _nameController.text,
      code: _codeController.text,
      type: _pondType,
      location: _locationController.text,
      capacityFish: capacity,
      operationalStatus: _operationalStatus,
      initialPopulation: initialPop,
      startDate: _startDate,
      notes: _notesController.text,
    );

    if (err != null) {
      showLeleQuToast(context, err, isError: true);
      return;
    }

    final pondName = _nameController.text.trim();
    Navigator.of(context).pop(true);
    showLeleQuToast(
      context,
      '$pondName berhasil ditambahkan ke daftar kolam tugas Anda.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isActive = _operationalStatus == PondOperationalStatus.aktif;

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
                          'Tambah Kolam Baru',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Tambahkan kolam ke daftar tanggung jawab Anda',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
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
                    // A. Identitas Kolam
                    LeleQuFadeSlide(
                      delayMs: 20,
                      child: _SectionBox(
                        icon: LeleQuIconType.pond,
                        title: 'A. Identitas Kolam',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: TextFormField(
                                    controller: _nameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Nama Kolam *',
                                      hintText: 'Mis. Kolam B3',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Wajib diisi'
                                            : null,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _codeController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      labelText: 'Kode *',
                                      hintText: 'KLM-B3',
                                    ),
                                    validator: (v) =>
                                        (v == null || v.trim().isEmpty)
                                            ? 'Wajib'
                                            : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Tipe Konstruksi Kolam',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: ['Bioflok', 'Beton', 'Terpal']
                                  .map(
                                    (type) => Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: type == 'Terpal' ? 0 : 8,
                                        ),
                                        child: _SelectOptionChip(
                                          label: type,
                                          selected: _pondType == type,
                                          onTap: () =>
                                              setState(() => _pondType = type),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _locationController,
                              decoration: const InputDecoration(
                                labelText: 'Lokasi / Blok Kolam',
                                hintText: 'Contoh: Blok B · Sleman',
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _capacityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Kapasitas Kolam (ekor) *',
                                hintText: 'Contoh: 3000',
                              ),
                              validator: (v) {
                                final parsed = int.tryParse((v ?? '').trim());
                                if (parsed == null || parsed <= 0) {
                                  return 'Isi kapasitas > 0 ekor';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // B. Status Awal Kolam
                    LeleQuFadeSlide(
                      delayMs: 80,
                      child: _SectionBox(
                        icon: LeleQuIconType.calendar,
                        title: 'B. Status Operasional Awal',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _StatusChoiceCard(
                                    title: 'Persiapan',
                                    subtitle: 'Kolam kosong siap tebar',
                                    selected: !isActive,
                                    onTap: () => setState(
                                      () => _operationalStatus =
                                          PondOperationalStatus.persiapan,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _StatusChoiceCard(
                                    title: 'Aktif',
                                    subtitle: 'Sudah ditebar bibit',
                                    selected: isActive,
                                    onTap: () => setState(
                                      () => _operationalStatus =
                                          PondOperationalStatus.aktif,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              child: isActive
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 14),
                                        InkWell(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          onTap: () async {
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: _startDate,
                                              firstDate: DateTime(2025),
                                              lastDate: DateTime(2030),
                                            );
                                            if (picked != null) {
                                              setState(
                                                () => _startDate = picked,
                                              );
                                            }
                                          },
                                          child: InputDecorator(
                                            decoration: const InputDecoration(
                                              labelText:
                                                  'Tanggal Mulai Periode',
                                              suffixIcon: Padding(
                                                padding: EdgeInsets.all(13),
                                                child: LeleQuIcon(
                                                  LeleQuIconType.calendar,
                                                  size: 17,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ),
                                            child: Text(
                                              _formatDate(_startDate),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        TextFormField(
                                          controller: _initialPopController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText:
                                                'Populasi Awal Tebar (ekor) *',
                                            hintText: 'Contoh: 2500',
                                          ),
                                          validator: (v) {
                                            if (!isActive) return null;
                                            final parsed = int.tryParse(
                                              (v ?? '').trim(),
                                            );
                                            if (parsed == null || parsed <= 0) {
                                              return 'Isi populasi > 0 ekor';
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _notesController,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Catatan Awal (opsional)',
                                hintText:
                                    'Contoh: Kolam baru dibersihkan dan diberi probiotik',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Action Buttons
                    LeleQuFadeSlide(
                      delayMs: 130,
                      child: Row(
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
                                    fontSize: 13,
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
                              onTap: _handleSubmit,
                              backgroundColor: AppColors.primaryDarkGreen,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              child: const Center(
                                child: Text(
                                  'Simpan Kolam',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionBox extends StatelessWidget {
  final LeleQuIconType icon;
  final String title;
  final Widget child;

  const _SectionBox({
    required this.icon,
    required this.title,
    required this.child,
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
              LeleQuIcon(icon, size: 17, color: AppColors.primaryDarkGreen),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDarkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SelectOptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SelectOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LeleQuTapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color:
              selected ? AppColors.mintSurface : AppColors.softGreenBackground,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? AppColors.primaryDarkGreen : AppColors.borderSoft,
            width: selected ? 1.4 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected
                ? AppColors.primaryDarkGreen
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _StatusChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _StatusChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LeleQuTapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:
              selected ? const Color(0xFFEAFBF0) : AppColors.softGreenBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryDarkGreen : AppColors.borderSoft,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: selected
                        ? AppColors.primaryDarkGreen
                        : AppColors.textPrimary,
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? AppColors.primaryDarkGreen
                        : Colors.transparent,
                    border: Border.all(
                      color: selected
                          ? AppColors.primaryDarkGreen
                          : AppColors.borderSoft,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: selected
                      ? const LeleQuIcon(
                          LeleQuIconType.check,
                          size: 11,
                          color: AppColors.white,
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
