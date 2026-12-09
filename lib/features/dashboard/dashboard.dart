import 'package:flutter/material.dart';
import '../../core/theme/apptheme.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          children: [
            // 1. Header Admin & Kolam
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('LeleQu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryDark)),
                    const SizedBox(height: 2),
                    Row(
                      children: const [
                        Icon(Icons.water_drop_outlined, size: 14, color: AppTheme.textMuted),
                        SizedBox(width: 4),
                        Text('Kolam Lele • Gunung Karang - Bobotsari', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                      ],
                    ),
                  ],
                ),
                Switch(value: true, onChanged: (v) {}, activeColor: AppTheme.primaryDark),
              ],
            ),
            const SizedBox(height: 16),

            // Greeting
            const Text('Selamat datang, Pak Andi!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
            const SizedBox(height: 16),

            // 2. Hero Card Pendapatan
            _buildIncomeHeroCard(),
            const SizedBox(height: 16),

            // 3. Grid Status (Stok & Pesanan Aktif)
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    badgeText: 'Siap Panen',
                    badgeColor: AppTheme.primaryLight,
                    badgeTextColor: AppTheme.primaryDark,
                    title: 'STOK TERSEDIA',
                    value: '125 kg',
                    subtitle: 'Ukuran 8-10 ekor/kg',
                    icon: Icons.inventory_2_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    badgeText: 'Perlu Diproses',
                    badgeColor: Colors.grey.shade200,
                    badgeTextColor: AppTheme.textMuted,
                    title: 'PESANAN AKTIF',
                    value: '3 pesanan',
                    subtitle: '1 siap kirim sore ini',
                    icon: Icons.assignment_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 4. Banner Pengingat Pengiriman
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.notifications_active_outlined, color: AppTheme.primaryDark),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Pengingat Pengiriman • Hari ini 16:00', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('1 pesanan (20 kg) siap dikirim sore ini ke Warung Lesehan Pak Budi.', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 5. Aksi Cepat
            const Text('AKSI CEPAT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
                    label: const Text('Tambah Stok', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryDark,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.note_add_outlined, color: AppTheme.primaryDark, size: 18),
                    label: const Text('Buat Pesanan', style: TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryLight,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 6. Pesanan Terbaru List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Pesanan Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                Text('Lihat Semua >', style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 12),
            _buildOrderItem('PB', 'Pak Widodo', '20 kg • Hari ini, 09:30', 'Rp500.000', 'Diproses', AppTheme.statusDiproses, AppTheme.primaryDark),
            _buildOrderItem('BS', 'Bu Teddy', '15 kg • Kemarin, 16:15', 'Rp375.000', 'Menunggu', Colors.grey.shade200, AppTheme.textMuted),
            _buildOrderItem('WS', 'Warung Bu Sumirah', '35 kg • 24 Mei 2024', 'Rp875.000', 'Selesai', AppTheme.primaryDark, Colors.white),
          ],
        ),
      ),
    );
  }

  // Helper Widget Pendapatan Hero Card
  Widget _buildIncomeHeroCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('PENDAPATAN BULAN INI', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
              Icon(Icons.show_chart, color: Colors.white70, size: 18),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Rp3.750.000', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
          const Text('Total penjualan yang selesai bulan ini', style: TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: const [
                Icon(Icons.info_outline, color: Colors.white70, size: 14),
                SizedBox(width: 6),
                Expanded(
                  child: Text('Pendapatan kotor penjualan, belum termasuk pakan & operasional.', style: TextStyle(color: Colors.white70, fontSize: 10)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widget Stat Card
  Widget _buildStatCard({
    required String badgeText,
    required Color badgeColor,
    required Color badgeTextColor,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: AppTheme.primaryDark, size: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(10)),
                child: Text(badgeText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: badgeTextColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  // Helper Widget List Item Pesanan
  Widget _buildOrderItem(String initial, String name, String detail, String price, String status, Color badgeBg, Color badgeText) {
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
          CircleAvatar(
            backgroundColor: AppTheme.primaryLight,
            child: Text(initial, style: const TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(detail, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
                child: Text(status, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: badgeText)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}