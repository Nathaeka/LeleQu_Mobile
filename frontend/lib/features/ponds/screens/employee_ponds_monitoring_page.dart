import 'package:flutter/material.dart';
import 'package:lelequ/features/ponds/controllers/pond_state.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/monitoring/models/monitoring_record_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';
import 'package:lelequ/features/ponds/screens/employee_add_pond_page.dart';
import 'package:lelequ/features/ponds/screens/employee_pond_detail_page.dart';

class EmployeePondsMonitoringPage extends StatefulWidget {
  final UserModel currentUser;
  final PondMonitoringController controller;
  final int initialTabIndex;
  final String? initialPondId;
  final VoidCallback? onOpenHarvestStatus;

  const EmployeePondsMonitoringPage({
    super.key,
    required this.currentUser,
    required this.controller,
    this.initialTabIndex = 0,
    this.initialPondId,
    this.onOpenHarvestStatus,
  });

  @override
  State<EmployeePondsMonitoringPage> createState() =>
      _EmployeePondsMonitoringPageState();
}

class _EmployeePondsMonitoringPageState
    extends State<EmployeePondsMonitoringPage> {
  late int _activeTab; // 0 = Daftar Kolam, 1 = Catat, 2 = Riwayat
  String _searchQuery = '';
  PondOperationalStatus? _statusFilter;
  String? _historyPondFilter;

  // Monitoring form state
  final _formKey = GlobalKey<FormState>();
  String? _selectedPondId;
  String _waterStatus = 'Baik'; // Baik | Buruk
  String _fishHealth = 'Sehat'; // Sehat | Kurang Sehat | Banyak Ikan Sakit
  bool _feedGiven = true;
  late TextEditingController _phController;
  late TextEditingController _tempController;
  late TextEditingController _waterNoteController;
  late TextEditingController _healthNoteController;
  late TextEditingController _feedKgController;
  late TextEditingController _feedTimeController;
  late TextEditingController _feedNoteController;
  late TextEditingController _deathsController;
  late TextEditingController _deathNoteController;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex.clamp(0, 2);
    _phController = TextEditingController(text: '7.2');
    _tempController = TextEditingController(text: '28.0');
    _waterNoteController = TextEditingController();
    _healthNoteController = TextEditingController();
    _feedKgController = TextEditingController(text: '4.5');
    _feedTimeController = TextEditingController(text: '08:00');
    _feedNoteController = TextEditingController();
    _deathsController = TextEditingController(text: '0');
    _deathNoteController = TextEditingController();

    _initSelectedPond(widget.initialPondId);
  }

  @override
  void didUpdateWidget(covariant EmployeePondsMonitoringPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTabIndex != oldWidget.initialTabIndex) {
      _activeTab = widget.initialTabIndex.clamp(0, 2);
    }
    if (widget.initialPondId != null &&
        widget.initialPondId != oldWidget.initialPondId) {
      _initSelectedPond(widget.initialPondId);
    }
  }

  void _initSelectedPond(String? preferredPondId) {
    final ponds = widget.controller.visiblePondsFor(widget.currentUser);
    if (ponds.isEmpty) return;

    Pond? picked;
    if (preferredPondId != null) {
      for (final p in ponds) {
        if (p.id == preferredPondId) {
          picked = p;
          break;
        }
      }
    }
    picked ??= ponds.firstWhere(
      (p) =>
          widget.controller.activePeriodForPond(p.id)?.status.isStocked ??
          false,
      orElse: () => ponds.first,
    );
    _selectedPondId = picked.id;
    _phController.text = picked.waterPh.toStringAsFixed(1);
    _tempController.text = picked.waterTempC.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _phController.dispose();
    _tempController.dispose();
    _waterNoteController.dispose();
    _healthNoteController.dispose();
    _feedKgController.dispose();
    _feedTimeController.dispose();
    _feedNoteController.dispose();
    _deathsController.dispose();
    _deathNoteController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatDateTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${_formatDate(dt)} · $h:$m WIB';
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

  void _openFormForPond(Pond pond) {
    setState(() {
      _selectedPondId = pond.id;
      _phController.text = pond.waterPh.toStringAsFixed(1);
      _tempController.text = pond.waterTempC.toStringAsFixed(1);
      _activeTab = 1;
    });
  }

  void _resetForm() {
    setState(() {
      _waterStatus = 'Baik';
      _fishHealth = 'Sehat';
      _feedGiven = true;
      _waterNoteController.clear();
      _healthNoteController.clear();
      _feedKgController.text = '4.5';
      _feedTimeController.text = '08:00';
      _feedNoteController.clear();
      _deathsController.text = '0';
      _deathNoteController.clear();
    });
  }

  void _submitMonitoring() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedPondId == null) return;

    final pond = widget.controller.findPondById(_selectedPondId!);
    if (pond == null) return;
    final activePeriod = widget.controller.activePeriodForPond(pond.id);
    if (activePeriod == null || !activePeriod.status.isStocked) {
      showLeleQuToast(
        context,
        'Kolam ini belum memiliki periode aktif berisi ikan untuk dimonitoring.',
        isError: true,
      );
      return;
    }

    final ph = double.tryParse(_phController.text.replaceAll(',', '.')) ??
        pond.waterPh;
    final temp = double.tryParse(_tempController.text.replaceAll(',', '.')) ??
        pond.waterTempC;
    final deaths = int.tryParse(_deathsController.text.trim()) ?? 0;
    final feedKg = _feedGiven
        ? double.tryParse(_feedKgController.text.replaceAll(',', '.'))
        : null;

    final PondStatus resultStatus;
    if (_fishHealth == 'Banyak Ikan Sakit') {
      resultStatus = PondStatus.critical;
    } else if (_waterStatus == 'Buruk' || _fishHealth == 'Kurang Sehat') {
      resultStatus = PondStatus.attention;
    } else {
      resultStatus = PondStatus.normal;
    }

    final combinedNotes = <String>[
      if (_waterNoteController.text.trim().isNotEmpty)
        'Air: ${_waterNoteController.text.trim()}',
      if (_healthNoteController.text.trim().isNotEmpty)
        'Ikan: ${_healthNoteController.text.trim()}',
      if (_feedGiven && _feedNoteController.text.trim().isNotEmpty)
        'Pakan: ${_feedNoteController.text.trim()}',
      if (_deathNoteController.text.trim().isNotEmpty)
        'Kematian: ${_deathNoteController.text.trim()}',
    ].join(' | ');

    final record = MonitoringRecord(
      id: 'mon-${DateTime.now().millisecondsSinceEpoch}',
      pondId: pond.id,
      pondName: pond.name,
      periodId: activePeriod.id,
      periodNumber: activePeriod.periodNumber,
      recordedAt: DateTime.now(),
      officerName: widget.currentUser.fullName,
      waterTempC: temp,
      waterPh: ph,
      waterCondition: _waterStatus == 'Baik' ? 'Baik (Jernih)' : 'Buruk (Keruh)',
      waterCleanliness: _waterStatus == 'Baik' ? 'Bersih' : 'Perlu Pengurasan',
      fishActivity: _fishHealth,
      fishAppetite: _fishHealth == 'Sehat'
          ? 'Baik'
          : _fishHealth == 'Kurang Sehat'
              ? 'Menurun'
              : 'Sangat Rendah',
      feedResponse: _feedGiven ? 'Sudah Diberi Pakan' : 'Belum Diberi Pakan',
      physicalCondition: _fishHealth,
      symptoms: _healthNoteController.text.trim().isEmpty
          ? 'Tidak ada gejala khusus'
          : _healthNoteController.text.trim(),
      suspectedIssue: _deathNoteController.text.trim().isEmpty
          ? 'Tidak ada'
          : _deathNoteController.text.trim(),
      mortalityCount: deaths < 0 ? 0 : deaths,
      resultStatus: resultStatus,
      notes: combinedNotes.isEmpty
          ? 'Kondisi air $_waterStatus, kesehatan ikan $_fishHealth.'
          : combinedNotes,
      feedGiven: _feedGiven,
      feedAmountKg: feedKg,
      feedTimeLabel: _feedGiven ? _feedTimeController.text.trim() : null,
    );

    final err =
        widget.controller.addMonitoringRecord(widget.currentUser, record);
    if (err != null) {
      showLeleQuToast(context, err, isError: true);
      return;
    }

    _resetForm();
    setState(() {
      _historyPondFilter = pond.id;
      _activeTab = 2;
    });
    showLeleQuToast(
      context,
      'Monitoring ${pond.name} berhasil disimpan ke riwayat.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ponds = widget.controller.visiblePondsFor(widget.currentUser);
        final logs = widget.controller.visibleLogsFor(widget.currentUser);

        return Column(
          children: [
            // Unified Sticky Header + 3-tab Segmented Switcher
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kolam & Monitoring',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${ponds.length} kolam tugas · pencatatan lapangan',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      LeleQuButton(
                        onTap: () async {
                          final added = await Navigator.of(context).push<bool>(
                            LeleQuPageRoute<bool>(
                              builder: (_) => EmployeeAddPondPage(
                                currentUser: widget.currentUser,
                                controller: widget.controller,
                              ),
                            ),
                          );
                          if (added == true && mounted) {
                            setState(() {
                              _activeTab = 0;
                              _statusFilter = null;
                              _searchQuery = '';
                            });
                          }
                        },
                        backgroundColor: AppColors.primaryDarkGreen,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        borderRadius: 11,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LeleQuIcon(
                              LeleQuIconType.plus,
                              size: 14,
                              color: AppColors.white,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Tambah Kolam',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LeleQuSegmentedTabs(
                    labels: [
                      'Daftar Kolam',
                      'Catat',
                      'Riwayat (${logs.length})',
                    ],
                    activeIndex: _activeTab,
                    onChanged: (i) => setState(() => _activeTab = i),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderSoft),

            // Active Sub-tab Body with smooth AnimatedSwitcher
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
                  key: ValueKey('pond-tab-$_activeTab'),
                  child: _activeTab == 0
                      ? _buildPondsListTab(ponds)
                      : _activeTab == 1
                          ? _buildMonitoringFormTab(ponds)
                          : _buildMonitoringHistoryTab(ponds, logs),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPondsListTab(List<Pond> ponds) {
    final pendingHarvests =
        widget.controller.pendingHarvestsFor(widget.currentUser);
    final q = _searchQuery.trim().toLowerCase();
    final filtered = ponds.where((p) {
      final matchStatus =
          _statusFilter == null || p.operationalStatus == _statusFilter;
      final matchQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.code.toLowerCase().contains(q);
      return matchStatus && matchQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        // Search bar
        TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: 'Cari nama atau kode kolam (mis. A1)...',
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            prefixIcon: const Padding(
              padding: EdgeInsets.all(13),
              child: LeleQuIcon(
                LeleQuIconType.search,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.borderSoft),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Filter Chips Status Operasional
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterPill(
                label: 'Semua (${ponds.length})',
                selected: _statusFilter == null,
                onTap: () => setState(() => _statusFilter = null),
              ),
              const SizedBox(width: 8),
              ...PondOperationalStatus.values.map((st) {
                final count =
                    ponds.where((p) => p.operationalStatus == st).length;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterPill(
                    label: '${st.label} ($count)',
                    selected: _statusFilter == st,
                    onTap: () => setState(() => _statusFilter = st),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.mintSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.water_outlined,
                    color: AppColors.primaryDarkGreen,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tidak Ada Kolam Ditemukan',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ubah kata kunci pencarian atau pilih filter status operasional lain.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: () => setState(() {
                    _searchQuery = '';
                    _statusFilter = null;
                  }),
                  child: const Text('Reset Filter'),
                ),
              ],
            ),
          )
        else
          ...filtered.map((pond) {
            final period = widget.controller.activePeriodForPond(pond.id);
            final isNormal = pond.status == PondStatus.normal;
            final isCritical = pond.status == PondStatus.critical;
            final hasPending = pendingHarvests.any(
              (h) =>
                  h.pondId == pond.id &&
                  h.confirmationStatus ==
                      HarvestConfirmationStatus.pendingConfirmation,
            );

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isNormal
                      ? AppColors.borderSoft
                      : AppColors.warningBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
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
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.softGreenBackground,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: AppColors.borderSoft,
                                    ),
                                  ),
                                  child: Text(
                                    pond.code,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              period?.startDate != null
                                  ? 'Mulai periode: ${_formatDate(period!.startDate)} (Hari ke-${period.cultureDays})'
                                  : 'Belum ada periode budidaya aktif',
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
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: pond.operationalStatus ==
                                  PondOperationalStatus.aktif
                              ? AppColors.mintSurface
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          pond.operationalStatus.label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: pond.operationalStatus ==
                                    PondOperationalStatus.aktif
                                ? AppColors.primaryDarkGreen
                                : const Color(0xFF1D4ED8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Est. Populasi Ikan',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                period != null
                                    ? '${_formatNumber(period.estimatedFishCount)} ekor'
                                    : '0 ekor',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDarkGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Kondisi Terakhir',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isNormal
                                    ? AppColors.successBackground
                                    : isCritical
                                        ? AppColors.errorBackground
                                        : AppColors.warningBackground,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                pond.status.label,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isNormal
                                      ? AppColors.successText
                                      : isCritical
                                          ? AppColors.errorText
                                          : AppColors.warningText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (hasPending) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.warningBorder),
                      ),
                      child: const Row(
                        children: [
                          LeleQuIcon(
                            LeleQuIconType.clock,
                            size: 14,
                            color: AppColors.warningText,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Pengajuan panen penuh menunggu konfirmasi Manager',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.warningText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: LeleQuButton(
                          onTap: () => _openFormForPond(pond),
                          backgroundColor: AppColors.softGreenBackground,
                          borderColor: const Color(0xFFDCE6DF),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: const Center(
                            child: Text(
                              '+ Monitoring',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDarkGreen,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LeleQuButton(
                          onTap: () {
                            Navigator.of(context).push(
                              LeleQuPageRoute<void>(
                                builder: (_) => EmployeePondDetailPage(
                                  pondId: pond.id,
                                  currentUser: widget.currentUser,
                                  controller: widget.controller,
                                  onOpenMonitoringForPond: (id) {
                                    final target =
                                        widget.controller.findPondById(id);
                                    if (target != null) {
                                      _openFormForPond(target);
                                    }
                                  },
                                  onOpenHarvestStatus:
                                      widget.onOpenHarvestStatus,
                                ),
                              ),
                            );
                          },
                          backgroundColor: AppColors.primaryDarkGreen,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: const Center(
                            child: Text(
                              'Detail Kolam',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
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

  Widget _buildMonitoringFormTab(List<Pond> ponds) {
    if (_selectedPondId == null && ponds.isNotEmpty) {
      _initSelectedPond(null);
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // 1. Pilih Kolam
          _FormSectionCard(
            title: '1. Pilih Kolam yang Dimonitoring',
            icon: LeleQuIconType.pond,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                mainAxisExtent: 64,
              ),
              itemCount: ponds.length,
              itemBuilder: (context, index) {
                final pond = ponds[index];
                final period = widget.controller.activePeriodForPond(pond.id);
                final selected = pond.id == _selectedPondId;
                final stocked = period?.status.isStocked ?? false;

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      _selectedPondId = pond.id;
                      _phController.text = pond.waterPh.toStringAsFixed(1);
                      _tempController.text = pond.waterTempC.toStringAsFixed(1);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFEAFBF0)
                          : AppColors.softGreenBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryDarkGreen
                            : AppColors.borderSoft,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              pond.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: pond.status == PondStatus.normal
                                    ? AppColors.accentGreen
                                    : AppColors.warningAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stocked
                              ? 'Est. ${_formatNumber(period!.estimatedFishCount)} ekor'
                              : pond.operationalStatus.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // A. Kondisi Air
          _FormSectionCard(
            title: 'A. Kondisi Air',
            icon: LeleQuIconType.droplet,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Baik',
                        selected: _waterStatus == 'Baik',
                        activeBg: AppColors.successBackground,
                        activeBorder: AppColors.accentGreen,
                        activeFg: AppColors.primaryDarkGreen,
                        onTap: () => setState(() => _waterStatus = 'Baik'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Buruk',
                        selected: _waterStatus == 'Buruk',
                        activeBg: AppColors.errorBackground,
                        activeBorder: AppColors.errorText,
                        activeFg: AppColors.errorText,
                        onTap: () => setState(() => _waterStatus = 'Buruk'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _phController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'pH Air (opsional)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _tempController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Suhu °C (opsional)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _waterNoteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Kondisi Air (opsional)',
                    hintText: 'Contoh: Air jernih kehijauan, bau normal',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // B. Kesehatan Ikan
          _FormSectionCard(
            title: 'B. Kesehatan Ikan',
            icon: LeleQuIconType.heart,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Sehat',
                        selected: _fishHealth == 'Sehat',
                        activeBg: AppColors.successBackground,
                        activeBorder: AppColors.accentGreen,
                        activeFg: AppColors.primaryDarkGreen,
                        onTap: () => setState(() => _fishHealth = 'Sehat'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Kurang Sehat',
                        selected: _fishHealth == 'Kurang Sehat',
                        activeBg: AppColors.warningBackground,
                        activeBorder: AppColors.warningAccent,
                        activeFg: AppColors.warningText,
                        onTap: () =>
                            setState(() => _fishHealth = 'Kurang Sehat'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Banyak Sakit',
                        selected: _fishHealth == 'Banyak Ikan Sakit',
                        activeBg: AppColors.errorBackground,
                        activeBorder: AppColors.errorText,
                        activeFg: AppColors.errorText,
                        onTap: () =>
                            setState(() => _fishHealth = 'Banyak Ikan Sakit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _healthNoteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Gejala / Kondisi Ikan (opsional)',
                    hintText: 'Contoh: Ikan aktif merata, respon makan bagus',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // C. Pemberian Pakan
          _FormSectionCard(
            title: 'C. Pemberian Pakan',
            icon: LeleQuIconType.feed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Apakah sudah diberikan pakan?',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Sudah Diberikan',
                        selected: _feedGiven,
                        activeBg: AppColors.successBackground,
                        activeBorder: AppColors.accentGreen,
                        activeFg: AppColors.primaryDarkGreen,
                        onTap: () => setState(() => _feedGiven = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ChoiceButton(
                        label: 'Belum Diberikan',
                        selected: !_feedGiven,
                        activeBg: const Color(0xFFF3F4F6),
                        activeBorder: AppColors.textSecondary,
                        activeFg: AppColors.textPrimary,
                        onTap: () => setState(() => _feedGiven = false),
                      ),
                    ),
                  ],
                ),
                if (_feedGiven) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _feedKgController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Pakan (kg)',
                          ),
                          validator: (v) {
                            if (!_feedGiven) return null;
                            final parsed =
                                double.tryParse((v ?? '').replaceAll(',', '.'));
                            if (parsed == null || parsed <= 0) {
                              return 'Isi > 0';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _feedTimeController,
                          decoration: const InputDecoration(
                            labelText: 'Waktu Pakan',
                            hintText: '08:00',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                TextFormField(
                  controller: _feedNoteController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Pakan (opsional)',
                    hintText: 'Contoh: Pelet 3mm habis merata',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // D. Kematian Ikan Terdeteksi (dengan disclaimer wajib)
          _FormSectionCard(
            title: 'D. Kematian Ikan Terdeteksi',
            icon: LeleQuIconType.alert,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppColors.warningBackground,
                    borderRadius: BorderRadius.circular(12),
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
                          'Catatan Penting: Jumlah kematian yang dicatat adalah jumlah ikan mati yang berhasil dideteksi petugas, bukan kematian aktual yang pasti (sebagian bisa tenggelam atau kanibalisme). Angka ini tidak menunjukkan populasi aktual pasti.',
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
                const SizedBox(height: 10),
                TextFormField(
                  controller: _deathsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Ikan Mati Terdeteksi (ekor)',
                  ),
                  validator: (v) {
                    final parsed = int.tryParse((v ?? '').trim());
                    if (parsed == null || parsed < 0) return 'Angka >= 0';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _deathNoteController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Penyebab Kematian (opsional)',
                    hintText: 'Contoh: Perubahan suhu malam hari',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: LeleQuButton(
                  onTap: () {
                    _resetForm();
                    setState(() => _activeTab = 0);
                  },
                  backgroundColor: AppColors.white,
                  borderColor: const Color(0xFFDCE6DF),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: const Center(
                    child: Text(
                      'Batalkan',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LeleQuButton(
                  onTap: _submitMonitoring,
                  backgroundColor: AppColors.primaryDarkGreen,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: const Center(
                    child: Text(
                      'Simpan Monitoring',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonitoringHistoryTab(
    List<Pond> ponds,
    List<MonitoringRecord> allLogs,
  ) {
    final logs = _historyPondFilter == null
        ? allLogs
        : allLogs.where((l) => l.pondId == _historyPondFilter).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterPill(
                label: 'Semua Kolam',
                selected: _historyPondFilter == null,
                onTap: () => setState(() => _historyPondFilter = null),
              ),
              const SizedBox(width: 8),
              ...ponds.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterPill(
                    label: p.name,
                    selected: _historyPondFilter == p.id,
                    onTap: () => setState(() => _historyPondFilter = p.id),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (logs.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.mintSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.assignment_outlined,
                    color: AppColors.primaryDarkGreen,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Belum Ada Riwayat Monitoring',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Belum ditemukan catatan monitoring untuk filter kolam ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => setState(() => _activeTab = 1),
                  child: const Text('+ Buat Monitoring'),
                ),
              ],
            ),
          )
        else
          ...logs.map((log) {
            final isNormal = log.resultStatus == PondStatus.normal;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mintSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          log.pondName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDarkGreen,
                          ),
                        ),
                      ),
                      Text(
                        _formatDateTime(log.recordedAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Petugas: ${log.officerName}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _HistoryInfoBox(
                          label: 'Kondisi Air',
                          value:
                              '${log.waterCondition}\npH ${log.waterPh.toStringAsFixed(1)} · ${log.waterTempC.toStringAsFixed(1)}°C',
                          valueColor: isNormal
                              ? AppColors.successText
                              : AppColors.warningText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HistoryInfoBox(
                          label: 'Kesehatan Ikan',
                          value: log.fishActivity,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _HistoryInfoBox(
                          label: 'Pemberian Pakan',
                          value: log.feedGiven == true &&
                                  log.feedAmountKg != null
                              ? '${log.feedAmountKg!.toStringAsFixed(1)} kg (${log.feedTimeLabel ?? '-'})'
                              : log.feedResponse,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HistoryInfoBox(
                          label: 'Mati Terdeteksi',
                          value: '${log.mortalityCount} ekor (terdeteksi)',
                          valueColor: log.mortalityCount > 0
                              ? AppColors.warningText
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (log.notes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      log.notes,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LeleQuTapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDarkGreen : AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primaryDarkGreen : AppColors.borderSoft,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  final String title;
  final LeleQuIconType icon;
  final Widget child;

  const _FormSectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LeleQuIcon(icon, size: 17, color: AppColors.primaryDarkGreen),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDarkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeBg;
  final Color activeBorder;
  final Color activeFg;
  final VoidCallback onTap;

  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.activeBorder,
    required this.activeFg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LeleQuTapScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? activeBg : AppColors.softGreenBackground,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? activeBorder : AppColors.borderSoft,
            width: selected ? 1.4 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? activeFg : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _HistoryInfoBox extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _HistoryInfoBox({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.softGreenBackground,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
