import 'package:flutter/material.dart';

import '../../shared/widgets/lelequ_app_bar.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  String _selectedFilter = 'Semua';

  final List<Map<String, dynamic>> _activities = [
    {
      'title': 'Hasil Panen Kolam A1',
      'type': 'Stok Masuk',
      'date': '25 Mei 2024, 08:00',
      'weight': '+50 kg',
      'isIn': true,
      'icon': Icons.add,
    },
    {
      'title': 'Pesanan Pak Budi',
      'type': 'Stok Keluar',
      'date': '24 Mei 2024, 14:30',
      'weight': '-20 kg',
      'isIn': false,
      'icon': Icons.north_east,
    },
    {
      'title': 'Langsung Bu Siti',
      'type': 'Stok Keluar',
      'date': '23 Mei 2024, 10:15',
      'weight': '-15 kg',
      'isIn': false,
      'icon': Icons.shopping_cart_outlined,
    },
    {
      'title': 'Panen Raya Kolam B',
      'type': 'Stok Masuk',
      'date': '20 Mei 2024, 07:00',
      'weight': '+150 kg',
      'isIn': true,
      'icon': Icons.inventory_2_outlined,
    },
  ];

  void _showStockFormModal(bool isStockIn) {
    final titleCtrl = TextEditingController();
    final weightCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isStockIn ? 'Catat Stok Masuk' : 'Catat Stok Keluar',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14452F),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Keterangan (mis. Panen Kolam A2)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: weightCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Berat (kg)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty && weightCtrl.text.isNotEmpty) {
                    setState(() {
                      _activities.insert(0, {
                        'title': titleCtrl.text,
                        'type': isStockIn ? 'Stok Masuk' : 'Stok Keluar',
                        'date': 'Hari ini',
                        'weight':
                            '${isStockIn ? '+' : '-'}${weightCtrl.text} kg',
                        'isIn': isStockIn,
                        'icon': isStockIn ? Icons.add : Icons.north_east,
                      });
                    });
                    Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF14452F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Simpan Catatan Stok'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _activities.where((item) {
      if (_selectedFilter == 'Semua') return true;
      return item['type'] == _selectedFilter;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3FBF5),
      appBar: const LeleQuAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Manajemen Stok',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14452F),
              ),
            ),
            const Text(
              'Pantau stok ikan lele secara real-time',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 14),

            // Kartu Stok Fisik Tersedia
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF184D35), Color(0xFF236647)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'STOK FISIK TERSEDIA',
                        style: TextStyle(
                          color: Color(0xFFCDE8D8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFBDF5C8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 3,
                              backgroundColor: Color(0xFF14452F),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Siap Jual',
                              style: TextStyle(
                                color: Color(0xFF14452F),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '125',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'kg',
                        style: TextStyle(
                          color: Color(0xFFCDE8D8),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.south_east,
                                    color: Color(0xFF9DF0B5),
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Stok Masuk',
                                    style: TextStyle(
                                      color: Color(0xFFD5EFE0),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(
                                '200 kg',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '+ Panen & bibit bln ini',
                                style: TextStyle(
                                  color: Color(0xFF9DF0B5),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.north_east,
                                    color: Color(0xFFFFD5B8),
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Stok Keluar',
                                    style: TextStyle(
                                      color: Color(0xFFD5EFE0),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(
                                '75 kg',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '- Penjualan bln ini',
                                style: TextStyle(
                                  color: Color(0xFFFFD5B8),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Tombol Stok Masuk & Catat Keluar
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showStockFormModal(true),
                    icon: const Icon(Icons.add_box_outlined, size: 18),
                    label: const Text(
                      'Stok Masuk',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF113D29),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showStockFormModal(false),
                    icon: const Icon(
                      Icons.indeterminate_check_box_outlined,
                      size: 18,
                    ),
                    label: const Text(
                      'Catat Keluar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFE5D4),
                      foregroundColor: const Color(0xFF8C3B14),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Header & Filter Aktivitas Stok
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.history, size: 18, color: Color(0xFF14452F)),
                    SizedBox(width: 6),
                    Text(
                      'Aktivitas Stok Terbaru',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14452F),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${filtered.length} Transaksi',
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: ['Semua', 'Stok Masuk', 'Stok Keluar'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                    selectedColor: const Color(0xFF14452F),
                    backgroundColor: const Color(0xFFE5EFE9),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF14452F),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    side: BorderSide.none,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            // Daftar Aktivitas Stok
            ...filtered.map((item) {
              final bool isIn = item['isIn'];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE0EFE5)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isIn
                            ? const Color(0xFFD6F7DF)
                            : const Color(0xFFFFE8D9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        item['icon'],
                        color: isIn
                            ? const Color(0xFF1B6B3A)
                            : const Color(0xFFC2541E),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF14452F),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item['type']} • ${item['date']}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isIn
                            ? const Color(0xFFBDF5C8)
                            : const Color(0xFFFFE5D4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item['weight'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isIn
                              ? const Color(0xFF14452F)
                              : const Color(0xFFB54714),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),

            // Kartu Formulir Cepat
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6EE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD0E8D8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.edit_note, color: Color(0xFF14452F)),
                          SizedBox(width: 6),
                          Text(
                            'Formulir Cepat',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14452F),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFBDF5C8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Instan',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF14452F),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Simpan timbangan panen atau penjualan harian langsung ke pencatatan stok fisik.',
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showStockFormModal(true),
                      icon: const Icon(Icons.playlist_add, size: 18),
                      label: const Text(
                        'Buka Formulir Catat Stok',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF184D35),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
    );
  }
}
