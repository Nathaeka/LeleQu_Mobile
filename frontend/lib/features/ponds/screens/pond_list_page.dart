import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/ponds/models/period_start_request_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/harvest/widgets/harvest_form_sheet.dart';
import 'package:lelequ/features/monitoring/widgets/monitoring_form_sheet.dart';
import 'package:lelequ/features/ponds/widgets/period_request_sheet.dart';
import 'package:lelequ/features/ponds/screens/pond_detail_page.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class PondListPage extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;

  const PondListPage({
    super.key,
    required this.currentUser,
    required this.controller,
  });

  @override
  State<PondListPage> createState() => _PondListPageState();
}

class _PondListPageState extends State<PondListPage> {
  String _searchQuery = '';
  PondStatus? _statusFilter;
  PondCategory? _categoryFilter;

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  Future<void> _openPondFormDialog({Pond? editingPond}) async {
    if (widget.currentUser.role != UserRole.manager) return;

    final codeController = TextEditingController(
      text: editingPond?.code ?? 'KLM-G',
    );
    final nameController = TextEditingController(text: editingPond?.name ?? '');
    final locationController = TextEditingController(
      text: editingPond?.location ?? 'Sektor Utara',
    );
    final typeController = TextEditingController(
      text: editingPond?.type ?? 'Bioflok',
    );
    final capacityKgController = TextEditingController(
      text: (editingPond?.maxCapacityKg ?? 700).toStringAsFixed(0),
    );
    var category = editingPond?.category ?? PondCategory.pembesaran;
    var opStatus =
        editingPond?.operationalStatus ?? PondOperationalStatus.persiapan;
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(editingPond != null ? 'Ubah Kolam' : 'Tambah Kolam Baru'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: codeController,
                    decoration: const InputDecoration(labelText: 'ID Kolam'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama Kolam'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: typeController,
                    decoration: const InputDecoration(
                      labelText: 'Tipe Konstruksi (Bioflok / Beton / Terpal)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<PondCategory>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Kategori Kolam'),
                    items: PondCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => category = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<PondOperationalStatus>(
                    initialValue: opStatus,
                    decoration:
                        const InputDecoration(labelText: 'Status Operasional'),
                    items: PondOperationalStatus.values
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => opStatus = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Lokasi Kolam'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: capacityKgController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Kapasitas Maks (kg)'),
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
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final maxCap =
                    double.tryParse(capacityKgController.text) ?? 700;
                final opStatusApi = switch (opStatus) {
                  PondOperationalStatus.persiapan => 'PERSIAPAN',
                  PondOperationalStatus.pascaPanen => 'PASCA_PANEN',
                  _ => 'AKTIF',
                };
                final payload = <String, dynamic>{
                  'code': codeController.text.trim(),
                  'name': nameController.text.trim(),
                  'type': typeController.text.trim().isEmpty
                      ? 'Bioflok'
                      : typeController.text.trim(),
                  'location': locationController.text.trim(),
                  'maxCapacityKg': maxCap,
                  'operationalStatus': opStatusApi,
                };

                try {
                  if (editingPond != null) {
                    await widget.controller.syncUpdatePondToApi(
                      editingPond.id,
                      payload,
                    );
                  } else {
                    await widget.controller.syncCreatePondToApi(payload);
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        editingPond != null
                            ? 'Kolam berhasil diperbarui.'
                            : 'Kolam baru berhasil ditambahkan.',
                      ),
                      backgroundColor: AppColors.primaryDarkGreen,
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menyimpan kolam: $e'),
                      backgroundColor: AppColors.errorText,
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isManager = widget.currentUser.role == UserRole.manager;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final visiblePonds = widget.controller.visiblePondsFor(widget.currentUser);
        final activePeriods = visiblePonds
            .map((p) => widget.controller.activePeriodForPond(p.id))
            .whereType<CultivationPeriod>()
            .toList();

        final normalCount =
            visiblePonds.where((p) => p.status == PondStatus.normal).length;
        final attentionCount =
            visiblePonds.where((p) => p.status != PondStatus.normal).length;
        final totalPop = activePeriods.fold<int>(
          0,
          (sum, per) => sum + per.estimatedFishCount,
        );
        final totalWeight = activePeriods.fold<double>(
          0,
          (sum, per) => sum + per.estimatedWeightKg,
        );

        final pendingRequests =
            widget.controller.pendingRequestsFor(widget.currentUser);
        final pendingHarvests =
            widget.controller.pendingHarvestsFor(widget.currentUser);

        final filtered = visiblePonds.where((p) {
          final matchStatus = _statusFilter == null || p.status == _statusFilter;
          final matchCat =
              _categoryFilter == null || p.category == _categoryFilter;
          final q = _searchQuery.trim().toLowerCase();
          final matchSearch = q.isEmpty ||
              p.name.toLowerCase().contains(q) ||
              p.code.toLowerCase().contains(q) ||
              p.location.toLowerCase().contains(q);
          return matchStatus && matchCat && matchSearch;
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.controller.isSyncingFromApi)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 3),
              ),
            if (widget.controller.lastApiSyncError != null)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.errorBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.errorText.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 18,
                      color: AppColors.errorText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Gagal sinkronisasi data server: ${widget.controller.lastApiSyncError}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.errorText,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.controller.syncFromApi,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            // Ringkasan atas
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _MiniSummaryChip(
                  label: 'Total Kolam',
                  value: '${visiblePonds.length}',
                ),
                _MiniSummaryChip(
                  label: 'Siklus Aktif',
                  value: '${activePeriods.length}',
                  valueColor: AppColors.primaryDarkGreen,
                ),
                _MiniSummaryChip(
                  label: 'Normal',
                  value: '$normalCount',
                  valueColor: AppColors.successText,
                ),
                _MiniSummaryChip(
                  label: 'Perlu Perhatian',
                  value: '$attentionCount',
                  valueColor: AppColors.warningText,
                ),
                _MiniSummaryChip(
                  label: 'Est. Populasi',
                  value: '$totalPop ekor',
                ),
                _MiniSummaryChip(
                  label: 'Est. Berat',
                  value: '${totalWeight.toStringAsFixed(0)} kg',
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Banner pengajuan periode & konfirmasi panen untuk Manager
            if (isManager && pendingRequests.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warningBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${pendingRequests.length} Pengajuan Periode Baru Menunggu Persetujuan',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warningText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...pendingRequests.map(
                      (req) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${req.pondName} (Periode ${req.proposedPeriodNumber}) · ${req.seedCount} ekor (${req.requestedBy})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => showReviewRequestDialog(
                                context: context,
                                currentUser: widget.currentUser,
                                controller: widget.controller,
                                request: req,
                              ),
                              child: const Text('Tinjau'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            if (isManager && pendingHarvests.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.mintSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${pendingHarvests.length} Panen Penuh Menunggu Konfirmasi Penutupan Periode',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDarkGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...pendingHarvests.map(
                      (h) => Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${h.pondName} Periode ${h.periodNumber} · ${h.weightKg.toStringAsFixed(1)} kg (${h.officerName})',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              String? err;
                              try {
                                await widget.controller
                                    .syncConfirmHarvestToApi(h.id);
                              } catch (e) {
                                err = 'Gagal konfirmasi panen: $e';
                              }
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    err ??
                                        'Panen ${h.pondName} dikonfirmasi & periode ditutup.',
                                  ),
                                  backgroundColor: err != null
                                      ? AppColors.errorText
                                      : AppColors.primaryDarkGreen,
                                ),
                              );
                            },
                            child: const Text('Konfirmasi'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Search + Primary Action
            TextField(
              decoration: const InputDecoration(
                hintText: 'Cari kolam berdasarkan nama, kode, atau lokasi...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      showMonitoringFormSheet(
                        context: context,
                        currentUser: widget.currentUser,
                        controller: widget.controller,
                      );
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah Monitoring'),
                  ),
                ),
                if (isManager) ...[
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => _openPondFormDialog(),
                    icon: const Icon(Icons.water_rounded, size: 18),
                    label: const Text('Tambah Kolam'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),

            // Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Semua Kondisi'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 6),
                  ...PondStatus.values.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(s.label),
                        selected: _statusFilter == s,
                        onSelected: (_) => setState(
                          () => _statusFilter = _statusFilter == s ? null : s,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Semua Jenis'),
                    selected: _categoryFilter == null,
                    onSelected: (_) => setState(() => _categoryFilter = null),
                  ),
                  const SizedBox(width: 6),
                  ...PondCategory.values.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(c.label),
                        selected: _categoryFilter == c,
                        onSelected: (_) => setState(
                          () => _categoryFilter = _categoryFilter == c ? null : c,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: const Text(
                  'Tidak ada kolam yang sesuai filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              ...filtered.map((pond) {
                final activePeriod =
                    widget.controller.activePeriodForPond(pond.id);
                final pendingReq =
                    widget.controller.pendingRequestForPond(pond.id);
                final isStocked = activePeriod?.status.isStocked ?? false;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PondDetailPage(
                            pondId: pond.id,
                            currentUser: widget.currentUser,
                            controller: widget.controller,
                            onEditPond: isManager
                                ? () => _openPondFormDialog(editingPond: pond)
                                : null,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${pond.code} · ${pond.type} · ${pond.location}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      pond.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _StatusBadge(status: pond.status),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Status terpisah: Operasional Kolam & Periode Budidaya
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _TagChip(
                                label: 'Kolam: ${pond.operationalStatus.label}',
                                bg: AppColors.softGreenBackground,
                                fg: AppColors.primaryDarkGreen,
                              ),
                              _TagChip(
                                label: activePeriod != null
                                    ? 'Periode ${activePeriod.periodNumber} · ${activePeriod.status.label}'
                                    : pendingReq != null
                                        ? 'Pengajuan Periode ${pendingReq.proposedPeriodNumber} (${pendingReq.status.label})'
                                        : 'Belum Ada Periode Aktif',
                                bg: activePeriod != null
                                    ? AppColors.mintSurface
                                    : AppColors.warningBackground,
                                fg: activePeriod != null
                                    ? AppColors.primaryDarkGreen
                                    : AppColors.warningText,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // DUA BAR BERTUMPUK VERTIKAL (Tanpa Penggunaan Kapasitas)
                          // Bar 1: Bagian Populasi
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softGreenBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderSoft),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Bagian Populasi',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  activePeriod != null
                                      ? '${activePeriod.estimatedFishCount} ekor · ${activePeriod.estimatedWeightKg.toStringAsFixed(1)} kg'
                                      : 'Kolam kosong (${pond.operationalStatus.label})',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Bar 2: Air (Manual)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softGreenBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderSoft),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Air (Manual)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'pH ${pond.waterPh} · ${pond.waterClarity}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Catatan
                          const Text(
                            'Catatan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pond.healthSummaryNote,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.45,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Text(
                            'Monitoring terakhir: ${_formatDateTime(pond.lastMonitoredAt)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Aksi sesuai siklus & role
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (isStocked && activePeriod != null) ...[
                                FilledButton.tonalIcon(
                                  onPressed: () => showMonitoringFormSheet(
                                    context: context,
                                    currentUser: widget.currentUser,
                                    controller: widget.controller,
                                    initialPond: pond,
                                  ),
                                  icon: const Icon(
                                    Icons.analytics_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Monitoring'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => showHarvestFormSheet(
                                    context: context,
                                    currentUser: widget.currentUser,
                                    controller: widget.controller,
                                    pond: pond,
                                    activePeriod: activePeriod,
                                  ),
                                  icon: const Icon(
                                    Icons.inventory_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Panen'),
                                ),
                              ] else if (activePeriod != null &&
                                  activePeriod.status ==
                                      PeriodStatus.menungguPenebaran &&
                                  isManager) ...[
                                FilledButton.icon(
                                  onPressed: () => showConfirmStockingDialog(
                                    context: context,
                                    currentUser: widget.currentUser,
                                    controller: widget.controller,
                                    period: activePeriod,
                                  ),
                                  icon: const Icon(
                                    Icons.check_circle_outline,
                                    size: 16,
                                  ),
                                  label: const Text('Konfirmasi Penebaran'),
                                ),
                              ] else if (activePeriod == null &&
                                  pendingReq != null &&
                                  isManager) ...[
                                FilledButton.icon(
                                  onPressed: () => showReviewRequestDialog(
                                    context: context,
                                    currentUser: widget.currentUser,
                                    controller: widget.controller,
                                    request: pendingReq,
                                  ),
                                  icon: const Icon(
                                    Icons.fact_check_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Tinjau Pengajuan'),
                                ),
                              ] else if (activePeriod == null &&
                                  pendingReq == null) ...[
                                FilledButton.tonalIcon(
                                  onPressed: () => showStartPeriodSheet(
                                    context: context,
                                    currentUser: widget.currentUser,
                                    controller: widget.controller,
                                    pond: pond,
                                  ),
                                  icon: const Icon(
                                    Icons.play_circle_outline_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    isManager
                                        ? 'Mulai Periode Baru'
                                        : 'Ajukan Periode Baru',
                                  ),
                                ),
                              ],
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PondDetailPage(
                                        pondId: pond.id,
                                        currentUser: widget.currentUser,
                                        controller: widget.controller,
                                        onEditPond: isManager
                                            ? () => _openPondFormDialog(
                                                editingPond: pond)
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Detail'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _MiniSummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MiniSummaryChip({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _TagChip({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final PondStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case PondStatus.normal:
        bg = AppColors.successBackground;
        fg = AppColors.successText;
        break;
      case PondStatus.attention:
        bg = AppColors.warningBackground;
        fg = AppColors.warningText;
        break;
      case PondStatus.critical:
        bg = AppColors.errorBackground;
        fg = AppColors.errorText;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
