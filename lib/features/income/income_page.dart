import 'package:flutter/material.dart';

import '../../shared/widgets/lelequ_app_bar.dart';

class IncomePage extends StatefulWidget {
  final bool isActive;

  const IncomePage({super.key, this.isActive = true});

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage>
    with SingleTickerProviderStateMixin {
  String _selectedPeriod = 'Semua';
  late final AnimationController _chartController;

  @override
  void initState() {
    super.initState();
    _chartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isActive) {
      _chartController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant IncomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _chartController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _chartController.dispose();
    super.dispose();
  }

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
                      'Pendapatan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14452F),
                      ),
                    ),
                    Text(
                      'Ringkasan penjualan ikan lele',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF3E4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: Color(0xFF14452F),
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Segmented Tab Periode
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F2EB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: ['Hari Ini', 'Bulan Ini', 'Semua'].map((tab) {
                  final isSelected = _selectedPeriod == tab;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedPeriod = tab);
                        _chartController.forward(from: 0.0);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF184D35)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tab,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF14452F),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Total Pendapatan
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF184D35), Color(0xFF216244)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TOTAL PENDAPATAN (BULAN MEI)',
                        style: TextStyle(
                          color: Color(0xFFCDE8D8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        Icons.calendar_today_outlined,
                        color: Color(0xFFCDE8D8),
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Rp3.750.000',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildMiniPill(
                        Icons.check_circle_outline,
                        '15 Transaksi Selesai',
                      ),
                      const SizedBox(width: 8),
                      _buildMiniPill(Icons.scale_outlined, '150 kg terjual'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Color(0xFF9DF0B5),
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Hanya menghitung pesanan dengan status "Selesai"',
                            style: TextStyle(
                              color: Color(0xFFD5EFE0),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Tren Mingguan dengan Animasi
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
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
                            'Tren Mingguan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14452F),
                            ),
                          ),
                          Text(
                            'Distribusi omzet selama Mei 2024',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6F7DF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Tertinggi: Mgg 3',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B6B3A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 135,
                    child: AnimatedBuilder(
                      animation: _chartController,
                      builder: (context, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildAnimatedBar(
                              '30jt',
                              'Mgg 1',
                              82,
                              false,
                              0.0,
                              0.65,
                            ),
                            _buildAnimatedBar(
                              '20jt',
                              'Mgg 2',
                              78,
                              false,
                              0.12,
                              0.78,
                            ),
                            _buildAnimatedBar(
                              '11jt',
                              'Mgg 3',
                              88,
                              true,
                              0.24,
                              0.90,
                            ),
                            _buildAnimatedBar(
                              '25jt',
                              'Mgg 4',
                              82,
                              false,
                              0.36,
                              1.0,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Catatan Status Pesanan
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6EE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Color(0xFF1B6B3A), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Catatan Status Pesanan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Color(0xFF14452F),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Pesanan yang masih berstatus "Menunggu" atau "Diproses" belum dihitung dalam total pendapatan ini.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF285E3D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Riwayat Penjualan Selesai
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Penjualan\nSelesai',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14452F),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EFE9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '15 Transaksi\nSelesai',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14452F),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildCompletedSaleCard(
              icon: Icons.storefront_outlined,
              name: 'Pak Budi',
              sub: 'Warung Lesehan • 25 Mei 20',
              weight: '20 kg',
              method: 'Metode Tunai',
              amount: 'Rp500.000',
            ),
            _buildCompletedSaleCard(
              icon: Icons.shopping_bag_outlined,
              name: 'Bu Siti',
              sub: 'Pasar Tradisional • 24 Mei 20',
              weight: '15 kg',
              method: 'Transfer Bank',
              amount: 'Rp375.000',
            ),
            _buildCompletedSaleCard(
              icon: Icons.restaurant_outlined,
              name: 'Catering Sedap',
              sub: 'Pesanan Skala Besar • 22',
              weight: '40 kg',
              method: 'Transfer Bank',
              amount: 'Rp1.000.000',
            ),
            _buildCompletedSaleCard(
              icon: Icons.person_outline,
              name: 'MBG Kutasari',
              sub: 'Pesanan Skala Besar',
              weight: '100 kg',
              method: 'Tunai',
              amount: 'Rp2.500.000',
            ),
            const SizedBox(height: 12),

            // Tombol Unduh PDF
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Mengunduh Rekap Laporan Bulanan (.PDF)...',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.download, size: 18),
                label: const Text(
                  'Unduh Rekap Laporan Bulanan (.PDF)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF184D35),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF9DF0B5), size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBar(
    String topLabel,
    String bottomLabel,
    double targetHeight,
    bool isHighlighted,
    double startInterval,
    double endInterval,
  ) {
    final double progress = CurvedAnimation(
      parent: _chartController,
      curve: Interval(startInterval, endInterval, curve: Curves.easeOutBack),
    ).value.clamp(0.0, 1.15);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Opacity(
          opacity: progress.clamp(0.0, 1.0),
          child: Text(
            topLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              color: const Color(0xFF14452F),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 34,
          height: (targetHeight * progress).clamp(4.0, 96.0),
          decoration: BoxDecoration(
            color: isHighlighted
                ? const Color(0xFF1B6B3A)
                : const Color(0xFF8CF2A3),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          bottomLabel,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
            color: const Color(0xFF14452F),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedSaleCard({
    required IconData icon,
    required String name,
    required String sub,
    required String weight,
    required String method,
    required String amount,
  }) {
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
              color: const Color(0xFFEAF6EE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF14452F), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF14452F),
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBF2EE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        weight,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '• $method',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF14452F),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'SELESAI',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B6B3A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
