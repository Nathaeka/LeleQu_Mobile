import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/more/models/business_models.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class RevenuePage extends StatefulWidget {
  final PondMonitoringController controller;

  const RevenuePage({super.key, required this.controller});

  @override
  State<RevenuePage> createState() => _RevenuePageState();
}

class _RevenuePageState extends State<RevenuePage> {
  String _methodFilter = 'Semua';
  String _searchQuery = '';

  String _formatIDR(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      if (i > 0 && posFromEnd % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pendapatan & Penjualan'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.borderSoft),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final entries = widget.controller.revenueEntries;
          final currentRevenue = widget.controller.monthlyRevenueTotal;
          final totalKg = entries.fold<double>(0, (s, r) => s + r.weightKg);
          final avgOrder =
              entries.isEmpty ? 0 : (currentRevenue / entries.length).round();

          final series = [
            ...widget.controller.historicalMonthlyRevenue,
            MonthlyRevenueItem(
              monthLabel: 'Nov',
              revenue: currentRevenue,
              weightKg: totalKg,
            ),
          ];
          final maxRev = series.fold<int>(
            1,
            (maxVal, item) => item.revenue > maxVal ? item.revenue : maxVal,
          );

          final q = _searchQuery.trim().toLowerCase();
          final filtered = entries.where((e) {
            final matchMethod =
                _methodFilter == 'Semua' || e.paymentMethod == _methodFilter;
            final matchQ = q.isEmpty ||
                e.customerName.toLowerCase().contains(q) ||
                e.orderNumber.toLowerCase().contains(q);
            return matchMethod && matchQ;
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 108,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _RevCard(
                    label: 'Pendapatan Bulan Ini',
                    value: _formatIDR(currentRevenue),
                    sub: '${entries.length} transaksi selesai',
                    valueColor: AppColors.primaryDarkGreen,
                  ),
                  _RevCard(
                    label: 'Volume Terjual',
                    value: '${totalKg.toStringAsFixed(0)} kg',
                    sub: 'Rata-rata ${_formatIDR(avgOrder)}',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Grafik Batang Sederhana
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tren Pendapatan 6 Bulan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...series.map((item) {
                      final ratio = item.revenue / maxRev;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 36,
                              child: Text(
                                item.monthLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: ratio.clamp(0.0, 1.0),
                                  minHeight: 10,
                                  backgroundColor: AppColors.mintSurface,
                                  color: AppColors.accentGreen,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${(item.revenue / 1000000).toStringAsFixed(1)} jt',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari pelanggan atau nomor pesanan...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
              const SizedBox(height: 10),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['Semua', 'Transfer Bank', 'Tunai', 'QRIS']
                      .map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(m),
                            selected: _methodFilter == m,
                            onSelected: (_) =>
                                setState(() => _methodFilter = m),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),

              ...filtered.map(
                (entry) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry.orderNumber} · ${entry.paymentMethod}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry.customerName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_formatDate(entry.date)} · ${entry.weightKg.toStringAsFixed(0)} kg · ${entry.notes}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _formatIDR(entry.amount),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDarkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RevCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color? valueColor;

  const _RevCard({
    required this.label,
    required this.value,
    required this.sub,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
