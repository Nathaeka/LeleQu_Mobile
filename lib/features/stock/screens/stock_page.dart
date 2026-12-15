import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/more/models/business_models.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class StockPage extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;

  const StockPage({
    super.key,
    required this.currentUser,
    required this.controller,
  });

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  int _tabIndex = 0; // 0: Daftar Batch Stok, 1: Riwayat Mutasi
  StockCategory? _categoryFilter;
  String _searchQuery = '';

  final ScrollController _tableHorizontalController = ScrollController();
  double _scrollOffset = 0;
  double _maxScrollExtent = 0;

  @override
  void initState() {
    super.initState();
    _tableHorizontalController.addListener(_onTableScroll);
  }

  @override
  void dispose() {
    _tableHorizontalController.removeListener(_onTableScroll);
    _tableHorizontalController.dispose();
    super.dispose();
  }

  void _onTableScroll() {
    if (!_tableHorizontalController.hasClients) return;
    final maxExt = _tableHorizontalController.position.maxScrollExtent;
    final offset = _tableHorizontalController.offset.clamp(0.0, maxExt);
    if ((offset - _scrollOffset).abs() > 0.5 ||
        (maxExt - _maxScrollExtent).abs() > 0.5) {
      setState(() {
        _scrollOffset = offset;
        _maxScrollExtent = maxExt;
      });
    }
  }

  void _syncMaxExtentAfterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_tableHorizontalController.hasClients) return;
      final maxExt = _tableHorizontalController.position.maxScrollExtent;
      if ((maxExt - _maxScrollExtent).abs() > 0.5) {
        setState(() {
          _maxScrollExtent = maxExt;
          _scrollOffset = _scrollOffset.clamp(0.0, maxExt);
        });
      }
    });
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  Future<void> _openMutationSheet(
    StockDirection direction, {
    String? defaultPondId,
  }) async {
    final ponds = widget.controller.allPonds;
    if (ponds.isEmpty) return;

    var selectedPondId = defaultPondId ?? ponds.first.id;
    var category = direction == StockDirection.masuk
        ? StockCategory.bibit
        : StockCategory.konsumsi;
    var reason =
        direction == StockDirection.masuk ? 'Tebar Bibit' : 'Penjualan';
    final gradeCtrl = TextEditingController(
      text: direction == StockDirection.masuk
          ? 'Bibit 7–9 cm'
          : 'Isi 8–9 ekor/kg',
    );
    final qtyCtrl = TextEditingController(
      text: direction == StockDirection.masuk ? '1000' : '400',
    );
    final weightCtrl = TextEditingController(
      text: direction == StockDirection.masuk ? '18' : '45',
    );
    final noteCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Form(
                key: formKey,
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
                      direction == StockDirection.masuk
                          ? 'Tambah Stok Masuk'
                          : 'Catat Stok Keluar',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedPondId,
                      decoration: const InputDecoration(labelText: 'Pilih Kolam'),
                      items: ponds
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.id,
                              child: Text('${p.name} (${p.code})'),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setSheetState(() => selectedPondId = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: reason,
                            decoration:
                                const InputDecoration(labelText: 'Jenis Mutasi'),
                            items: (direction == StockDirection.masuk
                                    ? ['Tebar Bibit', 'Panen Masuk', 'Sortir Kolam']
                                    : ['Penjualan', 'Mortalitas', 'Sortir Keluar'])
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r,
                                    child: Text(r),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setSheetState(() => reason = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<StockCategory>(
                            value: category,
                            decoration:
                                const InputDecoration(labelText: 'Kategori'),
                            items: StockCategory.values
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setSheetState(() => category = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: gradeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Ukuran / Grade Ikan'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Jumlah (ekor)',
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
                            controller: weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Berat (kg)',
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
                    TextFormField(
                      controller: noteCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Keterangan Tambahan',
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final err = widget.controller.recordStockMutation(
                          actor: widget.currentUser,
                          pondId: selectedPondId,
                          direction: direction,
                          category: category,
                          sizeGrade: gradeCtrl.text.trim(),
                          reason: reason,
                          quantityEkor: int.parse(qtyCtrl.text.trim()),
                          weightKg: double.parse(
                            weightCtrl.text.replaceAll(',', '.').trim(),
                          ),
                          note: noteCtrl.text.trim(),
                        );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ??
                                  'Mutasi stok ${direction == StockDirection.masuk ? 'masuk' : 'keluar'} berhasil dicatat.',
                            ),
                            backgroundColor: err != null
                                ? AppColors.errorText
                                : AppColors.primaryDarkGreen,
                          ),
                        );
                      },
                      child: Text(
                        direction == StockDirection.masuk
                            ? 'Simpan Stok Masuk'
                            : 'Simpan Stok Keluar',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final batches = widget.controller.stockBatches;
        final movements = widget.controller.stockMovements;

        final totalKonsumsiKg = batches
            .where((b) => b.category == StockCategory.konsumsi)
            .fold<double>(0, (s, b) => s + b.weightKg);
        final totalKonsumsiEkor = batches
            .where((b) => b.category == StockCategory.konsumsi)
            .fold<int>(0, (s, b) => s + b.quantityEkor);
        final totalBibitEkor = batches
            .where((b) => b.category == StockCategory.bibit)
            .fold<int>(0, (s, b) => s + b.quantityEkor);
        final totalMasukEkor = movements
            .where((m) => m.direction == StockDirection.masuk)
            .fold<int>(0, (s, m) => s + (m.fishCount ?? 0));
        final totalKeluarEkor = movements
            .where((m) => m.direction == StockDirection.keluar)
            .fold<int>(0, (s, m) => s + (m.fishCount ?? 0));

        final q = _searchQuery.trim().toLowerCase();
        final filteredBatches = batches.where((b) {
          final matchCat =
              _categoryFilter == null || b.category == _categoryFilter;
          final matchQ = q.isEmpty ||
              b.pondName.toLowerCase().contains(q) ||
              b.sizeGrade.toLowerCase().contains(q);
          return matchCat && matchQ;
        }).toList();

        final filteredMovements = movements.where((m) {
          return q.isEmpty ||
              m.pondName.toLowerCase().contains(q) ||
              m.reason.toLowerCase().contains(q) ||
              m.note.toLowerCase().contains(q);
        }).toList();

        if (_tabIndex == 0 && filteredBatches.isNotEmpty) {
          _syncMaxExtentAfterBuild();
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // KPI Ringkas
            GridView(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 108,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _StockKpiCard(
                  label: 'Stok Lele Konsumsi',
                  value: '${totalKonsumsiKg.toStringAsFixed(0)} kg',
                  sub: '$totalKonsumsiEkor ekor',
                ),
                _StockKpiCard(
                  label: 'Stok Bibit Aktif',
                  value: '$totalBibitEkor ekor',
                  sub: 'Siap dibesarkan',
                ),
                _StockKpiCard(
                  label: 'Mutasi Masuk',
                  value: '+$totalMasukEkor',
                  sub: 'ekor tercatat',
                  valueColor: AppColors.successText,
                ),
                _StockKpiCard(
                  label: 'Mutasi Keluar',
                  value: '-$totalKeluarEkor',
                  sub: 'panen & mortalitas',
                  valueColor: AppColors.warningText,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Aksi Stok
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _openMutationSheet(StockDirection.masuk),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Tambah Stok'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openMutationSheet(StockDirection.keluar),
                    icon: const Icon(Icons.remove_rounded, size: 18),
                    label: const Text('Stok Keluar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Pencarian & Tab
            TextField(
              decoration: const InputDecoration(
                hintText: 'Cari kolam, ukuran, atau keterangan mutasi...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TabSegmentButton(
                      label: 'Daftar Batch Stok',
                      selected: _tabIndex == 0,
                      onTap: () => setState(() => _tabIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _TabSegmentButton(
                      label: 'Riwayat Mutasi (${filteredMovements.length})',
                      selected: _tabIndex == 1,
                      onTap: () => setState(() => _tabIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (_tabIndex == 0) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Semua'),
                      selected: _categoryFilter == null,
                      onSelected: (_) =>
                          setState(() => _categoryFilter = null),
                    ),
                    const SizedBox(width: 6),
                    ...StockCategory.values.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(c.label),
                          selected: _categoryFilter == c,
                          onSelected: (_) => setState(
                            () => _categoryFilter =
                                _categoryFilter == c ? null : c,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (filteredBatches.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: const Text(
                    'Belum ada batch stok yang sesuai filter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: const Radius.circular(16),
                          bottom: Radius.circular(_maxScrollExtent > 4 ? 0 : 16),
                        ),
                        child: SingleChildScrollView(
                          controller: _tableHorizontalController,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: 716,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Header Tabel
                                Container(
                                  color: AppColors.softGreenBackground,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: const Row(
                                    children: [
                                      SizedBox(
                                        width: 176,
                                        child: Text(
                                          'Kolam & Kategori',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 156,
                                        child: Text(
                                          'Ukuran / Grade',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 96,
                                        child: Text(
                                          'Jumlah (Ekor)',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 100,
                                        child: Text(
                                          'Est. Berat',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 160,
                                        child: Padding(
                                          padding: EdgeInsets.only(left: 16),
                                          child: Text(
                                            'Aksi Cepat',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppColors.borderSoft,
                                ),
                                ...List.generate(filteredBatches.length, (i) {
                                  final batch = filteredBatches[i];
                                  final isLast = i == filteredBatches.length - 1;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border: isLast
                                          ? null
                                          : const Border(
                                              bottom: BorderSide(
                                                color: AppColors.borderSoft,
                                              ),
                                            ),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 176,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                batch.pondName,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${batch.category.label} · ${_formatDateTime(batch.updatedAt)}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          width: 156,
                                          child: Text(
                                            batch.sizeGrade,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 96,
                                          child: Text(
                                            '${batch.quantityEkor}',
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 100,
                                          child: Text(
                                            '${batch.weightKg.toStringAsFixed(0)} kg',
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primaryDarkGreen,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 160,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 12,
                                            ),
                                            child: Row(
                                              children: [
                                                TextButton(
                                                  style: TextButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                    ),
                                                    minimumSize:
                                                        const Size(0, 34),
                                                  ),
                                                  onPressed: () =>
                                                      _openMutationSheet(
                                                    StockDirection.masuk,
                                                    defaultPondId: batch.pondId,
                                                  ),
                                                  child: const Text('+ Masuk'),
                                                ),
                                                TextButton(
                                                  style: TextButton.styleFrom(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                    ),
                                                    minimumSize:
                                                        const Size(0, 34),
                                                  ),
                                                  onPressed: () =>
                                                      _openMutationSheet(
                                                    StockDirection.keluar,
                                                    defaultPondId: batch.pondId,
                                                  ),
                                                  child: const Text('- Keluar'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_maxScrollExtent > 4)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.softGreenBackground,
                            border: Border(
                              top: BorderSide(color: AppColors.borderSoft),
                            ),
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left_rounded),
                                onPressed: _scrollOffset <= 0
                                    ? null
                                    : () => _tableHorizontalController.jumpTo(
                                        (_scrollOffset - 120)
                                            .clamp(0.0, _maxScrollExtent),
                                      ),
                              ),
                              Expanded(
                                child: Slider(
                                  value:
                                      _scrollOffset.clamp(0.0, _maxScrollExtent),
                                  min: 0,
                                  max: _maxScrollExtent,
                                  activeColor: AppColors.primaryDarkGreen,
                                  onChanged: (val) {
                                    _tableHorizontalController.jumpTo(val);
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.chevron_right_rounded),
                                onPressed: _scrollOffset >= _maxScrollExtent - 1
                                    ? null
                                    : () => _tableHorizontalController.jumpTo(
                                        (_scrollOffset + 120)
                                            .clamp(0.0, _maxScrollExtent),
                                      ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ] else ...[
              if (filteredMovements.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: const Text(
                    'Belum ada riwayat mutasi stok.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                ...filteredMovements.map((mov) {
                  final isMasuk = mov.direction == StockDirection.masuk;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isMasuk
                                ? AppColors.successBackground
                                : AppColors.warningBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isMasuk
                                ? Icons.south_west_rounded
                                : Icons.north_east_rounded,
                            size: 18,
                            color: isMasuk
                                ? AppColors.successText
                                : AppColors.warningText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${mov.reason} · ${mov.pondName}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (mov.note.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  mov.note,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                '${mov.recordedBy} · ${_formatDateTime(mov.recordedAt)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${isMasuk ? '+' : '-'}${mov.weightKg.toStringAsFixed(1)} kg',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isMasuk
                                    ? AppColors.successText
                                    : AppColors.warningText,
                              ),
                            ),
                            if (mov.fishCount != null)
                              Text(
                                '${mov.fishCount} ekor',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ],
        );
      },
    );
  }
}

class _StockKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color? valueColor;

  const _StockKpiCard({
    required this.label,
    required this.value,
    required this.sub,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabSegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDarkGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

