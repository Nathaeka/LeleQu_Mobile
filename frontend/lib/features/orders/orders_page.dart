import 'package:flutter/material.dart';
import '../../data/datasources/dummy_orders_store.dart';
import '../../shared/widgets/lelequ_app_bar.dart';
import 'create_order_page.dart';
import 'order_detail_pages.dart';

class OrdersPage extends StatefulWidget {
  final bool isEmployee;

  const OrdersPage({super.key, this.isEmployee = false});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String _selectedStatus = 'Semua';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DummyOrdersStore.instance,
      builder: (context, _) {
        final filteredOrders = DummyOrdersStore.instance.orders.where((order) {
          final matchesStatus =
              _selectedStatus == 'Semua' || order['status'] == _selectedStatus;
          final matchesSearch = order['name']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
          return matchesStatus && matchesSearch;
        }).toList();

        return Scaffold(
      backgroundColor: const Color(0xFFF3FBF5),
      appBar: widget.isEmployee ? null : const LeleQuAppBar(),
      body: RefreshIndicator(
        onRefresh: () => DummyOrdersStore.instance.syncFromApi(
          includeAdminReports: !widget.isEmployee,
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Data Pesanan',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF14452F)),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF3E4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_outlined, color: Color(0xFF14452F), size: 20),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Tombol Tambah Pesanan Baru (khusus Admin/Manajer)
            if (!widget.isEmployee) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final newOrder = await Navigator.of(
                      context,
                      rootNavigator: true,
                    ).push<Map<String, dynamic>>(
                      MaterialPageRoute(builder: (_) => const CreateOrderPage()),
                    );
                    if (newOrder != null) {
                      try {
                        await DummyOrdersStore.instance.addOrder(newOrder);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Pesanan ${newOrder['name']} dicatat & dikirim ke pegawai',
                            ),
                          ),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Gagal menyimpan pesanan: $e',
                            ),
                            backgroundColor: const Color(0xFFC93B3B),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('Tambah Pesanan Baru', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF113D29),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Search Bar
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Cari nama pelanggan...',
                hintStyle: const TextStyle(fontSize: 13, color: Colors.black45),
                prefixIcon: const Icon(Icons.search, color: Colors.black45),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE0EFE5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE0EFE5)),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 12),

            // Filter Chips Horizontal
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Menunggu', 'Diproses', 'Selesai', 'Dibatalkan'].map((status) {
                  final isSelected = _selectedStatus == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(status),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedStatus = status),
                      selectedColor: const Color(0xFF113D29),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : const Color(0xFF14452F),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Catatan Sistem
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6EE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info, color: Color(0xFF14452F), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Catatan Sistem: Pesanan dengan status "Selesai" otomatis memotong stok dan masuk ke laporan pendapatan.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF1D4D36), height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Daftar Kartu Pesanan
            ...filteredOrders.map((order) {
              final status = order['status'] as String;

              Color badgeBg = const Color(0xFFE0F2FE);
              Color badgeText = const Color(0xFF0369A1);
              if (status == 'Menunggu') {
                badgeBg = const Color(0xFFFFF2D6);
                badgeText = const Color(0xFFB87A14);
              } else if (status == 'Selesai') {
                badgeBg = const Color(0xFFD6F7DF);
                badgeText = const Color(0xFF1B6B3A);
              } else if (status == 'Dibatalkan') {
                badgeBg = const Color(0xFFFFE2E2);
                badgeText = const Color(0xFFC93B3B);
              }

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (widget.isEmployee) {
                    DummyOrdersStore.instance.markOrderSeen(order);
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderDetailPage(
                        order: order,
                        isEmployee: widget.isEmployee,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0EFE5)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF6EE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(order['icon'], color: const Color(0xFF14452F), size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order['name'],
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF14452F)),
                              ),
                              Text(
                                order['productName'] ?? order['category'],
                                style: const TextStyle(fontSize: 11, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        if (order['isNew'] == true) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF08A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFF59E0B)),
                            ),
                            child: const Text(
                              'BARU',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F9F5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Volume & Nilai', style: TextStyle(fontSize: 10, color: Colors.black54)),
                              const SizedBox(height: 2),
                              Text(
                                '${order['weight']} • ${order['total']}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF14452F)),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              order['pricePerKg'],
                              style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (status == 'Diproses')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.local_shipping_outlined, size: 15, color: Colors.black54),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    order['schedule'],
                                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => showOrderStatusPickerSheet(
                              context,
                              order: order,
                              isEmployee: widget.isEmployee,
                            ),
                            child: const Text(
                              'Perbarui Status >',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF14452F)),
                            ),
                          ),
                        ],
                      )
                    else if (status == 'Menunggu')
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    const Icon(Icons.schedule, size: 15, color: Colors.black54),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        order['schedule'],
                                        style: const TextStyle(fontSize: 11, color: Colors.black87),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => showOrderStatusPickerSheet(
                                  context,
                                  order: order,
                                  isEmployee: widget.isEmployee,
                                ),
                                child: const Text(
                                  'Perbarui Status >',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF14452F)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7E8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '! Menunggu Diambil Pelanggan',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFB87A14)),
                            ),
                          ),
                        ],
                      )
                    else if (status == 'Selesai')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.payments_outlined, size: 15, color: Color(0xFF1B6B3A)),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    order['schedule'],
                                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => showOrderStatusPickerSheet(
                              context,
                              order: order,
                              isEmployee: widget.isEmployee,
                            ),
                            child: const Text(
                              'Perbarui Status >',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF14452F)),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F6F4),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Icon(Icons.inventory_2_outlined, size: 14, color: Colors.black54),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          order['schedule'],
                                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => showOrderStatusPickerSheet(
                                    context,
                                    order: order,
                                    isEmployee: widget.isEmployee,
                                  ),
                                  child: const Text(
                                    'Perbarui Status >',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF14452F)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                ),
              );
            }),
          ],
        ),
        ),
      ),
    );
      },
    );
  }
}