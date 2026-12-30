import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lelequ/services/auth_service.dart';
import 'package:lelequ/services/business_api_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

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

  bool _isLoading = false;
  bool _isExporting = false;
  int _exportYear = DateTime.now().year;
  int _exportMonth = DateTime.now().month;
  String? _errorMessage;
  int _totalRevenue = 0;
  double _totalWeightKg = 0;
  int _transactionCount = 0;
  List<Map<String, dynamic>> _transactions = const [];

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
    _loadIncomeReport();
  }

  String get _apiPeriod {
    switch (_selectedPeriod) {
      case 'Hari Ini':
        return 'today';
      case 'Bulan Ini':
        return 'month';
      default:
        return 'all';
    }
  }

  Future<void> _loadIncomeReport() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await BusinessApiService.instance.getIncomeReport(
        period: _apiPeriod,
      );
      if (!mounted) return;
      setState(() {
        _totalRevenue = (data['totalRevenue'] as num?)?.round() ?? 0;
        _totalWeightKg = (data['totalWeightKg'] as num?)?.toDouble() ?? 0;
        _transactionCount = (data['transactionCount'] as num?)?.toInt() ?? 0;
        _transactions = List<Map<String, dynamic>>.from(
          (data['transactions'] as List?) ?? const [],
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

  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  Future<void> _exportMonthlyRecap() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final bytes = await BusinessApiService.instance.exportMonthlyRecapExcel(
        year: _exportYear,
        month: _exportMonth,
      );
      final monthPadded = _exportMonth.toString().padLeft(2, '0');
      final filename = 'rekap-bulanan-lelequ-$_exportYear-$monthPadded.xlsx';
      const mimeType =
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

      final XFile xFile;
      if (kIsWeb) {
        xFile = XFile.fromData(
          bytes,
          name: filename,
          mimeType: mimeType,
        );
      } else {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$filename');
        await file.writeAsBytes(bytes, flush: true);
        xFile = XFile(file.path, name: filename, mimeType: mimeType);
      }

      await SharePlus.instance.share(
        ShareParams(
          files: [xFile],
          text:
              'Rekap Bulanan LeleQu - ${_monthNames[_exportMonth - 1]} $_exportYear',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal export Excel: $e'),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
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
                        _loadIncomeReport();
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
            if (AuthService.instance.isAdmin) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDDF3E4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Export Rekap Bulanan (.xlsx)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14452F),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<int>(
                            initialValue: _exportMonth,
                            isDense: true,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: List.generate(12, (index) {
                              final monthNum = index + 1;
                              return DropdownMenuItem(
                                value: monthNum,
                                child: Text(
                                  _monthNames[index],
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            }),
                            onChanged: _isExporting
                                ? null
                                : (val) {
                                    if (val != null) {
                                      setState(() => _exportMonth = val);
                                    }
                                  },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<int>(
                            initialValue: _exportYear,
                            isDense: true,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: List.generate(5, (index) {
                              final year = DateTime.now().year - index;
                              return DropdownMenuItem(
                                value: year,
                                child: Text(
                                  year.toString(),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            }),
                            onChanged: _isExporting
                                ? null
                                : (val) {
                                    if (val != null) {
                                      setState(() => _exportYear = val);
                                    }
                                  },
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _isExporting ? null : _exportMonthlyRecap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF184D35),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: _isExporting
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download_rounded, size: 16),
                          label: Text(
                            _isExporting ? 'Proses' : 'Excel',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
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
                        'Gagal memuat laporan: $_errorMessage',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadIncomeReport,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TOTAL PENDAPATAN (${_selectedPeriod.toUpperCase()})',
                        style: const TextStyle(
                          color: Color(0xFFCDE8D8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: Color(0xFFCDE8D8),
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatRupiah(_totalRevenue),
                    style: const TextStyle(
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
                        '$_transactionCount Transaksi Selesai',
                      ),
                      const SizedBox(width: 8),
                      _buildMiniPill(
                        Icons.scale_outlined,
                        '${_totalWeightKg.toStringAsFixed(0)} kg terjual',
                      ),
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
                  child: Text(
                    '$_transactionCount Transaksi\nSelesai',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14452F),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_transactions.isEmpty && !_isLoading)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE0EFE5)),
                ),
                child: const Text(
                  'Belum ada transaksi selesai pada periode ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              )
            else
              ..._transactions.map((tx) {
                final weight = (tx['weightKg'] as num?)?.toDouble() ?? 0;
                final total = (tx['totalAmount'] as num?)?.round() ?? 0;
                final method = (tx['paymentMethod'] ?? 'COD').toString();
                return _buildCompletedSaleCard(
                  icon: Icons.storefront_outlined,
                  name: (tx['customerName'] ?? '-').toString(),
                  sub: '${tx['orderNumber'] ?? '-'} • ${tx['customerType'] ?? ''}',
                  weight: '${weight.toStringAsFixed(0)} kg',
                  method: method,
                  amount: _formatRupiah(total),
                );
              }),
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
