import 'package:flutter/material.dart';
import 'package:lelequ/services/business_api_service.dart';

import '../../shared/widgets/lelequ_app_bar.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedTab = 'Semua';
  bool _isLoading = false;
  String? _errorMessage;
  List<Map<String, dynamic>> _stockMutations = const [];
  List<Map<String, dynamic>> _orders = const [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  String get _apiCategory {
    switch (_selectedTab) {
      case 'Mutasi Stok':
        return 'stock';
      case 'Penjualan':
        return 'sales';
      default:
        return 'all';
    }
  }

  Future<void> _loadHistory() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await BusinessApiService.instance.getHistoryReport(
        category: _apiCategory,
      );
      if (!mounted) return;
      setState(() {
        _stockMutations = List<Map<String, dynamic>>.from(
          (data['stockMutations'] as List?) ?? const [],
        );
        _orders = List<Map<String, dynamic>>.from(
          (data['orders'] as List?) ?? const [],
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatRupiah(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp$buffer';
  }

  String _formatTime(dynamic raw) {
    if (raw == null) return '-';
    final dt = DateTime.tryParse(raw.toString())?.toLocal();
    if (dt == null) return '-';
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month}/${dt.year} $hh:$mm WIB';
  }

  @override
  Widget build(BuildContext context) {
    final netStockKg = _stockMutations.fold<double>(0, (sum, m) {
      final w = (m['weightKg'] as num?)?.toDouble() ?? 0;
      return (m['type']?.toString().toUpperCase() == 'IN') ? sum + w : sum - w;
    });
    final completedRevenue = _orders
        .where((o) => o['status']?.toString().toUpperCase() == 'SELESAI')
        .fold<int>(
          0,
          (sum, o) => sum + ((o['totalAmount'] as num?)?.round() ?? 0),
        );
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
                      onSelected: (_) {
                        setState(() => _selectedTab = tab);
                        _loadHistory();
                      },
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
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 3),
              ),
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 18,
                      color: Color(0xFFB91C1C),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Gagal memuat riwayat: $_errorMessage',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadHistory,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),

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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Net Mutasi Stok',
                        style: TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                      Text(
                        '${netStockKg >= 0 ? '+' : ''}${netStockKg.toStringAsFixed(0)} kg',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Omzet Selesai',
                        style: TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                      Text(
                        _formatRupiah(completedRevenue),
                        style: const TextStyle(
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

            if ((_selectedTab == 'Semua' || _selectedTab == 'Penjualan') &&
                _orders.isNotEmpty) ...[
              _buildDateHeader(
                'Riwayat Penjualan',
                '${_orders.length} Aktivitas',
              ),
              ..._orders.map((o) {
                final status = (o['status'] ?? 'DIPROSES').toString();
                final isDone = status == 'SELESAI';
                final isCanceled = status == 'DIBATALKAN';
                final weight = (o['weightKg'] as num?)?.toDouble() ?? 0;
                final total = (o['totalAmount'] as num?)?.round() ?? 0;
                return _buildHistoryCard(
                  icon: isDone
                      ? Icons.check_circle
                      : isCanceled
                          ? Icons.cancel_presentation
                          : Icons.hourglass_bottom,
                  iconBg: isDone
                      ? const Color(0xFFD6F7DF)
                      : const Color(0xFFEAF6EE),
                  iconColor:
                      isDone ? const Color(0xFF1B6B3A) : const Color(0xFF14452F),
                  title: isDone
                      ? 'Penjualan Selesai'
                      : isCanceled
                          ? 'Pesanan Dibatalkan'
                          : 'Pesanan $status',
                  titleBadge: o['paymentStatus']?.toString(),
                  titleBadgeIsDanger: isCanceled,
                  subtitle:
                      '${o['customerName'] ?? '-'} (${weight.toStringAsFixed(0)} kg)',
                  rightHighlight: isDone ? '+${_formatRupiah(total)}' : null,
                  rightHighlightColor: const Color(0xFF1B6B3A),
                  time: _formatTime(o['createdAt']),
                  footerIcon: Icons.payments_outlined,
                  footerText: (o['paymentMethod'] ?? 'COD').toString(),
                  footerRightText: o['orderNumber']?.toString(),
                );
              }),
            ],

            if ((_selectedTab == 'Semua' || _selectedTab == 'Mutasi Stok') &&
                _stockMutations.isNotEmpty) ...[
              _buildDateHeader(
                'Mutasi Stok',
                '${_stockMutations.length} Aktivitas',
              ),
              ..._stockMutations.map((m) {
                final isIn =
                    (m['type']?.toString().toUpperCase() ?? 'IN') == 'IN';
                final weight = (m['weightKg'] as num?)?.toDouble() ?? 0;
                return _buildHistoryCard(
                  icon: isIn ? Icons.add_box : Icons.outbox,
                  iconBg: isIn
                      ? const Color(0xFFD6F7DF)
                      : const Color(0xFFFFE5E5),
                  iconColor: isIn
                      ? const Color(0xFF1B6B3A)
                      : const Color(0xFFC93B3B),
                  title: isIn ? 'Stok Masuk' : 'Stok Keluar',
                  subtitle: (m['title'] ?? '-').toString(),
                  rightHighlight:
                      '${isIn ? '+' : '-'}${weight.toStringAsFixed(0)} kg',
                  rightHighlightColor: isIn
                      ? const Color(0xFF1B6B3A)
                      : const Color(0xFFC93B3B),
                  time: _formatTime(m['createdAt']),
                  footerIcon: Icons.inventory_2_outlined,
                  footerText: isIn ? 'Penambahan stok' : 'Pengeluaran stok',
                );
              }),
            ],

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
