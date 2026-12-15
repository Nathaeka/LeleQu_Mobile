import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/more/models/business_models.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class OrdersPage extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;

  const OrdersPage({
    super.key,
    required this.currentUser,
    required this.controller,
  });

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrderStatus? _statusFilter;
  String _searchQuery = '';

  String _formatCurrency(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      if (i > 0 && posFromEnd % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/${dt.year} $h:$min';
  }

  Color _statusBg(OrderStatus status) {
    switch (status) {
      case OrderStatus.selesai:
        return AppColors.successBackground;
      case OrderStatus.dibatalkan:
        return AppColors.errorBackground;
      case OrderStatus.menunggu:
      case OrderStatus.diproses:
        return AppColors.warningBackground;
      case OrderStatus.siapKirim:
        return AppColors.mintSurface;
    }
  }

  Color _statusFg(OrderStatus status) {
    switch (status) {
      case OrderStatus.selesai:
        return AppColors.successText;
      case OrderStatus.dibatalkan:
        return AppColors.errorText;
      case OrderStatus.menunggu:
      case OrderStatus.diproses:
        return AppColors.warningText;
      case OrderStatus.siapKirim:
        return AppColors.primaryDarkGreen;
    }
  }

  Future<void> _openCreateOrderSheet() async {
    final ponds = widget.controller.allPonds;
    if (ponds.isEmpty) return;

    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final gradeCtrl = TextEditingController(text: 'Isi 8–9 ekor/kg');
    final weightCtrl = TextEditingController(text: '100');
    final priceCtrl = TextEditingController(text: '23500');
    final notesCtrl = TextEditingController();
    var selectedPondId = ponds.first.id;
    var paymentMethod = 'Transfer Bank';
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
                    const Text(
                      'Tambah Pesanan Pelanggan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Pelanggan / Usaha',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'No. Telepon'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Pengiriman',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedPondId,
                      decoration:
                          const InputDecoration(labelText: 'Sumber Kolam'),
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
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration:
                                const InputDecoration(labelText: 'Berat (kg)'),
                            validator: (v) {
                              final n = double.tryParse(
                                (v ?? '').replaceAll(',', '.').trim(),
                              );
                              if (n == null || n <= 0) return 'Isi > 0';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Harga / kg'),
                            validator: (v) {
                              final n = int.tryParse((v ?? '').trim());
                              if (n == null || n <= 0) return 'Isi > 0';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: gradeCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Ukuran / Grade'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: paymentMethod,
                            decoration: const InputDecoration(
                              labelText: 'Pembayaran',
                            ),
                            items: const ['Transfer Bank', 'Tunai', 'QRIS']
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setSheetState(() => paymentMethod = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Pesanan (Opsional)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        if (!(formKey.currentState?.validate() ?? false)) return;
                        final err = widget.controller.createOrder(
                          actor: widget.currentUser,
                          customerName: nameCtrl.text.trim(),
                          customerPhone: phoneCtrl.text.trim(),
                          customerAddress: addressCtrl.text.trim(),
                          pondId: selectedPondId,
                          sizeGrade: gradeCtrl.text.trim(),
                          weightKg: double.parse(
                            weightCtrl.text.replaceAll(',', '.').trim(),
                          ),
                          pricePerKg: int.parse(priceCtrl.text.trim()),
                          deliveryDate: DateTime.now().add(const Duration(days: 1)),
                          paymentMethod: paymentMethod,
                          notes: notesCtrl.text.trim(),
                        );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ?? 'Pesanan pelanggan berhasil ditambahkan.',
                            ),
                            backgroundColor: err != null
                                ? AppColors.errorText
                                : AppColors.primaryDarkGreen,
                          ),
                        );
                      },
                      child: const Text('Simpan Pesanan'),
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

  void _openOrderDetailSheet(CustomerOrder order) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDarkGreen,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBg(order.status),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _statusFg(order.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              order.customerName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Telepon: ${order.customerPhone}\n'
              'Alamat: ${order.customerAddress}\n'
              'Sumber: ${order.pondName} (${order.sizeGrade})\n'
              'Berat: ${order.weightKg.toStringAsFixed(0)} kg · Total: ${_formatCurrency(order.totalAmount)}\n'
              'Pembayaran: ${order.paymentMethod}\n'
              'Kirim: ${_formatDateTime(order.deliveryDate)}',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            if (order.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Catatan: ${order.notes}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Perbarui Status Pesanan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: OrderStatus.values.map((st) {
                final isSelected = order.status == st;
                return ChoiceChip(
                  label: Text(st.label),
                  selected: isSelected,
                  onSelected: (_) {
                    final err = widget.controller.updateOrderStatus(
                      widget.currentUser,
                      order.id,
                      st,
                    );
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          err ??
                              (st == OrderStatus.selesai
                                  ? 'Pesanan selesai & pendapatan tercatat.'
                                  : 'Status pesanan diubah ke ${st.label}.'),
                        ),
                        backgroundColor: err != null
                            ? AppColors.errorText
                            : AppColors.primaryDarkGreen,
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final q = _searchQuery.trim().toLowerCase();
        final filtered = widget.controller.orders.where((o) {
          final matchSt = _statusFilter == null || o.status == _statusFilter;
          final matchQ = q.isEmpty ||
              o.customerName.toLowerCase().contains(q) ||
              o.orderNumber.toLowerCase().contains(q) ||
              o.pondName.toLowerCase().contains(q);
          return matchSt && matchQ;
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Cari pelanggan atau nomor pesanan...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: _openCreateOrderSheet,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Pesanan'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Semua'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 6),
                  ...OrderStatus.values.map(
                    (st) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        label: Text(st.label),
                        selected: _statusFilter == st,
                        onSelected: (_) => setState(
                          () =>
                              _statusFilter = _statusFilter == st ? null : st,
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
                  'Tidak ada pesanan yang sesuai filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              ...filtered.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => _openOrderDetailSheet(order),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${order.orderNumber} · ${order.pondName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusBg(order.status),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  order.status.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: _statusFg(order.status),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.customerName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${order.weightKg.toStringAsFixed(0)} kg · ${order.paymentMethod}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatCurrency(order.totalAmount),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryDarkGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Jadwal kirim: ${_formatDateTime(order.deliveryDate)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
