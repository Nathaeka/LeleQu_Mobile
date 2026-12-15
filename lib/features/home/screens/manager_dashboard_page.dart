import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/shared/widgets/summary_card.dart';
import 'package:lelequ/features/more/models/business_models.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/core/routes/role_guard.dart';
import 'package:lelequ/features/more/screens/activity_history_page.dart';
import 'package:lelequ/features/ponds/screens/pond_detail_page.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';

class ManagerDashboardPage extends StatelessWidget {
  final UserModel user;
  final PondMonitoringController controller;
  final ValueChanged<AppRouteId> onNavigate;

  const ManagerDashboardPage({
    super.key,
    required this.user,
    required this.controller,
    required this.onNavigate,
  });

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

  String _formatShortCurrency(int amount) {
    if (amount >= 1000000) {
      return 'Rp ${(amount / 1000000).toStringAsFixed(1)} jt';
    }
    return _formatIDR(amount);
  }

  String _formatDateTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$h:$min WIB';
  }

  Color _pondStatusBg(PondStatus status) {
    switch (status) {
      case PondStatus.normal:
        return AppColors.successBackground;
      case PondStatus.attention:
        return AppColors.warningBackground;
      case PondStatus.critical:
        return AppColors.errorBackground;
    }
  }

  Color _pondStatusFg(PondStatus status) {
    switch (status) {
      case PondStatus.normal:
        return AppColors.successText;
      case PondStatus.attention:
        return AppColors.warningText;
      case PondStatus.critical:
        return AppColors.errorText;
    }
  }

  Color _orderStatusBg(OrderStatus status) {
    switch (status) {
      case OrderStatus.selesai:
        return AppColors.successBackground;
      case OrderStatus.dibatalkan:
        return AppColors.errorBackground;
      case OrderStatus.menunggu:
      case OrderStatus.diproses:
        return AppColors.warningBackground;
      case OrderStatus.siapKirim:
        return AppColors.mintSurface;
    }
  }

  Color _orderStatusFg(OrderStatus status) {
    switch (status) {
      case OrderStatus.selesai:
        return AppColors.successText;
      case OrderStatus.dibatalkan:
        return AppColors.errorText;
      case OrderStatus.menunggu:
      case OrderStatus.diproses:
        return AppColors.warningText;
      case OrderStatus.siapKirim:
        return AppColors.primaryDarkGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final ponds = controller.visiblePondsFor(user);
        final normalCount =
            ponds.where((p) => p.status == PondStatus.normal).length;
        final attentionCount = ponds.length - normalCount;
        final totalFish = controller.totalStockFish;
        final totalKg = controller.totalStockWeightKg;
        final activeOrdersList =
            controller.orders.where((o) => o.status.isActive).toList();
        final activeOrders = activeOrdersList.length;
        final activeOrdersKg = controller.activeOrdersWeightKg;
        final revenueTotal = controller.monthlyRevenueTotal;
        final activities = controller.globalActivities.take(4).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Hero Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryDarkGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${user.role.displayName} · ${user.jobTitle}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFA7F3D0),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Halo, ${user.fullName}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$normalCount dari ${ponds.length} kolam dalam kondisi normal · $activeOrders pesanan aktif menunggu pengiriman.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFD6ECE0),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => onNavigate(AppRouteId.ponds),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primaryDarkGreen,
                          minimumSize: const Size(140, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.water_rounded, size: 18),
                        label: const Text('Monitoring Kolam'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => onNavigate(AppRouteId.stock),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.white,
                          side: const BorderSide(color: Color(0x55FFFFFF)),
                          minimumSize: const Size(140, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.inventory_2_outlined, size: 18),
                        label: const Text('Kelola Stok'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4 KPI Cards
            GridView(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 128,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                SummaryCard(
                  title: 'Jumlah Kolam',
                  value: '${ponds.length}',
                  subtitle: '$normalCount normal · $attentionCount perhatian',
                  icon: Icons.water_drop_outlined,
                ),
                SummaryCard(
                  title: 'Estimasi Populasi',
                  value: '$totalFish',
                  subtitle: 'Est. ${totalKg.toStringAsFixed(0)} kg total',
                  icon: Icons.inventory_2_outlined,
                ),
                SummaryCard(
                  title: 'Ringkasan Pesanan',
                  value: '$activeOrders',
                  subtitle: '${activeOrdersKg.toStringAsFixed(0)} kg aktif diproses',
                  icon: Icons.shopping_bag_outlined,
                ),
                SummaryCard(
                  title: 'Ringkasan Pendapatan',
                  value: _formatShortCurrency(revenueTotal),
                  subtitle: '${controller.revenueEntries.length} transaksi selesai',
                  icon: Icons.account_balance_wallet_outlined,
                  valueColor: AppColors.primaryDarkGreen,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Monitoring Kolam Terkini (Ringkas, tanpa suhu/catatan kesehatan)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Monitoring Kolam Terkini',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigate(AppRouteId.ponds),
                  child: const Text('Lihat Kolam →'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Column(
                children: List.generate(
                  ponds.length > 4 ? 4 : ponds.length,
                  (index) {
                    final pond = ponds[index];
                    final activePeriod =
                        controller.activePeriodForPond(pond.id);
                    final popCount = activePeriod?.estimatedFishCount ?? 0;
                    final popKg = activePeriod?.estimatedWeightKg ?? 0;
                    final isLast =
                        index == (ponds.length > 4 ? 3 : ponds.length - 1);

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: isLast
                            ? null
                            : const Border(
                                bottom: BorderSide(color: AppColors.borderSoft),
                              ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        pond.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _pondStatusBg(pond.status),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        pond.status.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _pondStatusFg(pond.status),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${pond.code} · ${pond.category.label} · ${pond.location} · Est. $popCount ekor (${popKg.toStringAsFixed(0)} kg)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PondDetailPage(
                                    pondId: pond.id,
                                    currentUser: user,
                                    controller: controller,
                                  ),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('Periksa'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pesanan Pelanggan Aktif
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Pesanan Pelanggan Aktif',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigate(AppRouteId.orders),
                  child: const Text('Kelola →'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: activeOrdersList.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Belum ada pesanan aktif saat ini.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : Column(
                      children: List.generate(
                        activeOrdersList.length > 3
                            ? 3
                            : activeOrdersList.length,
                        (index) {
                          final order = activeOrdersList[index];
                          final isLast = index ==
                              (activeOrdersList.length > 3
                                  ? 2
                                  : activeOrdersList.length - 1);
                          return InkWell(
                            onTap: () => onNavigate(AppRouteId.orders),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                border: isLast
                                    ? null
                                    : const Border(
                                        bottom: BorderSide(
                                          color: AppColors.borderSoft,
                                        ),
                                      ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          order.customerName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${order.orderNumber} · ${order.weightKg.toStringAsFixed(0)} kg · ${_formatIDR(order.totalAmount)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _orderStatusBg(order.status),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      order.status.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: _orderStatusFg(order.status),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(height: 20),

            // Aktivitas Terbaru
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Aktivitas Terbaru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ActivityHistoryPage(controller: controller),
                      ),
                    );
                  },
                  child: const Text('Lihat Semua →'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Column(
                children: List.generate(activities.length, (index) {
                  final item = activities[index];
                  final isLast = index == activities.length - 1;
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : const Border(
                              bottom: BorderSide(color: AppColors.borderSoft),
                            ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.category,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDarkGreen,
                              ),
                            ),
                            Text(
                              _formatDateTime(item.timestamp),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.detail,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }
}
