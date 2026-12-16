import 'package:flutter/material.dart';
import '../../shared/widgets/lelequ_app_bar.dart';
import 'order_detail_pages.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String _selectedStatus = 'Semua';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _orders = [
    {
      'name': 'Pak Budi',
      'category': 'Warung Lesehan Barokah',
      'weight': '20 kg',
      'total': 'Rp500.000',
      'pricePerKg': 'Rp25.000/kg',
      'schedule': 'Hari ini, 26 Mei • Ambil di kolam',
      'status': 'Diproses',
      'icon': Icons.storefront_outlined,
    },
    {
      'name': 'Pak Andi',
      'category': 'Catering Berkah',
      'weight': '30 kg',
      'total': 'Rp750.000',
      'pricePerKg': 'Rp25.000/kg',
      'schedule': 'Besok, 27 Mei • Ambil di kolam',
      'status': 'Menunggu',
      'icon': Icons.restaurant_outlined,
    },
    {
      'name': 'Bu Siti',
      'category': 'Baru',
      'weight': '15 kg',
      'total': 'Rp375.000',
      'pricePerKg': 'Rp25.000/kg',
      'schedule': '24 Mei 2024 • Selesai dibayar',
      'status': 'Selesai',
      'icon': Icons.shopping_bag_outlined,
    },
    {
      'name': 'Bu Sri',
      'category': 'Pelanggan Reguler',
      'weight': '2 kg',
      'total': 'Rp25.000',
      'pricePerKg': '22 Mei 2024',
      'schedule': 'Stok dikembalikan',
      'status': 'Dibatalkan',
      'icon': Icons.store_outlined,
    },
    {
      'name': 'Pak Joko',
      'category': 'Pecel Lele Mas Joko',
      'weight': '25 kg',
      'total': 'Rp625.000',
      'pricePerKg': 'Rp25.000/kg',
      'schedule': '28 Mei 2024 • Ambil di kolam',
      'status': 'Menunggu',
      'icon': Icons.storefront_outlined,
    },
    {
      'name': 'Bu Dewi',
      'category': 'Warung Mbak Yanti',
      'weight': '12 kg',
      'total': 'Rp300.000',
      'pricePerKg': 'Rp25.000/kg',
      'schedule': '21 Mei 2024 • Selesai dibayar',
      'status': 'Selesai',
      'icon': Icons.restaurant_outlined,
    },
    {
      'name': 'Mas Hendra',
      'category': 'Rumah Makan Sederhana',
      'weight': '40 kg',
      'total': 'Rp1.000.000',
      'pricePerKg': 'Rp25.000/kg',
      'schedule': 'Hari ini, 26 Mei • Diantar',
      'status': 'Diproses',
      'icon': Icons.local_shipping_outlined,
    },
  ];

  void _cycleOrderStatus(int index) {
    final current = _orders[index]['status'];
    setState(() {
      if (current == 'Menunggu') {
        _orders[index]['status'] = 'Diproses';
      } else if (current == 'Diproses') {
        _orders[index]['status'] = 'Selesai';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _orders.where((order) {
      final matchesStatus = _selectedStatus == 'Semua' || order['status'] == _selectedStatus;
      final matchesSearch = order['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesStatus && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3FBF5),
      appBar: const LeleQuAppBar(),
      body: SingleChildScrollView(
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

            // Tombol Tambah Pesanan Baru
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Form Tambah Pesanan Baru dibuka')),
                  );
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
            ...filteredOrders.asMap().entries.map((entry) {
              final index = entry.key;
              final order = entry.value;
              final status = order['status'] as String;

              Color badgeBg = const Color(0xFFD6F7DF);
              Color badgeText = const Color(0xFF1B6B3A);
              if (status == 'Menunggu') {
                badgeBg = const Color(0xFFFFF2D6);
                badgeText = const Color(0xFFB87A14);
              } else if (status == 'Dibatalkan') {
                badgeBg = const Color(0xFFFFE2E2);
                badgeText = const Color(0xFFC93B3B);
              }

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OrderDetailPage(order: order),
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
                                order['category'],
                                style: const TextStyle(fontSize: 11, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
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
                          Row(
                            children: [
                              const Icon(Icons.local_shipping_outlined, size: 15, color: Colors.black54),
                              const SizedBox(width: 6),
                              Text(order['schedule'], style: const TextStyle(fontSize: 11, color: Colors.black87)),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => _cycleOrderStatus(index),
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
                            children: [
                              const Icon(Icons.schedule, size: 15, color: Colors.black54),
                              const SizedBox(width: 6),
                              Text(order['schedule'], style: const TextStyle(fontSize: 11, color: Colors.black87)),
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
                              '! Menunggu Pengambilan',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFB87A14)),
                            ),
                          ),
                        ],
                      )
                    else if (status == 'Selesai')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.payments_outlined, size: 15, color: Color(0xFF1B6B3A)),
                              const SizedBox(width: 6),
                              Text(order['schedule'], style: const TextStyle(fontSize: 11, color: Colors.black87)),
                            ],
                          ),
                          const Text(
                            'Masuk Kas',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6BCB8B)),
                          ),
                        ],
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F6F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.inventory_2_outlined, size: 14, color: Colors.black54),
                            const SizedBox(width: 6),
                            Text(order['schedule'], style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          ],
                        ),
                      ),
                  ],
                ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}