import 'package:flutter/material.dart';

import '../../shared/widgets/lelequ_app_bar.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedTab = 'Semua';

  @override
  Widget build(BuildContext context) {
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
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Aktivitas',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14452F),
                      ),
                    ),
                    Text(
                      'Lihat mutasi stok dan catatan transaksi',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6F7DF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.show_chart,
                    color: Color(0xFF14452F),
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Baris Filter Bulan & Ikon Pencarian/Unduh
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE0EFE5)),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Color(0xFF14452F),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Mei 2024',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_drop_down,
                        size: 18,
                        color: Color(0xFF14452F),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _buildSquareAction(Icons.search),
                const SizedBox(width: 8),
                _buildSquareAction(Icons.download_outlined),
              ],
            ),
            const SizedBox(height: 10),

            // Filter Kategori Aktivitas
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Mutasi Stok', 'Penjualan'].map((tab) {
                  final isSelected = _selectedTab == tab;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tab),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _selectedTab = tab),
                      selectedColor: const Color(0xFF14452F),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF14452F),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Kartu Ringkasan Mutasi & Omzet
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF6EE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_outlined,
                      color: Color(0xFF14452F),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Mutasi Mei',
                        style: TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                      Text(
                        '+30 kg',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Omzet Selesai',
                        style: TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                      Text(
                        'Rp1.375.000',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B6B3A),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Grup Tanggal: Hari Ini — 26 Mei 2024
            _buildDateHeader('Hari Ini — 26 Mei 2024', '1 Aktivitas'),
            if (_selectedTab == 'Semua' || _selectedTab == 'Penjualan')
              _buildHistoryCard(
                icon: Icons.hourglass_bottom,
                iconBg: const Color(0xFFEAF6EE),
                iconColor: const Color(0xFF14452F),
                title: 'Pesanan Diproses',
                subtitle: 'Pak Budi • 20 kg',
                time: '09:30 WIB',
                footerIcon: Icons.local_shipping_outlined,
                footerText: 'Persiapan pengemasan',
                footerBadge: 'Sedang Disiapkan',
              ),

            // Grup Tanggal: Kemarin — 25 Mei 2024
            _buildDateHeader('Kemarin — 25 Mei 2024', '2 Aktivitas'),
            if (_selectedTab == 'Semua' || _selectedTab == 'Penjualan')
              _buildHistoryCard(
                icon: Icons.check_circle,
                iconBg: const Color(0xFFD6F7DF),
                iconColor: const Color(0xFF1B6B3A),
                title: 'Penjualan Selesai',
                titleBadge: 'Lunas',
                subtitle: 'Bu Siti (15 kg)',
                rightHighlight: '+Rp375.000',
                rightHighlightColor: const Color(0xFF1B6B3A),
                time: '16:15 WIB',
                footerIcon: Icons.payments_outlined,
                footerText: 'Pembayaran Tunai',
                footerRightText: 'Nota #TRX-942',
              ),
            if (_selectedTab == 'Semua' || _selectedTab == 'Mutasi Stok')
              _buildHistoryCard(
                icon: Icons.add_box,
                iconBg: const Color(0xFFD6F7DF),
                iconColor: const Color(0xFF1B6B3A),
                title: 'Stok Masuk',
                subtitle: 'Panen Parsial Kolam Bioflok A1',
                rightHighlight: '+50 kg',
                rightHighlightColor: const Color(0xFF1B6B3A),
                time: '08:00 WIB',
                footerIcon: Icons.set_meal_outlined,
                footerText: 'Lele ukuran konsumsi (8-10 ekor/kg)',
              ),

            // Grup Tanggal: 24 Mei 2024
            _buildDateHeader('24 Mei 2024', '2 Aktivitas'),
            if (_selectedTab == 'Semua' || _selectedTab == 'Mutasi Stok')
              _buildHistoryCard(
                icon: Icons.outbox,
                iconBg: const Color(0xFFFFE5E5),
                iconColor: const Color(0xFFC93B3B),
                title: 'Stok Keluar',
                subtitle: 'Pesanan Pak Budi',
                rightHighlight: '-20 kg',
                rightHighlightColor: const Color(0xFFC93B3B),
                time: '14:30 WIB',
                footerIcon: Icons.storefront_outlined,
                footerText: 'Diambil Sendiri',
                footerRightText: 'DO-8831',
              ),
            if (_selectedTab == 'Semua' || _selectedTab == 'Penjualan')
              _buildHistoryCard(
                icon: Icons.cancel_presentation,
                iconBg: const Color(0xFFF0F4F1),
                iconColor: Colors.black54,
                title: 'Pesanan Dibatalkan',
                titleBadge: 'Batal',
                titleBadgeIsDanger: true,
                subtitle: 'Pelanggan batalkan pesanan #ORD-068',
                time: '11:00 WIB',
                footerIcon: Icons.history,
                footerText: 'Stok 10 kg dilepas kembali ke Kolam B2',
              ),

            // Grup Tanggal: 22 Mei 2024
            _buildDateHeader('22 Mei 2024', '1 Aktivitas'),
            if (_selectedTab == 'Semua' || _selectedTab == 'Penjualan')
              _buildHistoryCard(
                icon: Icons.verified,
                iconBg: const Color(0xFFD6F7DF),
                iconColor: const Color(0xFF1B6B3A),
                title: 'Penjualan Selesai',
                titleBadge: 'Transfer Bank',
                subtitle: 'Catering Sedap (40 kg)',
                rightHighlight: '+Rp1.000.000',
                rightHighlightColor: const Color(0xFF1B6B3A),
                time: '15:45 WIB',
                footerIcon: Icons.account_balance,
                footerText: 'BCA Ref: 78912401 • Terverifikasi Otomatis',
              ),

            const SizedBox(height: 12),

            // Kartu Bawah Reset Filter
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF6EE),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.manage_search,
                      size: 32,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Aktivitas Sesuai Filter Lengkap',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Belum ada aktivitas baru pada filter ini. Coba ganti rentang bulan atau kembalikan ke filter semua transaksi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _selectedTab = 'Semua'),
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                    label: const Text(
                      'Reset Filter',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFBDF5C8),
                      foregroundColor: const Color(0xFF14452F),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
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

  Widget _buildSquareAction(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0EFE5)),
      ),
      child: Icon(icon, size: 18, color: const Color(0xFF14452F)),
    );
  }

  Widget _buildDateHeader(String dateLabel, String countLabel) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 4, backgroundColor: Color(0xFF1B6B3A)),
              const SizedBox(width: 8),
              Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14452F),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6EE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              countLabel,
              style: const TextStyle(fontSize: 10, color: Color(0xFF14452F)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    String? titleBadge,
    bool titleBadgeIsDanger = false,
    required String subtitle,
    String? rightHighlight,
    Color? rightHighlightColor,
    required String time,
    required IconData footerIcon,
    required String footerText,
    String? footerBadge,
    String? footerRightText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0EFE5)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF14452F),
                          ),
                        ),
                        if (titleBadge != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: titleBadgeIsDanger
                                  ? const Color(0xFFFFE2E2)
                                  : const Color(0xFFD6F7DF),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              titleBadge,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: titleBadgeIsDanger
                                    ? const Color(0xFFC93B3B)
                                    : const Color(0xFF1B6B3A),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (rightHighlight != null)
                    Text(
                      rightHighlight,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: rightHighlightColor,
                      ),
                    ),
                  Text(
                    time,
                    style: const TextStyle(fontSize: 10, color: Colors.black45),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F9F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(footerIcon, size: 14, color: Colors.black54),
                        const SizedBox(width: 6),
                        Text(
                          footerText,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    if (footerRightText != null)
                      Text(
                        footerRightText,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
                if (footerBadge != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBDF5C8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      footerBadge,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14452F),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
