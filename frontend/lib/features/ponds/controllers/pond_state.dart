import 'package:flutter/foundation.dart';
import 'package:lelequ/data/datasources/dummy_ponds.dart';
import 'package:lelequ/features/more/models/business_models.dart';
import 'package:lelequ/features/ponds/models/cultivation_period_model.dart';
import 'package:lelequ/features/harvest/models/harvest_record_model.dart';
import 'package:lelequ/features/monitoring/models/monitoring_record_model.dart';
import 'package:lelequ/features/ponds/models/period_start_request_model.dart';
import 'package:lelequ/features/ponds/models/pond_model.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/services/harvests_api_service.dart';
import 'package:lelequ/services/monitoring_api_service.dart';
import 'package:lelequ/services/ponds_api_service.dart';

class StockSyncMovement {
  final String id;
  final String? harvestId;
  final String? periodId;
  final String pondId;
  final String pondName;
  final StockDirection direction;
  final String reason;
  final double weightKg;
  final int? fishCount;
  final String note;
  final DateTime recordedAt;
  final String recordedBy;

  const StockSyncMovement({
    required this.id,
    this.harvestId,
    this.periodId,
    required this.pondId,
    required this.pondName,
    this.direction = StockDirection.keluar,
    this.reason = 'Panen',
    required this.weightKg,
    this.fishCount,
    this.note = '',
    required this.recordedAt,
    required this.recordedBy,
  });
}

class PeriodActivityLog {
  final String id;
  final String pondId;
  final String periodId;
  final DateTime timestamp;
  final String actorName;
  final String title;
  final String detail;

  const PeriodActivityLog({
    required this.id,
    required this.pondId,
    required this.periodId,
    required this.timestamp,
    required this.actorName,
    required this.title,
    required this.detail,
  });
}

class PondMonitoringController extends ChangeNotifier {
  final List<Pond> _ponds = List.of(initialDummyPonds);
  final List<CultivationPeriod> _periods = List.of(initialDummyPeriods);
  final List<HarvestRecord> _harvests = List.of(initialDummyHarvests);
  final List<PeriodStartRequest> _periodRequests =
      List.of(initialDummyPeriodRequests);
  final List<MonitoringRecord> _logs = List.of(initialDummyMonitoringLogs);

  final List<StockBatch> _stockBatches = [
    StockBatch(
      id: 'stk-a1',
      pondId: 'pond-a1',
      pondName: 'Kolam A1',
      category: StockCategory.konsumsi,
      sizeGrade: 'Isi 8–9 ekor/kg',
      quantityEkor: 2500,
      weightKg: 265,
      updatedAt: DateTime(2026, 12, 15, 7, 30),
    ),
    StockBatch(
      id: 'stk-a2',
      pondId: 'pond-a2',
      pondName: 'Kolam A2',
      category: StockCategory.konsumsi,
      sizeGrade: 'Pembesaran (10–11 ekor/kg)',
      quantityEkor: 2300,
      weightKg: 240,
      updatedAt: DateTime(2026, 12, 15, 8, 10),
    ),
    StockBatch(
      id: 'stk-b1',
      pondId: 'pond-b1',
      pondName: 'Kolam B1',
      category: StockCategory.konsumsi,
      sizeGrade: 'Siap Panen (8–9 ekor/kg)',
      quantityEkor: 3000,
      weightKg: 340,
      updatedAt: DateTime(2026, 12, 14, 17, 0),
    ),
  ];

  final List<StockSyncMovement> _stockMovements = initialDummyHarvests
      .where(
        (h) =>
            h.confirmationStatus == HarvestConfirmationStatus.confirmed &&
            h.stockMovementId != null,
      )
      .map(
        (h) => StockSyncMovement(
          id: h.stockMovementId!,
          harvestId: h.id,
          periodId: h.periodId,
          pondId: h.pondId,
          pondName: h.pondName,
          direction: StockDirection.keluar,
          reason: h.harvestType.label,
          weightKg: h.weightKg,
          fishCount: h.fishCount,
          note: h.notes,
          recordedAt: h.confirmedAt ?? h.harvestDate,
          recordedBy: h.confirmedBy ?? h.officerName,
        ),
      )
      .toList();

  final List<CustomerOrder> _orders = [
    CustomerOrder(
      id: 'ord-1',
      orderNumber: 'ORD-2611-07',
      customerName: 'RM Sumber Rejeki',
      customerPhone: '0812-3401-9921',
      customerAddress: 'Jl. Raya Margonda No. 88, Depok',
      pondId: 'pond-a',
      pondName: 'Kolam A',
      sizeGrade: 'Isi 8–9 ekor/kg',
      weightKg: 150,
      pricePerKg: 23500,
      totalAmount: 3525000,
      status: OrderStatus.siapKirim,
      orderDate: DateTime(2026, 11, 15, 10, 15),
      deliveryDate: DateTime(2026, 11, 16, 13, 0),
      paymentMethod: 'Transfer Bank',
      notes: 'Dikirim dalam kondisi hidup.',
    ),
    CustomerOrder(
      id: 'ord-2',
      orderNumber: 'ORD-2611-06',
      customerName: 'Pasar Induk Kramat Jati — Lapak Pak Hasan',
      customerPhone: '0813-9820-1123',
      customerAddress: 'Blok C Los Ikan Segar No. 14, Jakarta Timur',
      pondId: 'pond-a',
      pondName: 'Kolam A',
      sizeGrade: 'Isi 8–9 ekor/kg',
      weightKg: 180,
      pricePerKg: 22500,
      totalAmount: 4050000,
      status: OrderStatus.diproses,
      orderDate: DateTime(2026, 11, 15, 16, 40),
      deliveryDate: DateTime(2026, 11, 17, 4, 30),
      paymentMethod: 'Transfer Bank',
      notes: 'Sortir ukuran seragam sebelum kirim.',
    ),
    CustomerOrder(
      id: 'ord-3',
      orderNumber: 'ORD-2611-05',
      customerName: 'Katering Berkah Nusantara',
      customerPhone: '0856-7712-3044',
      customerAddress: 'Kawasan Industri Cibitung Blok F2, Bekasi',
      pondId: 'pond-a',
      pondName: 'Kolam A',
      sizeGrade: 'Isi 8–9 ekor/kg',
      weightKg: 90,
      pricePerKg: 24000,
      totalAmount: 2160000,
      status: OrderStatus.menunggu,
      orderDate: DateTime(2026, 11, 16, 8, 5),
      deliveryDate: DateTime(2026, 11, 17, 9, 0),
      paymentMethod: 'QRIS',
      notes: 'Siap olah jika memungkinkan.',
    ),
    CustomerOrder(
      id: 'ord-4',
      orderNumber: 'ORD-2611-04',
      customerName: 'Warung Pecel Lele Mbak Yuni',
      customerPhone: '0812-9012-7741',
      customerAddress: 'Jl. Jatiasih Raya No. 21, Bekasi',
      pondId: 'pond-a',
      pondName: 'Kolam A',
      sizeGrade: 'Isi 8–9 ekor/kg',
      weightKg: 85,
      pricePerKg: 23500,
      totalAmount: 1997500,
      status: OrderStatus.selesai,
      orderDate: DateTime(2026, 11, 9, 9, 30),
      deliveryDate: DateTime(2026, 11, 10, 14, 20),
      paymentMethod: 'Tunai',
      notes: 'Pembayaran lunas saat serah terima.',
    ),
  ];

  final List<RevenueEntry> _revenueEntries = [
    RevenueEntry(
      id: 'rev-1',
      date: DateTime(2026, 11, 10, 14, 20),
      orderNumber: 'ORD-2611-04',
      customerName: 'Warung Pecel Lele Mbak Yuni',
      weightKg: 85,
      amount: 1997500,
      paymentMethod: 'Tunai',
      notes: 'Panen Kolam A (85 kg)',
    ),
    RevenueEntry(
      id: 'rev-2',
      date: DateTime(2026, 11, 3, 13, 45),
      orderNumber: 'ORD-2611-01',
      customerName: 'CV Pangan Sejahtera',
      weightKg: 310,
      amount: 6975000,
      paymentMethod: 'Transfer Bank',
      notes: 'Kontrak pasokan awal bulan (310 kg)',
    ),
  ];

  final List<MonthlyRevenueItem> historicalMonthlyRevenue = const [
    MonthlyRevenueItem(monthLabel: 'Jun', revenue: 18450000, weightKg: 810),
    MonthlyRevenueItem(monthLabel: 'Jul', revenue: 21200000, weightKg: 930),
    MonthlyRevenueItem(monthLabel: 'Agu', revenue: 19800000, weightKg: 865),
    MonthlyRevenueItem(monthLabel: 'Sep', revenue: 24600000, weightKg: 1060),
    MonthlyRevenueItem(monthLabel: 'Okt', revenue: 26350000, weightKg: 1140),
  ];

  final List<AppActivityEntry> _globalActivities = [
    AppActivityEntry(
      id: 'gact-1',
      timestamp: DateTime(2026, 11, 16, 8, 5),
      actorName: 'Hendra Wijaya',
      actorRole: UserRole.manager,
      category: 'Pesanan',
      title: 'Pesanan baru dicatat',
      detail: 'ORD-2611-05 dari Katering Berkah Nusantara (90 kg) dari Kolam A.',
      pondId: 'pond-a',
    ),
    AppActivityEntry(
      id: 'gact-2',
      timestamp: DateTime(2026, 11, 16, 7, 20),
      actorName: 'Sari Dewi',
      actorRole: UserRole.employee,
      category: 'Monitoring',
      title: 'Peringatan kondisi kolam kritis',
      detail: 'Kolam C (Periode 1) mencatat pH 8.5, air keruh pekat, mortalitas 14 ekor.',
      pondId: 'pond-c',
    ),
    AppActivityEntry(
      id: 'gact-3',
      timestamp: DateTime(2026, 11, 16, 7, 5),
      actorName: 'Budi Santoso',
      actorRole: UserRole.employee,
      category: 'Monitoring',
      title: 'Pemeriksaan pagi Kolam B',
      detail: 'pH 6.4, ditambahkan probiotik 250 ml dan ganti air sebagian.',
      pondId: 'pond-b',
    ),
    AppActivityEntry(
      id: 'gact-4',
      timestamp: DateTime(2026, 11, 10, 14, 20),
      actorName: 'Hendra Wijaya',
      actorRole: UserRole.manager,
      category: 'Stok',
      title: 'Panen sebagian Kolam A',
      detail: '85 kg panen parsial disinkronkan ke stok & pengiriman ORD-2611-04.',
      pondId: 'pond-a',
    ),
  ];

  final List<ManagedEmployee> _employees = [
    const ManagedEmployee(
      id: 'usr-manager-1',
      username: 'manager',
      fullName: 'Hendra Wijaya',
      jobTitle: 'Manager Operasional Tambak',
      role: UserRole.manager,
      phone: '0811-2200-8811',
      active: true,
      assignedPondNames: ['Kolam A1', 'Kolam A2', 'Kolam B1', 'Kolam B2', 'Kolam C1'],
    ),
    const ManagedEmployee(
      id: 'EMP-2024-014',
      username: 'pegawai',
      fullName: 'Budi Santoso',
      jobTitle: 'Operator Budidaya Lapangan',
      role: UserRole.employee,
      phone: '+62 812-3456-7890',
      active: true,
      assignedPondNames: ['Kolam A1', 'Kolam A2', 'Kolam B1', 'Kolam B2'],
    ),
    const ManagedEmployee(
      id: 'usr-employee-2',
      username: 'sari',
      fullName: 'Sari Dewi',
      jobTitle: 'Teknisi Kualitas Air & Karantina',
      role: UserRole.employee,
      phone: '0857-1122-9903',
      active: true,
      assignedPondNames: ['Kolam C1'],
    ),
  ];

  final List<PeriodActivityLog> _activities = [];
  final Map<String, Set<String>> _dynamicAssignedPondIds = {};

  List<Pond> get allPonds => List.unmodifiable(_ponds);
  List<StockBatch> get stockBatches => List.unmodifiable(_stockBatches);
  List<StockSyncMovement> get stockMovements =>
      List.unmodifiable(_stockMovements);
  List<CustomerOrder> get orders => List.unmodifiable(_orders);
  List<RevenueEntry> get revenueEntries => List.unmodifiable(_revenueEntries);
  List<AppActivityEntry> get globalActivities =>
      List.unmodifiable(_globalActivities);
  List<ManagedEmployee> get employees => List.unmodifiable(_employees);

  int get activePeriodCount =>
      _periods.where((p) => p.status.isActiveCycle).length;
  int get normalPondCount =>
      _ponds.where((p) => p.status == PondStatus.normal).length;
  int get totalStockFish =>
      _stockBatches.fold<int>(0, (sum, b) => sum + b.quantityEkor);
  double get totalStockWeightKg =>
      _stockBatches.fold<double>(0, (sum, b) => sum + b.weightKg);
  int get activeOrdersCount =>
      _orders.where((o) => o.status.isActive).length;
  double get activeOrdersWeightKg =>
      _orders.where((o) => o.status.isActive).fold<double>(0, (s, o) => s + o.weightKg);
  int get monthlyRevenueTotal =>
      _revenueEntries.fold<int>(0, (sum, r) => sum + r.amount);

  List<Pond> visiblePondsFor(UserModel user) {
    if (user.role == UserRole.manager) {
      return List.unmodifiable(_ponds);
    }
    final dynamicIds = _dynamicAssignedPondIds[user.id] ?? const <String>{};
    return List.unmodifiable(
      _ponds.where(
        (pond) =>
            user.assignedPondNames.contains(pond.name) ||
            dynamicIds.contains(pond.id),
      ),
    );
  }

  Pond? findPondById(String pondId) {
    for (final pond in _ponds) {
      if (pond.id == pondId) return pond;
    }
    return null;
  }

  CultivationPeriod? findPeriodById(String periodId) {
    for (final p in _periods) {
      if (p.id == periodId) return p;
    }
    return null;
  }

  CultivationPeriod? activePeriodForPond(String pondId) {
    for (final p in _periods) {
      if (p.pondId == pondId && p.status.isActiveCycle) {
        return p;
      }
    }
    return null;
  }

  List<CultivationPeriod> periodsForPond(String pondId) {
    final list = _periods.where((p) => p.pondId == pondId).toList()
      ..sort((a, b) => b.periodNumber.compareTo(a.periodNumber));
    return list;
  }

  int nextPeriodNumberForPond(String pondId) {
    var maxNum = 0;
    for (final p in _periods) {
      if (p.pondId == pondId && p.periodNumber > maxNum) {
        maxNum = p.periodNumber;
      }
    }
    return maxNum + 1;
  }

  PeriodStartRequest? pendingRequestForPond(String pondId) {
    for (final r in _periodRequests) {
      if (r.pondId == pondId && r.status == PeriodRequestStatus.pending) {
        return r;
      }
    }
    return null;
  }

  List<PeriodStartRequest> pendingRequestsFor(UserModel user) {
    final allowedIds = visiblePondsFor(user).map((p) => p.id).toSet();
    final list = _periodRequests
        .where(
          (r) =>
              r.status == PeriodRequestStatus.pending &&
              allowedIds.contains(r.pondId),
        )
        .toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    return list;
  }

  List<HarvestRecord> harvestsForPeriod(String periodId) {
    final list = _harvests.where((h) => h.periodId == periodId).toList()
      ..sort((a, b) => b.harvestDate.compareTo(a.harvestDate));
    return list;
  }

  List<HarvestRecord> visibleHarvestsFor(UserModel user) {
    final allowedIds = visiblePondsFor(user).map((p) => p.id).toSet();
    final list = _harvests
        .where((h) => allowedIds.contains(h.pondId))
        .toList()
      ..sort((a, b) => b.harvestDate.compareTo(a.harvestDate));
    return list;
  }

  List<HarvestRecord> pendingHarvestsFor(UserModel user) {
    final allowedIds = visiblePondsFor(user).map((p) => p.id).toSet();
    final list = _harvests
        .where(
          (h) =>
              h.confirmationStatus ==
                  HarvestConfirmationStatus.pendingConfirmation &&
              allowedIds.contains(h.pondId),
        )
        .toList()
      ..sort((a, b) => b.harvestDate.compareTo(a.harvestDate));
    return list;
  }

  List<MonitoringRecord> logsForPond(String pondId) {
    final filtered = _logs.where((l) => l.pondId == pondId).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return filtered;
  }

  List<MonitoringRecord> logsForPeriod(String periodId) {
    final filtered = _logs.where((l) => l.periodId == periodId).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return filtered;
  }

  List<MonitoringRecord> visibleLogsFor(UserModel user) {
    final allowedIds = visiblePondsFor(user).map((p) => p.id).toSet();
    final filtered = _logs.where((l) => allowedIds.contains(l.pondId)).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return filtered;
  }

  List<PeriodActivityLog> activitiesForPeriod(String periodId) {
    final list = _activities.where((a) => a.periodId == periodId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  void _addGlobalActivity({
    required UserModel actor,
    required String category,
    required String title,
    required String detail,
    String? pondId,
  }) {
    _globalActivities.insert(
      0,
      AppActivityEntry(
        id: 'gact-${DateTime.now().microsecondsSinceEpoch}',
        timestamp: DateTime.now(),
        actorName: actor.fullName,
        actorRole: actor.role,
        category: category,
        title: title,
        detail: detail,
        pondId: pondId,
      ),
    );
  }

  void _logActivity({
    required String pondId,
    required String periodId,
    required UserModel actor,
    required String category,
    required String title,
    required String detail,
  }) {
    _activities.insert(
      0,
      PeriodActivityLog(
        id: 'act-${DateTime.now().microsecondsSinceEpoch}',
        pondId: pondId,
        periodId: periodId,
        timestamp: DateTime.now(),
        actorName: actor.fullName,
        title: title,
        detail: detail,
      ),
    );
    _addGlobalActivity(
      actor: actor,
      category: category,
      title: title,
      detail: detail,
      pondId: pondId,
    );
  }

  bool _canAccessPond(UserModel actor, Pond pond) {
    final dynamicIds = _dynamicAssignedPondIds[actor.id] ?? const <String>{};
    return actor.role == UserRole.manager ||
        actor.assignedPondNames.contains(pond.name) ||
        dynamicIds.contains(pond.id);
  }

  String? addEmployeePond({
    required UserModel actor,
    required String name,
    required String code,
    required String type,
    required String location,
    required int capacityFish,
    required PondOperationalStatus operationalStatus,
    int initialPopulation = 0,
    DateTime? startDate,
    String notes = '',
  }) {
    final trimmedName = name.trim();
    final trimmedCode = code.trim().toUpperCase();
    if (trimmedName.isEmpty || trimmedCode.isEmpty) {
      return 'Nama dan kode kolam wajib diisi.';
    }
    if (capacityFish <= 0) {
      return 'Kapasitas kolam harus lebih dari 0.';
    }
    final duplicate = _ponds.any(
      (p) =>
          p.code.toLowerCase() == trimmedCode.toLowerCase() ||
          p.name.toLowerCase() == trimmedName.toLowerCase(),
    );
    if (duplicate) {
      return 'Nama atau kode kolam sudah terdaftar.';
    }

    final isActiveWithFish =
        operationalStatus == PondOperationalStatus.aktif &&
            initialPopulation > 0;
    final now = DateTime.now();
    final pondId = 'pond-${now.microsecondsSinceEpoch}';
    final periodId =
        isActiveWithFish ? 'per-${now.microsecondsSinceEpoch}' : null;
    final maxCapKg =
        double.parse((capacityFish / 8.5).toStringAsFixed(1));

    final newPond = Pond(
      id: pondId,
      code: trimmedCode,
      name: trimmedName,
      type: type.trim().isEmpty ? 'Bioflok' : type.trim(),
      location:
          location.trim().isEmpty ? 'Blok B · Sleman' : location.trim(),
      category: PondCategory.pembesaran,
      maxCapacityKg: maxCapKg,
      operationalStatus: operationalStatus,
      activePeriodId: periodId,
      status: PondStatus.normal,
      fishActivity: isActiveWithFish ? 'Sehat' : 'Belum Ada Tebaran',
      fishAppetite: isActiveWithFish ? 'Baik' : 'Belum Ada Tebaran',
      feedResponse: isActiveWithFish ? 'Normal' : 'Belum Ada Tebaran',
      physicalCondition:
          isActiveWithFish ? 'Sehat & Mulus' : 'Persiapan Kolam',
      symptoms: 'Tidak ada',
      suspectedIssue: 'Tidak ada',
      healthSummaryNote: notes.trim().isNotEmpty
          ? notes.trim()
          : (isActiveWithFish
              ? 'Kolam baru aktif dengan tebaran awal $initialPopulation ekor.'
              : 'Kolam baru dalam tahap persiapan.'),
      waterTempC: 27.5,
      waterPh: 7.2,
      waterClarity: 'Baik',
      waterCleanliness: 'Bersih',
      waterNote: notes.trim().isNotEmpty
          ? notes.trim()
          : 'Kondisi air awal stabil dan siap digunakan.',
      lastMonitoredAt: now,
      lastMonitoredBy: actor.fullName,
    );

    _ponds.insert(0, newPond);
    _dynamicAssignedPondIds
        .putIfAbsent(actor.id, () => <String>{})
        .add(pondId);

    if (isActiveWithFish && periodId != null) {
      final estKg =
          double.parse((initialPopulation * 0.08).toStringAsFixed(1));
      _periods.insert(
        0,
        CultivationPeriod(
          id: periodId,
          pondId: pondId,
          pondName: trimmedName,
          periodNumber: 1,
          status: PeriodStatus.pembesaran,
          plannedStockingDate: startDate ?? now,
          startDate: startDate ?? now,
          seedSource: 'Unit Pembenihan LeleQu',
          initialSeedCount: initialPopulation,
          estimatedFishCount: initialPopulation,
          estimatedWeightKg: estKg,
          avgWeightGrams: 80,
          additionNote: 'Tebaran awal $initialPopulation ekor',
          mortalityNote: 'Belum ada kematian tercatat',
          harvestNote: 'Belum ada panen pada periode ini',
          healthStatus: PondStatus.normal,
          createdBy: actor.fullName,
          createdAt: now,
        ),
      );
    }

    _addGlobalActivity(
      actor: actor,
      category: 'Kolam',
      title: 'Kolam baru ditambahkan',
      detail:
          '$trimmedName ($trimmedCode) · ${operationalStatus.label}${isActiveWithFish ? ' ($initialPopulation ekor)' : ''}.',
      pondId: pondId,
    );

    notifyListeners();
    return null;
  }

  bool addPond(UserModel actor, Pond newPond) {
    if (actor.role != UserRole.manager) return false;
    _ponds.insert(0, newPond);
    _addGlobalActivity(
      actor: actor,
      category: 'Kolam',
      title: 'Kolam baru ditambahkan',
      detail: '${newPond.name} (${newPond.code}) di ${newPond.location}.',
      pondId: newPond.id,
    );
    notifyListeners();
    return true;
  }

  bool updatePond(UserModel actor, Pond updatedPond) {
    if (actor.role != UserRole.manager) return false;
    final idx = _ponds.indexWhere((p) => p.id == updatedPond.id);
    if (idx < 0) return false;
    _ponds[idx] = updatedPond;
    notifyListeners();
    return true;
  }

  bool deletePond(UserModel actor, String pondId) {
    if (actor.role != UserRole.manager) return false;
    _ponds.removeWhere((p) => p.id == pondId);
    _periods.removeWhere((p) => p.pondId == pondId);
    _harvests.removeWhere((h) => h.pondId == pondId);
    _periodRequests.removeWhere((r) => r.pondId == pondId);
    _logs.removeWhere((l) => l.pondId == pondId);
    notifyListeners();
    return true;
  }

  String? updatePondOperationalStatus(
    UserModel actor,
    String pondId,
    PondOperationalStatus newStatus,
  ) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat mengubah status kolam.';
    }
    final idx = _ponds.indexWhere((p) => p.id == pondId);
    if (idx < 0) return 'Kolam tidak ditemukan.';
    final activePeriod = activePeriodForPond(pondId);
    if (newStatus == PondOperationalStatus.nonaktif &&
        activePeriod != null &&
        activePeriod.status.isStocked) {
      return 'Kolam masih memiliki periode aktif berisi ikan. Selesaikan periode terlebih dahulu.';
    }
    _ponds[idx] = _ponds[idx].copyWith(operationalStatus: newStatus);
    notifyListeners();
    return null;
  }

  String? addMonitoringRecord(UserModel actor, MonitoringRecord record) {
    final pondIdx = _ponds.indexWhere((p) => p.id == record.pondId);
    if (pondIdx < 0) return 'Kolam tidak ditemukan.';
    final pond = _ponds[pondIdx];
    if (!_canAccessPond(actor, pond)) {
      return 'Anda tidak memiliki akses ke kolam ini.';
    }

    final periodIdx = _periods.indexWhere((p) => p.id == record.periodId);
    if (periodIdx < 0) {
      return 'Kolam belum memiliki periode budidaya aktif untuk dimonitoring.';
    }
    final period = _periods[periodIdx];
    if (period.status == PeriodStatus.selesai) {
      return 'Periode sudah selesai (read-only) dan tidak dapat ditambah monitoring.';
    }
    if (!period.status.isStocked) {
      return 'Penebaran bibit belum dikonfirmasi untuk periode ini.';
    }

    _logs.insert(0, record);

    final nextFishCount =
        (period.estimatedFishCount - record.mortalityCount).clamp(0, 999999);
    final nextTotalMortality =
        period.totalMortalityCount + record.mortalityCount;

    _periods[periodIdx] = period.copyWith(
      estimatedFishCount: nextFishCount,
      totalMortalityCount: nextTotalMortality,
      healthStatus: record.resultStatus,
      mortalityNote: record.mortalityCount > 0
          ? 'Terakhir tercatat ${record.mortalityCount} ekor mati (Total $nextTotalMortality ekor)'
          : period.mortalityNote,
    );

    _ponds[pondIdx] = pond.copyWith(
      status: record.resultStatus,
      fishActivity: record.fishActivity,
      fishAppetite: record.fishAppetite,
      feedResponse: record.feedResponse,
      physicalCondition: record.physicalCondition,
      symptoms: record.symptoms,
      suspectedIssue: record.suspectedIssue,
      healthSummaryNote: record.notes.isNotEmpty
          ? record.notes
          : '${record.fishActivity}, nafsu makan ${record.fishAppetite.toLowerCase()}',
      waterTempC: record.waterTempC,
      waterPh: record.waterPh,
      waterClarity: record.waterCondition,
      waterCleanliness: record.waterCleanliness,
      waterNote: record.notes.isNotEmpty ? record.notes : pond.waterNote,
      lastMonitoredAt: record.recordedAt,
      lastMonitoredBy: actor.fullName,
    );

    _logActivity(
      pondId: pond.id,
      periodId: period.id,
      actor: actor,
      category: 'Monitoring',
      title: 'Monitoring Periode ${period.periodNumber}',
      detail:
          '${pond.name}: pH ${record.waterPh}, ${record.waterCondition}, mati ${record.mortalityCount} ekor (${record.resultStatus.label}).',
    );

    notifyListeners();
    return null;
  }

  String? updateMonitoringRecord(UserModel actor, MonitoringRecord updated) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat mengubah catatan monitoring.';
    }
    final period = findPeriodById(updated.periodId);
    if (period != null && period.status == PeriodStatus.selesai) {
      return 'Periode selesai bersifat read-only. Gunakan Koreksi Data Historis.';
    }
    final idx = _logs.indexWhere((l) => l.id == updated.id);
    if (idx < 0) return 'Catatan tidak ditemukan.';
    _logs[idx] = updated;
    notifyListeners();
    return null;
  }

  String? deleteMonitoringRecord(UserModel actor, String logId) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat menghapus catatan monitoring.';
    }
    final idx = _logs.indexWhere((l) => l.id == logId);
    if (idx < 0) return 'Catatan tidak ditemukan.';
    final period = findPeriodById(_logs[idx].periodId);
    if (period != null && period.status == PeriodStatus.selesai) {
      return 'Catatan pada periode selesai bersifat read-only.';
    }
    _logs.removeAt(idx);
    notifyListeners();
    return null;
  }

  String? _ensureSingleStockSync(HarvestRecord harvest, String officerName) {
    if (harvest.stockMovementId != null &&
        _stockMovements.any((m) => m.id == harvest.stockMovementId)) {
      return harvest.stockMovementId;
    }
    final existingByHarvest =
        _stockMovements.where((m) => m.harvestId == harvest.id);
    if (existingByHarvest.isNotEmpty) {
      return existingByHarvest.first.id;
    }
    final movementId = 'stk-${harvest.id}';
    _stockMovements.insert(
      0,
      StockSyncMovement(
        id: movementId,
        harvestId: harvest.id,
        periodId: harvest.periodId,
        pondId: harvest.pondId,
        pondName: harvest.pondName,
        direction: StockDirection.keluar,
        reason: harvest.harvestType.label,
        weightKg: harvest.weightKg,
        fishCount: harvest.fishCount,
        note: harvest.notes,
        recordedAt: DateTime.now(),
        recordedBy: officerName,
      ),
    );
    return movementId;
  }

  void _syncBatchOnHarvest(
    String pondId,
    double weightKg,
    int? fishCount,
    bool isFull,
  ) {
    final bIdx = _stockBatches.indexWhere((b) => b.pondId == pondId);
    if (bIdx < 0) return;
    final b = _stockBatches[bIdx];
    if (isFull) {
      _stockBatches[bIdx] = b.copyWith(
        quantityEkor: 0,
        weightKg: 0,
        updatedAt: DateTime.now(),
      );
    } else {
      _stockBatches[bIdx] = b.copyWith(
        quantityEkor: fishCount != null
            ? (b.quantityEkor - fishCount).clamp(0, 999999)
            : b.quantityEkor,
        weightKg: double.parse(
          (b.weightKg - weightKg).clamp(0.0, 999999.0).toStringAsFixed(1),
        ),
        updatedAt: DateTime.now(),
      );
    }
  }

  String? recordHarvest({
    required UserModel actor,
    required String pondId,
    required HarvestType harvestType,
    required DateTime harvestDate,
    int? fishCount,
    required double weightKg,
    required String notes,
  }) {
    if (weightKg <= 0) return 'Berat panen harus lebih dari 0 kg.';
    final pondIdx = _ponds.indexWhere((p) => p.id == pondId);
    if (pondIdx < 0) return 'Kolam tidak ditemukan.';
    final pond = _ponds[pondIdx];
    if (!_canAccessPond(actor, pond)) {
      return 'Anda tidak memiliki akses mencatat panen kolam ini.';
    }

    final period = activePeriodForPond(pondId);
    if (period == null || !period.status.isStocked) {
      return 'Kolam belum memiliki periode aktif yang siap dipanen.';
    }
    final periodIdx = _periods.indexWhere((p) => p.id == period.id);

    final isManager = actor.role == UserRole.manager;
    final immediateConfirm =
        harvestType == HarvestType.partial || isManager;

    final harvestId = 'hrv-${DateTime.now().microsecondsSinceEpoch}';
    var record = HarvestRecord(
      id: harvestId,
      pondId: pond.id,
      pondName: pond.name,
      periodId: period.id,
      periodNumber: period.periodNumber,
      harvestType: harvestType,
      harvestDate: harvestDate,
      fishCount: fishCount,
      weightKg: weightKg,
      officerName: actor.fullName,
      notes: notes.trim().isEmpty ? harvestType.label : notes.trim(),
      confirmationStatus: immediateConfirm
          ? HarvestConfirmationStatus.confirmed
          : HarvestConfirmationStatus.pendingConfirmation,
      confirmedBy: immediateConfirm ? actor.fullName : null,
      confirmedAt: immediateConfirm ? DateTime.now() : null,
    );

    if (immediateConfirm) {
      final stockId = _ensureSingleStockSync(record, actor.fullName);
      record = record.copyWith(stockMovementId: stockId);
      _harvests.insert(0, record);
      _syncBatchOnHarvest(
        pond.id,
        weightKg,
        fishCount,
        harvestType == HarvestType.full,
      );

      if (harvestType == HarvestType.partial) {
        final nextWeight = double.parse(
          (period.estimatedWeightKg - weightKg)
              .clamp(0.0, 999999.0)
              .toStringAsFixed(1),
        );
        final nextFishCount = fishCount != null
            ? (period.estimatedFishCount - fishCount).clamp(0, 999999)
            : period.estimatedFishCount;
        final nextTotalHarvKg = double.parse(
          (period.totalHarvestedWeightKg + weightKg).toStringAsFixed(1),
        );
        final nextTotalHarvFish =
            period.totalHarvestedFishCount + (fishCount ?? 0);

        _periods[periodIdx] = period.copyWith(
          estimatedWeightKg: nextWeight,
          estimatedFishCount: nextFishCount,
          totalHarvestedWeightKg: nextTotalHarvKg,
          totalHarvestedFishCount: nextTotalHarvFish,
          harvestNote:
              'Panen sebagian ${weightKg.toStringAsFixed(1)} kg oleh ${actor.fullName}',
        );
      } else {
        final nextTotalHarvKg = double.parse(
          (period.totalHarvestedWeightKg + weightKg).toStringAsFixed(1),
        );
        final nextTotalHarvFish =
            period.totalHarvestedFishCount + (fishCount ?? 0);

        _periods[periodIdx] = period.copyWith(
          status: PeriodStatus.selesai,
          endDate: harvestDate,
          estimatedWeightKg: 0,
          estimatedFishCount: 0,
          totalHarvestedWeightKg: nextTotalHarvKg,
          totalHarvestedFishCount: nextTotalHarvFish,
          harvestNote:
              'Panen seluruhnya selesai (${nextTotalHarvKg.toStringAsFixed(1)} kg). Periode ditutup.',
          closedBy: actor.fullName,
          closedAt: DateTime.now(),
        );
        _ponds[pondIdx] = pond.copyWith(
          operationalStatus: PondOperationalStatus.pascaPanen,
          clearActivePeriodId: true,
          status: PondStatus.normal,
          healthSummaryNote:
              'Periode ${period.periodNumber} selesai dipanen (${nextTotalHarvKg.toStringAsFixed(1)} kg). Kolam masuk status Pasca Panen.',
        );
      }
    } else {
      _harvests.insert(0, record);
      _periods[periodIdx] = period.copyWith(
        status: PeriodStatus.panen,
        harvestNote:
            'Panen seluruhnya ${weightKg.toStringAsFixed(1)} kg dicatat ${actor.fullName} (menunggu konfirmasi Manager)',
      );
    }

    _logActivity(
      pondId: pond.id,
      periodId: period.id,
      actor: actor,
      category: 'Stok',
      title: harvestType.label,
      detail:
          '${pond.name}: ${weightKg.toStringAsFixed(1)} kg${fishCount != null ? ' ($fishCount ekor)' : ''} — ${record.confirmationStatus.label}.',
    );

    notifyListeners();
    return null;
  }

  String? confirmHarvestRecord(UserModel actor, String harvestId) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat mengonfirmasi hasil panen penuh.';
    }
    final hIdx = _harvests.indexWhere((h) => h.id == harvestId);
    if (hIdx < 0) return 'Catatan panen tidak ditemukan.';
    final record = _harvests[hIdx];
    if (record.confirmationStatus == HarvestConfirmationStatus.confirmed) {
      return 'Hasil panen ini sudah dikonfirmasi sebelumnya.';
    }

    final periodIdx = _periods.indexWhere((p) => p.id == record.periodId);
    final pondIdx = _ponds.indexWhere((p) => p.id == record.pondId);
    if (periodIdx < 0 || pondIdx < 0) return 'Data periode/kolam tidak valid.';

    final stockId = _ensureSingleStockSync(record, actor.fullName);
    _harvests[hIdx] = record.copyWith(
      confirmationStatus: HarvestConfirmationStatus.confirmed,
      confirmedBy: actor.fullName,
      confirmedAt: DateTime.now(),
      stockMovementId: stockId,
    );
    _syncBatchOnHarvest(
      record.pondId,
      record.weightKg,
      record.fishCount,
      record.harvestType == HarvestType.full,
    );

    final period = _periods[periodIdx];
    final nextTotalHarvKg = double.parse(
      (period.totalHarvestedWeightKg + record.weightKg).toStringAsFixed(1),
    );
    final nextTotalHarvFish =
        period.totalHarvestedFishCount + (record.fishCount ?? 0);

    if (record.harvestType == HarvestType.full) {
      _periods[periodIdx] = period.copyWith(
        status: PeriodStatus.selesai,
        endDate: record.harvestDate,
        estimatedWeightKg: 0,
        estimatedFishCount: 0,
        totalHarvestedWeightKg: nextTotalHarvKg,
        totalHarvestedFishCount: nextTotalHarvFish,
        harvestNote:
            'Panen seluruhnya dikonfirmasi (${nextTotalHarvKg.toStringAsFixed(1)} kg). Periode ditutup.',
        closedBy: actor.fullName,
        closedAt: DateTime.now(),
      );
      _ponds[pondIdx] = _ponds[pondIdx].copyWith(
        operationalStatus: PondOperationalStatus.pascaPanen,
        clearActivePeriodId: true,
        status: PondStatus.normal,
        healthSummaryNote:
            'Periode ${period.periodNumber} selesai dan dikonfirmasi Manager. Siap untuk persiapan periode baru.',
      );
    } else {
      final nextWeight = double.parse(
        (period.estimatedWeightKg - record.weightKg)
            .clamp(0.0, 999999.0)
            .toStringAsFixed(1),
      );
      final nextFishCount = record.fishCount != null
          ? (period.estimatedFishCount - record.fishCount!).clamp(0, 999999)
          : period.estimatedFishCount;
      _periods[periodIdx] = period.copyWith(
        estimatedWeightKg: nextWeight,
        estimatedFishCount: nextFishCount,
        totalHarvestedWeightKg: nextTotalHarvKg,
        totalHarvestedFishCount: nextTotalHarvFish,
      );
    }

    _logActivity(
      pondId: record.pondId,
      periodId: record.periodId,
      actor: actor,
      category: 'Stok',
      title: 'Konfirmasi Panen Disetujui',
      detail:
          '${record.pondName}: ${record.weightKg.toStringAsFixed(1)} kg dikonfirmasi masuk stok ($stockId).',
    );

    notifyListeners();
    return null;
  }

  String? submitPeriodRequest({
    required UserModel actor,
    required String pondId,
    required int seedCount,
    required double initialWeightKg,
    required DateTime plannedStockingDate,
    required String seedSource,
    required String notes,
  }) {
    if (seedCount <= 0 || initialWeightKg <= 0) {
      return 'Jumlah bibit dan berat awal harus lebih dari 0.';
    }
    final pond = findPondById(pondId);
    if (pond == null) return 'Kolam tidak ditemukan.';
    if (!_canAccessPond(actor, pond)) {
      return 'Anda tidak memiliki akses mengajukan periode di kolam ini.';
    }
    if (activePeriodForPond(pondId) != null) {
      return 'Kolam masih memiliki periode aktif. Satu kolam hanya boleh 1 periode aktif.';
    }
    if (pendingRequestForPond(pondId) != null) {
      return 'Sudah ada pengajuan periode yang menunggu persetujuan untuk kolam ini.';
    }

    final nextNum = nextPeriodNumberForPond(pondId);
    _periodRequests.insert(
      0,
      PeriodStartRequest(
        id: 'req-${DateTime.now().microsecondsSinceEpoch}',
        pondId: pond.id,
        pondName: pond.name,
        proposedPeriodNumber: nextNum,
        seedCount: seedCount,
        initialWeightKg: initialWeightKg,
        plannedStockingDate: plannedStockingDate,
        seedSource: seedSource.trim().isEmpty
            ? 'Unit Pembenihan LeleQu'
            : seedSource.trim(),
        notes: notes.trim().isEmpty
            ? 'Pengajuan mulai siklus budidaya baru.'
            : notes.trim(),
        requestedBy: actor.fullName,
        requestedAt: DateTime.now(),
        status: PeriodRequestStatus.pending,
      ),
    );

    _addGlobalActivity(
      actor: actor,
      category: 'Kolam',
      title: 'Pengajuan Periode $nextNum',
      detail: '${pond.name}: $seedCount ekor (${initialWeightKg.toStringAsFixed(1)} kg).',
      pondId: pond.id,
    );

    notifyListeners();
    return null;
  }

  String? reviewPeriodRequest({
    required UserModel actor,
    required String requestId,
    required bool approve,
    String reviewNote = '',
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat menyetujui atau menolak pengajuan.';
    }
    final rIdx = _periodRequests.indexWhere((r) => r.id == requestId);
    if (rIdx < 0) return 'Pengajuan tidak ditemukan.';
    final req = _periodRequests[rIdx];
    if (req.status != PeriodRequestStatus.pending) {
      return 'Pengajuan ini sudah diproses.';
    }

    if (!approve) {
      _periodRequests[rIdx] = req.copyWith(
        status: PeriodRequestStatus.rejected,
        reviewedBy: actor.fullName,
        reviewedAt: DateTime.now(),
        reviewNote: reviewNote.trim().isEmpty
            ? 'Pengajuan ditolak oleh Manager.'
            : reviewNote.trim(),
      );
      notifyListeners();
      return null;
    }

    if (activePeriodForPond(req.pondId) != null) {
      return 'Kolam sudah memiliki periode aktif.';
    }
    final pondIdx = _ponds.indexWhere((p) => p.id == req.pondId);
    if (pondIdx < 0) return 'Kolam tidak ditemukan.';
    final pond = _ponds[pondIdx];

    final periodId =
        'per-${pond.code.toLowerCase()}-${req.proposedPeriodNumber}-${DateTime.now().millisecondsSinceEpoch}';
    final avgG = req.seedCount > 0
        ? double.parse(
            ((req.initialWeightKg * 1000) / req.seedCount).toStringAsFixed(1),
          )
        : 10.0;

    final newPeriod = CultivationPeriod(
      id: periodId,
      pondId: pond.id,
      pondName: pond.name,
      periodNumber: req.proposedPeriodNumber,
      status: PeriodStatus.menungguPenebaran,
      plannedStockingDate: req.plannedStockingDate,
      seedSource: req.seedSource,
      initialSeedCount: req.seedCount,
      estimatedFishCount: req.seedCount,
      estimatedWeightKg: req.initialWeightKg,
      avgWeightGrams: avgG,
      additionNote: 'Menunggu konfirmasi penebaran bibit (${req.seedCount} ekor)',
      mortalityNote: 'Belum ada kematian tercatat',
      harvestNote: 'Belum ada panen pada periode ini',
      healthStatus: PondStatus.normal,
      createdBy: actor.fullName,
      createdAt: DateTime.now(),
    );

    _periods.insert(0, newPeriod);
    _ponds[pondIdx] = pond.copyWith(
      operationalStatus: PondOperationalStatus.persiapan,
      activePeriodId: periodId,
      status: PondStatus.normal,
      healthSummaryNote:
          'Periode ${req.proposedPeriodNumber} disetujui. Menunggu konfirmasi penebaran bibit.',
    );
    _periodRequests[rIdx] = req.copyWith(
      status: PeriodRequestStatus.approved,
      reviewedBy: actor.fullName,
      reviewedAt: DateTime.now(),
      reviewNote: reviewNote.trim().isEmpty
          ? 'Disetujui — status Menunggu Penebaran.'
          : reviewNote.trim(),
      createdPeriodId: periodId,
    );

    _logActivity(
      pondId: pond.id,
      periodId: periodId,
      actor: actor,
      category: 'Kolam',
      title: 'Periode ${req.proposedPeriodNumber} Disetujui',
      detail: 'Menunggu konfirmasi penebaran ${req.seedCount} ekor bibit.',
    );

    notifyListeners();
    return null;
  }

  String? createDirectPeriod({
    required UserModel actor,
    required String pondId,
    required int seedCount,
    required double initialWeightKg,
    required DateTime plannedStockingDate,
    required String seedSource,
    required bool confirmStockingNow,
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat membuat periode secara langsung.';
    }
    if (seedCount <= 0 || initialWeightKg <= 0) {
      return 'Jumlah bibit dan berat awal harus lebih dari 0.';
    }
    if (activePeriodForPond(pondId) != null) {
      return 'Kolam masih memiliki periode aktif.';
    }
    final pondIdx = _ponds.indexWhere((p) => p.id == pondId);
    if (pondIdx < 0) return 'Kolam tidak ditemukan.';
    final pond = _ponds[pondIdx];
    final nextNum = nextPeriodNumberForPond(pondId);

    final periodId =
        'per-${pond.code.toLowerCase()}-$nextNum-${DateTime.now().millisecondsSinceEpoch}';
    final avgG = seedCount > 0
        ? double.parse(
            ((initialWeightKg * 1000) / seedCount).toStringAsFixed(1),
          )
        : 10.0;

    final newPeriod = CultivationPeriod(
      id: periodId,
      pondId: pond.id,
      pondName: pond.name,
      periodNumber: nextNum,
      status: confirmStockingNow
          ? PeriodStatus.pembesaran
          : PeriodStatus.menungguPenebaran,
      plannedStockingDate: plannedStockingDate,
      startDate: confirmStockingNow ? plannedStockingDate : null,
      seedSource: seedSource.trim().isEmpty
          ? 'Unit Pembenihan LeleQu'
          : seedSource.trim(),
      initialSeedCount: seedCount,
      estimatedFishCount: seedCount,
      estimatedWeightKg: initialWeightKg,
      avgWeightGrams: avgG,
      additionNote: confirmStockingNow
          ? 'Tebar awal $seedCount ekor (${initialWeightKg.toStringAsFixed(1)} kg)'
          : 'Menunggu konfirmasi penebaran $seedCount ekor',
      mortalityNote: 'Belum ada kematian tercatat',
      harvestNote: 'Belum ada panen pada periode ini',
      healthStatus: PondStatus.normal,
      createdBy: actor.fullName,
      createdAt: DateTime.now(),
    );

    _periods.insert(0, newPeriod);
    _ponds[pondIdx] = pond.copyWith(
      operationalStatus: confirmStockingNow
          ? PondOperationalStatus.aktif
          : PondOperationalStatus.persiapan,
      activePeriodId: periodId,
      category: PondCategory.pembesaran,
      status: PondStatus.normal,
      healthSummaryNote: confirmStockingNow
          ? 'Periode $nextNum aktif berjalan ($seedCount ekor bibit ditebar).'
          : 'Periode $nextNum dibuat, menunggu konfirmasi penebaran.',
    );

    _logActivity(
      pondId: pond.id,
      periodId: periodId,
      actor: actor,
      category: 'Kolam',
      title: confirmStockingNow
          ? 'Periode $nextNum Dimulai (Aktif)'
          : 'Periode $nextNum Menunggu Penebaran',
      detail: '$seedCount ekor (${initialWeightKg.toStringAsFixed(1)} kg) dari $seedSource.',
    );

    notifyListeners();
    return null;
  }

  String? confirmPeriodStocking({
    required UserModel actor,
    required String periodId,
    DateTime? actualStockingDate,
    int? actualSeedCount,
    double? actualWeightKg,
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat mengonfirmasi penebaran bibit.';
    }
    final pIdx = _periods.indexWhere((p) => p.id == periodId);
    if (pIdx < 0) return 'Periode tidak ditemukan.';
    final period = _periods[pIdx];
    if (period.status != PeriodStatus.menungguPenebaran &&
        period.status != PeriodStatus.persiapan) {
      return 'Periode ini sudah memasuki fase aktif.';
    }
    final pondIdx = _ponds.indexWhere((p) => p.id == period.pondId);
    if (pondIdx < 0) return 'Kolam tidak ditemukan.';

    final seedCount = actualSeedCount ?? period.initialSeedCount;
    final weightKg = actualWeightKg ?? period.estimatedWeightKg;
    final avgG = seedCount > 0
        ? double.parse(((weightKg * 1000) / seedCount).toStringAsFixed(1))
        : period.avgWeightGrams;
    final startDt = actualStockingDate ?? DateTime.now();

    _periods[pIdx] = period.copyWith(
      status: PeriodStatus.pembesaran,
      startDate: startDt,
      initialSeedCount: seedCount,
      estimatedFishCount: seedCount,
      estimatedWeightKg: weightKg,
      avgWeightGrams: avgG,
      additionNote:
          'Penebaran dikonfirmasi ${actor.fullName}: $seedCount ekor (${weightKg.toStringAsFixed(1)} kg)',
    );
    _ponds[pondIdx] = _ponds[pondIdx].copyWith(
      operationalStatus: PondOperationalStatus.aktif,
      category: PondCategory.pembesaran,
      status: PondStatus.normal,
      healthSummaryNote:
          'Penebaran Periode ${period.periodNumber} dikonfirmasi. Siklus pembesaran aktif.',
    );

    _logActivity(
      pondId: period.pondId,
      periodId: period.id,
      actor: actor,
      category: 'Kolam',
      title: 'Penebaran Periode ${period.periodNumber} Dikonfirmasi',
      detail: '$seedCount ekor (${weightKg.toStringAsFixed(1)} kg) aktif dibudidayakan.',
    );

    notifyListeners();
    return null;
  }

  String? updateActivePeriodStage({
    required UserModel actor,
    required String periodId,
    required PeriodStatus newStatus,
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat mengubah tahap periode.';
    }
    if (newStatus == PeriodStatus.selesai) {
      return 'Gunakan Catat Panen Seluruhnya untuk menutup periode.';
    }
    final pIdx = _periods.indexWhere((p) => p.id == periodId);
    if (pIdx < 0) return 'Periode tidak ditemukan.';
    final period = _periods[pIdx];
    if (period.status == PeriodStatus.selesai) {
      return 'Periode yang sudah selesai tidak dapat diubah tahapnya.';
    }
    _periods[pIdx] = period.copyWith(status: newStatus);

    final pondIdx = _ponds.indexWhere((p) => p.id == period.pondId);
    if (pondIdx >= 0 && newStatus == PeriodStatus.siapPanen) {
      _ponds[pondIdx] = _ponds[pondIdx].copyWith(category: PondCategory.siapPanen);
    } else if (pondIdx >= 0 && newStatus == PeriodStatus.pembesaran) {
      _ponds[pondIdx] = _ponds[pondIdx].copyWith(category: PondCategory.pembesaran);
    }

    notifyListeners();
    return null;
  }

  String? correctCompletedPeriod({
    required UserModel actor,
    required String periodId,
    required int initialSeedCount,
    required double totalHarvestedWeightKg,
    required int totalMortalityCount,
    required String harvestNote,
    required String reason,
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang berhak mengoreksi data historis.';
    }
    if (reason.trim().isEmpty) {
      return 'Alasan koreksi wajib diisi untuk audit historis.';
    }
    final pIdx = _periods.indexWhere((p) => p.id == periodId);
    if (pIdx < 0) return 'Periode tidak ditemukan.';
    final period = _periods[pIdx];
    if (period.status != PeriodStatus.selesai) {
      return 'Fungsi koreksi historis hanya berlaku untuk periode berstatus Selesai.';
    }

    final correction = HistoricalCorrection(
      id: 'cor-${DateTime.now().microsecondsSinceEpoch}',
      reason: reason.trim(),
      correctedBy: actor.fullName,
      correctedAt: DateTime.now(),
      summary:
          'Bibit awal: $initialSeedCount ekor, Total panen: ${totalHarvestedWeightKg.toStringAsFixed(1)} kg, Mortalitas: $totalMortalityCount ekor',
    );

    _periods[pIdx] = period.copyWith(
      initialSeedCount: initialSeedCount,
      totalHarvestedWeightKg: totalHarvestedWeightKg,
      totalMortalityCount: totalMortalityCount,
      harvestNote: harvestNote.trim().isEmpty ? period.harvestNote : harvestNote.trim(),
      historicalCorrections: [correction, ...period.historicalCorrections],
    );

    _logActivity(
      pondId: period.pondId,
      periodId: period.id,
      actor: actor,
      category: 'Kolam',
      title: 'Koreksi Data Historis Periode ${period.periodNumber}',
      detail: 'Alasan: ${reason.trim()}',
    );

    notifyListeners();
    return null;
  }

  // --- Modul Stok ---
  String? recordStockMutation({
    required UserModel actor,
    required String pondId,
    required StockDirection direction,
    required StockCategory category,
    required String sizeGrade,
    required String reason,
    required int quantityEkor,
    required double weightKg,
    required String note,
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat mencatat mutasi stok.';
    }
    if (quantityEkor <= 0 || weightKg <= 0) {
      return 'Jumlah ekor dan berat harus lebih dari 0.';
    }
    final pond = findPondById(pondId);
    if (pond == null) return 'Kolam tidak ditemukan.';

    final bIdx = _stockBatches.indexWhere(
      (b) => b.pondId == pondId && b.category == category,
    );
    if (direction == StockDirection.keluar && bIdx >= 0) {
      if (_stockBatches[bIdx].weightKg < weightKg) {
        return 'Berat stok keluar melebihi sisa stok di ${pond.name}.';
      }
    }

    if (bIdx >= 0) {
      final existing = _stockBatches[bIdx];
      final nextQty = direction == StockDirection.masuk
          ? existing.quantityEkor + quantityEkor
          : (existing.quantityEkor - quantityEkor).clamp(0, 999999);
      final nextWeight = direction == StockDirection.masuk
          ? double.parse((existing.weightKg + weightKg).toStringAsFixed(1))
          : double.parse(
              (existing.weightKg - weightKg).clamp(0.0, 999999.0).toStringAsFixed(1),
            );
      _stockBatches[bIdx] = existing.copyWith(
        sizeGrade: sizeGrade.trim().isEmpty ? existing.sizeGrade : sizeGrade.trim(),
        quantityEkor: nextQty,
        weightKg: nextWeight,
        updatedAt: DateTime.now(),
      );
    } else if (direction == StockDirection.masuk) {
      _stockBatches.insert(
        0,
        StockBatch(
          id: 'stk-${DateTime.now().microsecondsSinceEpoch}',
          pondId: pond.id,
          pondName: pond.name,
          category: category,
          sizeGrade: sizeGrade.trim().isEmpty ? 'Standar' : sizeGrade.trim(),
          quantityEkor: quantityEkor,
          weightKg: weightKg,
          updatedAt: DateTime.now(),
        ),
      );
    }

    _stockMovements.insert(
      0,
      StockSyncMovement(
        id: 'mov-${DateTime.now().microsecondsSinceEpoch}',
        pondId: pond.id,
        pondName: pond.name,
        direction: direction,
        reason: reason,
        weightKg: weightKg,
        fishCount: quantityEkor,
        note: note.trim().isEmpty ? '$reason di ${pond.name}' : note.trim(),
        recordedAt: DateTime.now(),
        recordedBy: actor.fullName,
      ),
    );

    _addGlobalActivity(
      actor: actor,
      category: 'Stok',
      title: '${direction == StockDirection.masuk ? 'Stok Masuk' : 'Stok Keluar'}: $reason',
      detail: '${pond.name}: $quantityEkor ekor (${weightKg.toStringAsFixed(1)} kg).',
      pondId: pond.id,
    );

    notifyListeners();
    return null;
  }

  // --- Modul Pesanan & Pendapatan ---
  String? createOrder({
    required UserModel actor,
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    required String pondId,
    required String sizeGrade,
    required double weightKg,
    required int pricePerKg,
    required DateTime deliveryDate,
    required String paymentMethod,
    required String notes,
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat membuat pesanan.';
    }
    if (customerName.trim().isEmpty || customerPhone.trim().isEmpty) {
      return 'Nama dan telepon pelanggan wajib diisi.';
    }
    if (weightKg <= 0 || pricePerKg <= 0) {
      return 'Berat pesanan dan harga/kg harus lebih dari 0.';
    }
    final pond = findPondById(pondId);
    if (pond == null) return 'Kolam sumber tidak ditemukan.';

    final orderNum = 'ORD-2611-${(_orders.length + 5).toString().padLeft(2, '0')}';
    final total = (weightKg * pricePerKg).round();

    _orders.insert(
      0,
      CustomerOrder(
        id: 'ord-${DateTime.now().microsecondsSinceEpoch}',
        orderNumber: orderNum,
        customerName: customerName.trim(),
        customerPhone: customerPhone.trim(),
        customerAddress: customerAddress.trim().isEmpty
            ? 'Ambil langsung di tambak'
            : customerAddress.trim(),
        pondId: pond.id,
        pondName: pond.name,
        sizeGrade: sizeGrade.trim().isEmpty ? 'Isi 8–9 ekor/kg' : sizeGrade.trim(),
        weightKg: weightKg,
        pricePerKg: pricePerKg,
        totalAmount: total,
        status: OrderStatus.menunggu,
        orderDate: DateTime.now(),
        deliveryDate: deliveryDate,
        paymentMethod: paymentMethod,
        notes: notes.trim(),
      ),
    );

    _addGlobalActivity(
      actor: actor,
      category: 'Pesanan',
      title: 'Pesanan baru $orderNum',
      detail: '$customerName memesan ${weightKg.toStringAsFixed(0)} kg dari ${pond.name}.',
      pondId: pond.id,
    );

    notifyListeners();
    return null;
  }

  String? updateOrderStatus(
    UserModel actor,
    String orderId,
    OrderStatus newStatus,
  ) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat memperbarui status pesanan.';
    }
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return 'Pesanan tidak ditemukan.';
    final order = _orders[idx];
    if (order.status == newStatus) return null;

    _orders[idx] = order.copyWith(status: newStatus);

    if (newStatus == OrderStatus.selesai &&
        !_revenueEntries.any((r) => r.orderNumber == order.orderNumber)) {
      _revenueEntries.insert(
        0,
        RevenueEntry(
          id: 'rev-${DateTime.now().microsecondsSinceEpoch}',
          date: DateTime.now(),
          orderNumber: order.orderNumber,
          customerName: order.customerName,
          weightKg: order.weightKg,
          amount: order.totalAmount,
          paymentMethod: order.paymentMethod,
          notes: 'Pengiriman dari ${order.pondName} (${order.weightKg.toStringAsFixed(0)} kg)',
        ),
      );
      _syncBatchOnHarvest(order.pondId, order.weightKg, null, false);
    }

    _addGlobalActivity(
      actor: actor,
      category: 'Pesanan',
      title: 'Status ${order.orderNumber} → ${newStatus.label}',
      detail: '${order.customerName} (${order.weightKg.toStringAsFixed(0)} kg).',
      pondId: order.pondId,
    );

    notifyListeners();
    return null;
  }

  // --- Modul Manajemen Pegawai ---
  String? addEmployee({
    required UserModel actor,
    required String fullName,
    required String username,
    required String jobTitle,
    required String phone,
    required List<String> assignedPondNames,
  }) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat menambahkan pegawai.';
    }
    if (fullName.trim().isEmpty || username.trim().isEmpty) {
      return 'Nama dan username wajib diisi.';
    }
    if (_employees.any((e) => e.username.toLowerCase() == username.trim().toLowerCase())) {
      return 'Username sudah terdaftar.';
    }
    _employees.add(
      ManagedEmployee(
        id: 'usr-${DateTime.now().microsecondsSinceEpoch}',
        username: username.trim().toLowerCase(),
        fullName: fullName.trim(),
        jobTitle: jobTitle.trim().isEmpty ? 'Pegawai Operasional' : jobTitle.trim(),
        role: UserRole.employee,
        phone: phone.trim(),
        active: true,
        assignedPondNames: assignedPondNames,
      ),
    );
    _addGlobalActivity(
      actor: actor,
      category: 'Pengguna',
      title: 'Pegawai baru ditambahkan',
      detail: '${fullName.trim()} ditugaskan pada ${assignedPondNames.join(', ')}.',
    );
    notifyListeners();
    return null;
  }

  String? toggleEmployeeActive(UserModel actor, String employeeId) {
    if (actor.role != UserRole.manager) {
      return 'Hanya Admin / Manager yang dapat mengubah status akun.';
    }
    final idx = _employees.indexWhere((e) => e.id == employeeId);
    if (idx < 0) return 'Akun tidak ditemukan.';
    if (_employees[idx].role == UserRole.manager) {
      return 'Akun Admin / Manager tidak dapat dinonaktifkan.';
    }
    _employees[idx] = _employees[idx].copyWith(active: !_employees[idx].active);
    notifyListeners();
    return null;
  }

  bool _isSyncingFromApi = false;
  String? _lastApiSyncError;

  bool get isSyncingFromApi => _isSyncingFromApi;
  String? get lastApiSyncError => _lastApiSyncError;

  static PondOperationalStatus _parseOperationalStatus(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'PERSIAPAN':
        return PondOperationalStatus.persiapan;
      case 'PASCA_PANEN':
        return PondOperationalStatus.pascaPanen;
      default:
        return PondOperationalStatus.aktif;
    }
  }

  static PondStatus _parseHealthStatus(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'ATTENTION':
        return PondStatus.attention;
      default:
        return PondStatus.normal;
    }
  }

  static PeriodStatus _parsePeriodStatus(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'PANEN':
        return PeriodStatus.panen;
      case 'SELESAI':
        return PeriodStatus.selesai;
      default:
        return PeriodStatus.pembesaran;
    }
  }

  static PeriodRequestStatus _parsePeriodRequestStatus(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'APPROVED':
        return PeriodRequestStatus.approved;
      case 'REJECTED':
        return PeriodRequestStatus.rejected;
      default:
        return PeriodRequestStatus.pending;
    }
  }

  static DateTime _parseDate(dynamic raw) {
    if (raw == null) return DateTime.now();
    return DateTime.tryParse(raw.toString())?.toLocal() ?? DateTime.now();
  }

  Future<void> syncFromApi() async {
    if (_isSyncingFromApi) return;
    _isSyncingFromApi = true;
    _lastApiSyncError = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        PondsApiService.instance.getPonds(),
        PondsApiService.instance.getPeriods(),
        PondsApiService.instance.getPeriodRequests(),
        MonitoringApiService.instance.getLogs(),
        HarvestsApiService.instance.getHarvests(),
      ]);

      final apiPonds = results[0] as List<Map<String, dynamic>>;
      final apiPeriods = results[1] as List<Map<String, dynamic>>;
      final apiRequests = results[2] as List<Map<String, dynamic>>;
      final apiLogs = results[3] as List<Map<String, dynamic>>;
      final apiHarvests = results[4] as List<Map<String, dynamic>>;

      final pondNameById = <String, String>{
        for (final p in apiPonds)
          (p['id'] ?? '').toString(): (p['name'] ?? '').toString(),
      };

      if (apiPonds.isNotEmpty) {
        _ponds
          ..clear()
          ..addAll(
            apiPonds.map((p) {
              final periodsList = p['periods'] as List? ?? const [];
              final latestPeriod = periodsList.isNotEmpty
                  ? Map<String, dynamic>.from(periodsList.first as Map)
                  : null;
              final activePeriodId =
                  latestPeriod != null && latestPeriod['status'] != 'SELESAI'
                      ? latestPeriod['id']?.toString()
                      : null;

              return Pond(
                id: (p['id'] ?? '').toString(),
                code: (p['code'] ?? '').toString(),
                name: (p['name'] ?? '').toString(),
                type: (p['type'] ?? 'Terpal').toString(),
                location: (p['location'] ?? '-').toString(),
                category: PondCategory.pembesaran,
                maxCapacityKg: (p['maxCapacityKg'] as num?)?.toDouble() ?? 500,
                operationalStatus: _parseOperationalStatus(
                  p['operationalStatus']?.toString(),
                ),
                activePeriodId: activePeriodId,
                status: _parseHealthStatus(p['healthStatus']?.toString()),
                fishActivity: 'Aktif berenang',
                fishAppetite: 'Baik',
                feedResponse: 'Responsif',
                physicalCondition: 'Sehat',
                symptoms: 'Tidak ada',
                suspectedIssue: 'Tidak ada',
                healthSummaryNote: 'Tersinkronisasi dari server',
                waterTempC: 28.0,
                waterPh: 7.0,
                waterClarity: 'Normal',
                waterCleanliness: 'Bersih',
                waterNote: '-',
                lastMonitoredAt: _parseDate(p['updatedAt']),
                lastMonitoredBy: 'Sistem',
              );
            }),
          );
      }

      if (apiPeriods.isNotEmpty) {
        _periods
          ..clear()
          ..addAll(
            apiPeriods.map((pr) {
              final pondMap = pr['pond'] as Map?;
              final pondId = (pr['pondId'] ?? '').toString();
              final startDate = _parseDate(pr['startDate']);
              final estFish = (pr['estimatedFishCount'] as num?)?.toInt() ?? 0;
              final estKg = (pr['estimatedWeightKg'] as num?)?.toDouble() ?? 0;

              return CultivationPeriod(
                id: (pr['id'] ?? '').toString(),
                pondId: pondId,
                pondName:
                    (pondMap?['name'] ?? pondNameById[pondId] ?? '-').toString(),
                periodNumber: (pr['periodNumber'] as num?)?.toInt() ?? 1,
                status: _parsePeriodStatus(pr['status']?.toString()),
                plannedStockingDate: startDate,
                startDate: startDate,
                endDate: pr['endDate'] != null ? _parseDate(pr['endDate']) : null,
                seedSource: (pr['seedSource'] ?? '-').toString(),
                initialSeedCount: (pr['initialSeedCount'] as num?)?.toInt() ?? 0,
                estimatedFishCount: estFish,
                estimatedWeightKg: estKg,
                avgWeightGrams: estFish > 0 ? (estKg * 1000) / estFish : 0,
                totalMortalityCount:
                    (pr['totalMortalityCount'] as num?)?.toInt() ?? 0,
                totalHarvestedWeightKg:
                    (pr['totalHarvestedWeightKg'] as num?)?.toDouble() ?? 0,
                additionNote: '-',
                mortalityNote: '-',
                harvestNote: '-',
                healthStatus: _parseHealthStatus(
                  pondMap?['healthStatus']?.toString(),
                ),
                createdBy: 'Sistem',
                createdAt: _parseDate(pr['createdAt']),
              );
            }),
          );
      }

      if (apiRequests.isNotEmpty) {
        _periodRequests
          ..clear()
          ..addAll(
            apiRequests.map((req) {
              final pondMap = req['pond'] as Map?;
              final pondId = (req['pondId'] ?? '').toString();
              return PeriodStartRequest(
                id: (req['id'] ?? '').toString(),
                pondId: pondId,
                pondName:
                    (pondMap?['name'] ?? pondNameById[pondId] ?? '-').toString(),
                proposedPeriodNumber:
                    (req['proposedPeriodNumber'] as num?)?.toInt() ?? 1,
                seedCount: (req['seedCount'] as num?)?.toInt() ?? 0,
                initialWeightKg:
                    (req['initialWeightKg'] as num?)?.toDouble() ?? 0,
                plannedStockingDate: _parseDate(req['plannedStockingDate']),
                seedSource: (req['seedSource'] ?? '-').toString(),
                notes: (req['notes'] ?? '').toString(),
                requestedBy: (req['requestedBy'] ?? '-').toString(),
                requestedAt: _parseDate(req['createdAt']),
                status: _parsePeriodRequestStatus(req['status']?.toString()),
              );
            }),
          );
      }

      if (apiLogs.isNotEmpty) {
        _logs
          ..clear()
          ..addAll(
            apiLogs.map((log) {
              final pondMap = log['pond'] as Map?;
              final periodMap = log['period'] as Map?;
              final officerMap = log['officer'] as Map?;
              final pondId = (log['pondId'] ?? '').toString();
              final feedKg = (log['feedAmountKg'] as num?)?.toDouble() ?? 0;

              return MonitoringRecord(
                id: (log['id'] ?? '').toString(),
                pondId: pondId,
                pondName:
                    (pondMap?['name'] ?? pondNameById[pondId] ?? '-').toString(),
                periodId: (log['periodId'] ?? '').toString(),
                periodNumber:
                    (periodMap?['periodNumber'] as num?)?.toInt() ?? 1,
                recordedAt: _parseDate(log['recordedAt']),
                officerName:
                    (officerMap?['fullName'] ?? officerMap?['username'] ?? '-')
                        .toString(),
                waterTempC: (log['waterTempC'] as num?)?.toDouble() ?? 28.0,
                waterPh: (log['waterPh'] as num?)?.toDouble() ?? 7.0,
                waterCondition: (log['waterCondition'] ?? 'Normal').toString(),
                waterCleanliness: 'Cukup Bersih',
                fishActivity: (log['fishActivity'] ?? 'Aktif').toString(),
                fishAppetite: (log['fishAppetite'] ?? 'Baik').toString(),
                feedResponse: 'Responsif',
                physicalCondition: 'Sehat',
                symptoms: 'Tidak ada',
                suspectedIssue: 'Tidak ada',
                mortalityCount: (log['mortalityCount'] as num?)?.toInt() ?? 0,
                resultStatus: _parseHealthStatus(log['resultStatus']?.toString()),
                notes: (log['notes'] ?? '').toString(),
                feedGiven: feedKg > 0,
                feedAmountKg: feedKg,
              );
            }),
          );
      }

      if (apiHarvests.isNotEmpty) {
        _harvests
          ..clear()
          ..addAll(
            apiHarvests.map((h) {
              final pondMap = h['pond'] as Map?;
              final periodMap = h['period'] as Map?;
              final officerMap = h['officer'] as Map?;
              final pondId = (h['pondId'] ?? '').toString();
              final isFull =
                  (h['harvestType']?.toString().toUpperCase() ?? '') == 'FULL';
              final isConfirmed =
                  (h['confirmationStatus']?.toString().toUpperCase() ?? '') ==
                      'CONFIRMED';

              return HarvestRecord(
                id: (h['id'] ?? '').toString(),
                pondId: pondId,
                pondName:
                    (pondMap?['name'] ?? pondNameById[pondId] ?? '-').toString(),
                periodId: (h['periodId'] ?? '').toString(),
                periodNumber:
                    (periodMap?['periodNumber'] as num?)?.toInt() ?? 1,
                harvestType: isFull ? HarvestType.full : HarvestType.partial,
                harvestDate: _parseDate(h['harvestDate']),
                fishCount: (h['fishCount'] as num?)?.toInt(),
                weightKg: (h['weightKg'] as num?)?.toDouble() ?? 0,
                officerName:
                    (officerMap?['fullName'] ?? officerMap?['username'] ?? '-')
                        .toString(),
                notes: (h['notes'] ?? '').toString(),
                confirmationStatus: isConfirmed
                    ? HarvestConfirmationStatus.confirmed
                    : HarvestConfirmationStatus.pendingConfirmation,
              );
            }),
          );
      }
    } catch (e) {
      _lastApiSyncError = e.toString();
      debugPrint('PondMonitoringController.syncFromApi error: $e');
    } finally {
      _isSyncingFromApi = false;
      notifyListeners();
    }
  }

  Future<void> syncCreateMonitoringToApi(Map<String, dynamic> payload) async {
    await MonitoringApiService.instance.createLog(payload);
    await syncFromApi();
  }

  Future<void> syncCreateHarvestToApi(Map<String, dynamic> payload) async {
    await HarvestsApiService.instance.createHarvest(payload);
    await syncFromApi();
  }

  Future<void> syncCreatePeriodRequestToApi(
    Map<String, dynamic> payload,
  ) async {
    await PondsApiService.instance.createPeriodRequest(payload);
    await syncFromApi();
  }

  Future<void> syncCreatePondToApi(Map<String, dynamic> payload) async {
    await PondsApiService.instance.createPond(payload);
    await syncFromApi();
  }

  Future<void> syncUpdatePondToApi(
    String id,
    Map<String, dynamic> payload,
  ) async {
    await PondsApiService.instance.updatePond(id, payload);
    await syncFromApi();
  }

  Future<void> syncCreatePeriodToApi(Map<String, dynamic> payload) async {
    await PondsApiService.instance.createPeriod(payload);
    await syncFromApi();
  }

  Future<void> syncApprovePeriodRequestToApi(String id) async {
    await PondsApiService.instance.approvePeriodRequest(id);
    await syncFromApi();
  }

  Future<void> syncRejectPeriodRequestToApi(String id) async {
    await PondsApiService.instance.rejectPeriodRequest(id);
    await syncFromApi();
  }

  Future<void> syncConfirmHarvestToApi(String id) async {
    await HarvestsApiService.instance.confirmHarvest(id);
    await syncFromApi();
  }

  Future<void> syncRejectHarvestToApi(String id) async {
    await HarvestsApiService.instance.rejectHarvest(id);
    await syncFromApi();
  }
}
