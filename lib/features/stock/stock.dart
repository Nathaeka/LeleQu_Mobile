import 'package:flutter/material.dart';
import '../../core/theme/apptheme.dart';

class StockManagementPage extends StatelessWidget {
  const StockManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          children: [
            const Text('Manajemen Stok', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
            const Text('Pantau stok ikan lele secara real-time', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            const SizedBox(height: 16),

            // Card Stok Fisik Utama
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('STOK FISIK TERSEDIA', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(12)),
                        child: const Text('• Siap Jual', style: TextStyle(color: AppTheme.primaryDark, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(text: '125 ', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white)),
                        TextSpan(text: 'kg', style: TextStyle(fontSize: 16, color: Colors.white70)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildSubStockCard('Stok Masuk', '200 kg', '+ Panen & bibit bln ini', Icons.south_west)),
                      const SizedBox(width: 10),
                      Expanded(child: _buildSubStockCard('Stok Keluar', '75 kg', '- Penjualan bln ini', Icons.north_east)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tombol Aksi Masuk / Keluar
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.add_box_outlined, color: Colors.white, size: 18),
                    label: const Text('Stok Masuk', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDark,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.indeterminate_check_box_outlined, color: AppTheme.orangeText, size: 18),
                    label: const Text('Catat Keluar', style: TextStyle(color: AppTheme.orangeText, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.orangeSoft,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Filter Aktivitas Stok
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Aktivitas Stok Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                Text('4 Transaksi', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua', true),
                  _buildFilterChip('Stok Masuk', false),
                  _buildFilterChip('Stok Keluar', false),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // List Aktivitas Stok
            _buildStockActivityItem('Hasil Panen Kolam A1', 'Stok Masuk • 25 Mei 2024, 08:00', '+50 kg', AppTheme.primaryLight, AppTheme.primaryDark),
            _buildStockActivityItem('Pesanan Pak Budi', 'Stok Keluar • 24 Mei 2024, 14:30', '-20 kg', AppTheme.orangeSoft, AppTheme.orangeText),
            _buildStockActivityItem('Langsung Bu Siti', 'Stok Keluar • 23 Mei 2024, 10:15', '-15 kg', AppTheme.orangeSoft, AppTheme.orangeText),
            _buildStockActivityItem('Panen Raya Kolam B', 'Stok Masuk • 20 Mei 2024, 07:00', '+150 kg', AppTheme.primaryLight, AppTheme.primaryDark),
          ],
        ),
      ),
    );
  }

  Widget _buildSubStockCard(String title, String value, String desc, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 12),
              const SizedBox(width: 4),
              Text(title, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          Text(desc, style: const TextStyle(color: Colors.white54, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primaryDark : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: isSelected ? Colors.white : AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStockActivityItem(String title, String subtitle, String weight, Color bgIcon, Color textWeight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bgIcon, borderRadius: BorderRadius.circular(10)),
            child: Icon(weight.startsWith('+') ? Icons.add : Icons.north_east, color: textWeight, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: bgIcon, borderRadius: BorderRadius.circular(8)),
            child: Text(weight, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textWeight)),
          ),
        ],
      ),
    );
  }
}