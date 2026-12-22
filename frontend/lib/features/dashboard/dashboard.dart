import 'package:flutter/material.dart';

import '../../data/datasources/dummy_orders_store.dart';
import '../../shared/widgets/lelequ_app_bar.dart';

class DashboardPage extends StatelessWidget {
  final VoidCallback? onNavigateToOrders;

  const DashboardPage({super.key, this.onNavigateToOrders});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FBF5),
      appBar: const LeleQuAppBar(),
      body: ListenableBuilder(
        listenable: DummyOrdersStore.instance,
        builder: (context, _) {
          final allOrders = DummyOrdersStore.instance.orders;
          final activeOrders = allOrders
              .where((o) => o['status'] == 'Diproses' || o['status'] == 'Menunggu')
              .toList();
          final waitingCount =
              allOrders.where((o) => o['status'] == 'Menunggu').length;
          final latestOrders = allOrders.take(3).toList();
          final reminderOrder =
              activeOrders.isNotEmpty ? activeOrders.first : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (DummyOrdersStore.instance.isSyncing)
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: LinearProgressIndicator(minHeight: 3),
              ),
            if (DummyOrdersStore.instance.lastSyncError != null)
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
                        'Gagal memuat data server: ${DummyOrdersStore.instance.lastSyncError}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: DummyOrdersStore.instance.syncFromApi,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            const Text(
              'Selamat datang, Bambang',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF14452F),
              ),
            ),
            const SizedBox(height: 14),

            // Kartu Utama Pendapatan Bulan Ini
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF184D35), Color(0xFF1E5E41)],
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
                      const Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet_outlined,
                            color: Color(0xFFA3E4B7),
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'PENDAPATAN BULAN INI',
                            style: TextStyle(
                              color: Color(0xFFD5EFE0),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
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
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.trending_up,
                          color: Color(0xFF9DF0B5),
                          size: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    DummyOrdersStore.instance.formattedMonthlyRevenue,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total penjualan selesai bulan ini (${DummyOrdersStore.instance.completedOrdersThisMonth} transaksi)',
                    style: const TextStyle(color: Color(0xFFCDE8D8), fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Color(0xFFA3E4B7),
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pendapatan kotor penjualan, belum termasuk pakan & operasional.',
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

            // Grid Stok Tersedia & Pesanan Aktif
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBDF5C8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.inventory_2_outlined,
                                size: 18,
                                color: Color(0xFF14452F),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1D6B3B),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Siap Panen',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'STOK TERSEDIA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF285E3D),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${DummyOrdersStore.instance.currentStock}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF14452F),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'kg',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF14452F),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Row(
                          children: [
                            Icon(
                              Icons.straighten,
                              size: 14,
                              color: Color(0xFF285E3D),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Ukuran 8-10 ekor/kg',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF285E3D),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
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
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF7EE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.assignment_outlined,
                                size: 18,
                                color: Color(0xFF14452F),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEBF2EE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Perlu Diproses',
                                style: TextStyle(
                                  color: Color(0xFF2E5440),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'PESANAN AKTIF',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${activeOrders.length}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF14452F),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Pesanan',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF14452F),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.local_shipping_outlined,
                              size: 14,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '$waitingCount menunggu diambil',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Pengingat Pengiriman
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBDF5C8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: Color(0xFF14452F),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Pengingat Pengiriman',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF14452F),
                              ),
                            ),
                            Text(
                              reminderOrder != null ? 'Aktif' : 'Selesai',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reminderOrder != null
                              ? '${reminderOrder['name']} (${reminderOrder['weight']}) • Status: ${reminderOrder['status']}'
                              : 'Semua pesanan aktif sudah selesai.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Pesanan Terbaru
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text(
                      'Pesanan Terbaru',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14452F),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2EFE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${activeOrders.length} Aktif',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: onNavigateToOrders,
                  child: const Text(
                    'Lihat Semua >',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2E7D4F),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...latestOrders.map((order) {
              final name = (order['name'] ?? 'Pelanggan').toString();
              final parts = name.trim().split(RegExp(r'\s+'));
              final initials = parts.length >= 2
                  ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
                  : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
              final status = (order['status'] ?? 'Diproses').toString();
              Color statusBg = const Color(0xFFE0F2FE);
              Color statusText = const Color(0xFF0369A1);
              if (status == 'Menunggu') {
                statusBg = const Color(0xFFFFF2D6);
                statusText = const Color(0xFFB87A14);
              } else if (status == 'Selesai') {
                statusBg = const Color(0xFF14452F);
                statusText = Colors.white;
              } else if (status == 'Dibatalkan') {
                statusBg = const Color(0xFFFFE2E2);
                statusText = const Color(0xFFC93B3B);
              }

              return _buildRecentOrderCard(
                initials: initials,
                avatarBg: status == 'Selesai'
                    ? const Color(0xFF14452F)
                    : const Color(0xFFBDF5C8),
                avatarText: status == 'Selesai'
                    ? Colors.white
                    : const Color(0xFF14452F),
                name: name,
                subtitle: '${order['weight']} • ${order['productName'] ?? order['category']}',
                amount: '${order['total']}',
                status: status,
                statusBg: statusBg,
                statusText: statusText,
              );
            }),
          ],
        ),
      );
        },
      ),
    );
  }

  Widget _buildRecentOrderCard({
    required String initials,
    required Color avatarBg,
    required Color avatarText,
    required String name,
    required String subtitle,
    required String amount,
    required String status,
    required Color statusBg,
    required Color statusText,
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
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: avatarBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              initials,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: avatarText,
                fontSize: 14,
              ),
            ),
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusText,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
