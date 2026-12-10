import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/summary_card.dart';
import '../../models/pond_model.dart';
import '../../models/user_model.dart';
import '../../core/navigation/role_guard.dart';
import '../../controllers/pond_state.dart';
import '../../widgets/ponds/monitoring_form_sheet.dart';

class EmployeeDashboardPage extends StatelessWidget {
  final UserModel user;
  final PondMonitoringController controller;
  final ValueChanged<AppRouteId> onNavigate;

  const EmployeeDashboardPage({
    super.key,
    required this.user,
    required this.controller,
    required this.onNavigate,
  });

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$h:$min WIB';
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
        final logs = controller.visibleLogsFor(user).take(3).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                    'Tugas operasional hari ini: periksa kondisi kolam dan pemberian pakan pada ${ponds.length} kolam tanggung jawab Anda.',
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
                        onPressed: () {
                          showMonitoringFormSheet(
                            context: context,
                            currentUser: user,
                            controller: controller,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primaryDarkGreen,
                          minimumSize: const Size(150, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.analytics_outlined, size: 18),
                        label: const Text('Input Monitoring'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => onNavigate(AppRouteId.ponds),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.white,
                          side: const BorderSide(color: Color(0x55FFFFFF)),
                          minimumSize: const Size(130, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.water_outlined, size: 18),
                        label: const Text('Kolam Saya'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                  title: 'Kolam Tugas',
                  value: '${ponds.length} Kolam',
                  subtitle: '$normalCount normal · $attentionCount perhatian',
                  icon: Icons.water_drop_outlined,
                ),
                SummaryCard(
                  title: 'Cek Tercatat',
                  value: '${logs.length}',
                  subtitle: 'Pemeriksaan terbaru',
                  icon: Icons.check_circle_outline_rounded,
                  valueColor: AppColors.primaryDarkGreen,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Ringkasan Kolam Tanggung Jawab',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Column(
                children: List.generate(ponds.length, (index) {
                  final pond = ponds[index];
                  final period = controller.activePeriodForPond(pond.id);
                  final isLast = index == ponds.length - 1;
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
                              Text(
                                '${pond.name} (${pond.code})',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                period != null
                                    ? 'Periode ${period.periodNumber} · Est. ${period.estimatedFishCount} ekor (${period.estimatedWeightKg.toStringAsFixed(0)} kg)'
                                    : pond.operationalStatus.label,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: pond.status == PondStatus.normal
                                ? AppColors.successBackground
                                : pond.status == PondStatus.attention
                                    ? AppColors.warningBackground
                                    : AppColors.errorBackground,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            pond.status.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: pond.status == PondStatus.normal
                                  ? AppColors.successText
                                  : pond.status == PondStatus.attention
                                      ? AppColors.warningText
                                      : AppColors.errorText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Monitoring Terbaru',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Column(
                children: List.generate(logs.length, (index) {
                  final log = logs[index];
                  final isLast = index == logs.length - 1;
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
                              '${log.pondName} (Periode ${log.periodNumber})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              _formatTime(log.recordedAt),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'pH ${log.waterPh} · ${log.waterCondition} · ${log.notes}',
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
