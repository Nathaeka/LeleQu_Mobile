import 'package:flutter/material.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';
import 'package:lelequ/features/ponds/screens/employee_pond_detail_page.dart';
import 'package:lelequ/features/harvest/screens/employee_harvest_forms.dart';

class EmployeeHarvestPage extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;
  final int initialTabIndex;
  final ValueChanged<String>? onOpenMonitoringForPond;

  const EmployeeHarvestPage({
    super.key,
    required this.currentUser,
    required this.controller,
    this.initialTabIndex = 0,
    this.onOpenMonitoringForPond,
  });

  @override
  State<EmployeeHarvestPage> createState() => _EmployeeHarvestPageState();
}

class _EmployeeHarvestPageState extends State<EmployeeHarvestPage> {
  late int _activeTab; // 0 = Kolam Aktif, 1 = Status Pengajuan

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, 1);
  }

  @override
  void didUpdateWidget(covariant EmployeeHarvestPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTabIndex != oldWidget.initialTabIndex) {
      _activeTab = widget.initialTabIndex.clamp(0, 1);
    }
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatNumber(int value) {
    final str = value.toString();
    final buf = StringBuffer();
    for (var i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buf.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return buf.toString();
  }

  Future<void> _openPartialHarvest(Pond pond) async {
    await Navigator.of(context).push<bool>(
      LeleQuPageRoute<bool>(
        builder: (_) => EmployeePartialHarvestPage(
          initialPondId: pond.id,
          currentUser: widget.currentUser,
          controller: widget.controller,
        ),
      ),
    );
  }

  Future<void> _openFullHarvestRequest(Pond pond) async {
    final submitted = await Navigator.of(context).push<bool>(
      LeleQuPageRoute<bool>(
        builder: (_) => EmployeeFullHarvestRequestPage(
          initialPondId: pond.id,
          currentUser: widget.currentUser,
          controller: widget.controller,
        ),
      ),
    );
    if (submitted == true && mounted) {
      setState(() => _activeTab = 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ponds = widget.controller.visiblePondsFor(widget.currentUser);
        final activePonds = ponds.where((p) {
          final per = widget.controller.activePeriodForPond(p.id);
          return per != null && per.status.isStocked;
        }).toList();
        final allHarvests =
            widget.controller.visibleHarvestsFor(widget.currentUser);
        final partialHarvests = allHarvests
            .where((h) => h.harvestType == HarvestType.partial)
            .toList();
        final fullRequests = allHarvests
            .where((h) => h.harvestType == HarvestType.full)
            .toList();
        final pendingCount = fullRequests
            .where(
              (h) =>
                  h.confirmationStatus ==
                  HarvestConfirmationStatus.pendingConfirmation,
            )
            .length;

        return Column(
          children: [
            // Sticky Header matching Prototype Screen 7
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pencatatan Panen',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Catat panen sebagian atau ajukan panen seluruhnya',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LeleQuSegmentedTabs(
                    labels: const ['Kolam Aktif', 'Status Pengajuan'],
                    badgeCounts: [0, pendingCount],
                    activeIndex: _activeTab,
                    onChanged: (i) => setState(() => _activeTab = i),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderSoft),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.02),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey('harvest-tab-$_activeTab'),
                  child: _activeTab == 0
                      ? _buildActivePondsTab(
                          activePonds,
                          partialHarvests,
                          fullRequests,
                        )
                      : _buildStatusTab(fullRequests),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActivePondsTab(
    List<Pond> activePonds,
    List<HarvestRecord> partialHarvests,
    List<HarvestRecord> fullRequests,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        // Visual Legend distinguishing Partial vs Full Request
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAFBF0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Panen Sebagian',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDarkGreen,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Periode tetap aktif, langsung tercatat.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.successText,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.warningBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warningBorder),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Panen Seluruhnya',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.warningText,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Pengajuan tutup periode (butuh Manager).',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.warningText,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (activePonds.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 36,
                  color: AppColors.primaryDarkGreen,
                ),
                SizedBox(height: 8),
                Text(
                  'Belum Ada Kolam Periode Aktif',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          )
        else
          ...activePonds.map((pond) {
            final period = widget.controller.activePeriodForPond(pond.id)!;
            HarvestRecord? pendingFull;
            for (final req in fullRequests) {
              if (req.pondId == pond.id &&
                  req.confirmationStatus ==
                      HarvestConfirmationStatus.pendingConfirmation) {
                pendingFull = req;
                break;
              }
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: pendingFull != null
                      ? AppColors.warningBorder
                      : AppColors.borderSoft,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                pond.name,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                pond.code,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Hari ke-${period.cultureDays} · Mulai ${_formatDate(period.startDate ?? period.plannedStockingDate)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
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
                          color: AppColors.mintSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Aktif',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDarkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.softGreenBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _HarvestStat(
                            label: 'Awal',
                            value: _formatNumber(period.initialSeedCount),
                          ),
                        ),
                        Expanded(
                          child: _HarvestStat(
                            label: 'Est. Kini',
                            value: _formatNumber(period.estimatedFishCount),
                            valueColor: AppColors.primaryDarkGreen,
                          ),
                        ),
                        Expanded(
                          child: _HarvestStat(
                            label: 'Panen Sblm',
                            value:
                                '${period.totalHarvestedWeightKg.toStringAsFixed(0)} kg',
                            valueColor: AppColors.accentGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (pendingFull != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.warningBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            children: [
                              LeleQuIcon(
                                LeleQuIconType.clock,
                                size: 15,
                                color: AppColors.warningText,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Menunggu Konfirmasi Manager',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.warningText,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pengajuan panen seluruhnya diajukan pada ${_formatDate(pendingFull.harvestDate)}. Periode belum resmi berakhir.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.warningText,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LeleQuButton(
                            onTap: () => setState(() => _activeTab = 1),
                            backgroundColor: AppColors.warningAccent,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: const Center(
                              child: Text(
                                'Lihat Status Pengajuan',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LeleQuButton(
                          onTap: () => _openPartialHarvest(pond),
                          backgroundColor: AppColors.primaryDarkGreen,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Panen Sebagian',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                              Text(
                                'Periode Tetap Aktif →',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.mintSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        LeleQuButton(
                          onTap: () => _openFullHarvestRequest(pond),
                          backgroundColor: AppColors.warningBackground,
                          borderColor: AppColors.warningBorder,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Ajukan Panen Seluruhnya',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warningText,
                                ),
                              ),
                              Text(
                                'Perlu Konfirmasi Manager →',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.warningText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          }),

        if (partialHarvests.isNotEmpty) ...[
          const SizedBox(height: 6),
          const Text(
            'Riwayat Panen Sebagian Terbaru',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...partialHarvests.take(4).map(
                (h) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderSoft),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.mintSurface,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    h.pondName,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryDarkGreen,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _formatDate(h.harvestDate),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            if (h.notes.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                h.notes,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${h.weightKg.toStringAsFixed(0)} kg',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.accentGreen,
                            ),
                          ),
                          if (h.fishCount != null)
                            Text(
                              '${_formatNumber(h.fishCount!)} ekor',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ],
    );
  }

  Widget _buildStatusTab(List<HarvestRecord> fullRequests) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppColors.warningBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.warningBorder),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LeleQuIcon(
                LeleQuIconType.info,
                size: 16,
                color: AppColors.warningText,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Periode budidaya belum resmi berakhir selama pengajuan masih berstatus Menunggu Konfirmasi Manager. Anda tetap dapat mencatat monitoring bila diperlukan.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.warningText,
                    height: 1.38,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (fullRequests.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 36,
                  color: AppColors.primaryDarkGreen,
                ),
                SizedBox(height: 8),
                Text(
                  'Belum Ada Pengajuan Panen Penuh',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          )
        else
          ...fullRequests.map((req) {
            final isPending = req.confirmationStatus ==
                HarvestConfirmationStatus.pendingConfirmation;
            final pond = widget.controller.findPondById(req.pondId);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isPending
                      ? AppColors.warningBorder
                      : AppColors.borderSoft,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        req.pondName,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (pond != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          pond.code,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Diajukan: ${_formatDate(req.harvestDate)} · Oleh ${req.officerName}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isPending
                          ? AppColors.warningBackground
                          : AppColors.successBackground,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isPending
                            ? AppColors.warningBorder
                            : const Color(0xFFBBF7D0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LeleQuIcon(
                          isPending
                              ? LeleQuIconType.clock
                              : LeleQuIconType.check,
                          size: 14,
                          color: isPending
                              ? AppColors.warningText
                              : AppColors.successText,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isPending
                              ? 'Menunggu Konfirmasi Manager'
                              : 'Dikonfirmasi · Periode Selesai',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isPending
                                ? AppColors.warningText
                                : AppColors.successText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3-Step Visual Stepper
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softGreenBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      children: [
                        const _StepperItem(
                          step: '✓',
                          label: '1. Pengajuan dikirim oleh Pegawai',
                          done: true,
                        ),
                        const SizedBox(height: 8),
                        _StepperItem(
                          step: isPending ? '2' : '✓',
                          label: '2. Menunggu Konfirmasi Manager',
                          done: !isPending,
                          active: isPending,
                        ),
                        const SizedBox(height: 8),
                        _StepperItem(
                          step: isPending ? '3' : '✓',
                          label: '3. Periode Resmi Berakhir',
                          done: !isPending,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.softGreenBackground,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: AppColors.borderSoft),
                          ),
                          child: _HarvestStat(
                            label: 'Estimasi Panen',
                            value: '${req.weightKg.toStringAsFixed(0)} kg',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.softGreenBackground,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: AppColors.borderSoft),
                          ),
                          child: _HarvestStat(
                            label: 'Estimasi Jumlah',
                            value: req.fishCount != null
                                ? '${_formatNumber(req.fishCount!)} ekor'
                                : '-',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (req.notes.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Catatan Pengajuan: ',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextSpan(text: req.notes),
                        ],
                      ),
                    ),
                  ],
                  const Divider(height: 20, color: Color(0xFFF1F5F2)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          isPending
                              ? 'Periode masih aktif hingga disetujui.'
                              : 'Disetujui oleh ${req.confirmedBy ?? 'Manager'}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isPending
                                ? AppColors.warningText
                                : AppColors.successText,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            LeleQuPageRoute<void>(
                              builder: (_) => EmployeePondDetailPage(
                                pondId: req.pondId,
                                currentUser: widget.currentUser,
                                controller: widget.controller,
                                onOpenMonitoringForPond:
                                    widget.onOpenMonitoringForPond,
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          'Buka Kolam',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDarkGreen,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _HarvestStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _HarvestStat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StepperItem extends StatelessWidget {
  final String step;
  final String label;
  final bool done;
  final bool active;

  const _StepperItem({
    required this.step,
    required this.label,
    this.done = false,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color circleBg = done
        ? AppColors.accentGreen
        : active
            ? AppColors.warningAccent
            : const Color(0xFFE5E7EB);
    final Color circleFg =
        (done || active) ? AppColors.white : AppColors.textSecondary;
    final Color textColor = done
        ? AppColors.primaryDarkGreen
        : active
            ? AppColors.warningText
            : AppColors.textSecondary;

    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: circleBg, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            step,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: circleFg,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: (done || active) ? FontWeight.w700 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}
