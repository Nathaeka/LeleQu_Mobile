import 'package:lelequ/features/ponds/models/pond_model.dart';

enum PeriodStatus {
  persiapan,
  menungguPenebaran,
  pembesaran,
  siapPanen,
  panen,
  selesai,
}

extension PeriodStatusLabel on PeriodStatus {
  String get label {
    switch (this) {
      case PeriodStatus.persiapan:
        return 'Persiapan';
      case PeriodStatus.menungguPenebaran:
        return 'Menunggu Penebaran';
      case PeriodStatus.pembesaran:
        return 'Pembesaran';
      case PeriodStatus.siapPanen:
        return 'Siap Panen';
      case PeriodStatus.panen:
        return 'Panen';
      case PeriodStatus.selesai:
        return 'Selesai';
    }
  }

  bool get isActiveCycle => this != PeriodStatus.selesai;

  bool get isStocked =>
      this == PeriodStatus.pembesaran ||
      this == PeriodStatus.siapPanen ||
      this == PeriodStatus.panen;
}

class HistoricalCorrection {
  final String id;
  final String reason;
  final String correctedBy;
  final DateTime correctedAt;
  final String summary;

  const HistoricalCorrection({
    required this.id,
    required this.reason,
    required this.correctedBy,
    required this.correctedAt,
    required this.summary,
  });
}

class CultivationPeriod {
  final String id;
  final String pondId;
  final String pondName;
  final int periodNumber;
  final PeriodStatus status;
  final DateTime plannedStockingDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final String seedSource;
  final int initialSeedCount;

  // Perhitungan populasi (ekor) dan berat (kg) disimpan terpisah
  final int estimatedFishCount;
  final double estimatedWeightKg;
  final double avgWeightGrams;
  final int totalAddedFishCount;
  final int totalMortalityCount;
  final double totalHarvestedWeightKg;
  final int totalHarvestedFishCount;

  final String additionNote;
  final String mortalityNote;
  final String harvestNote;
  final PondStatus healthStatus;
  final String createdBy;
  final DateTime createdAt;
  final String? closedBy;
  final DateTime? closedAt;
  final List<HistoricalCorrection> historicalCorrections;

  const CultivationPeriod({
    required this.id,
    required this.pondId,
    required this.pondName,
    required this.periodNumber,
    required this.status,
    required this.plannedStockingDate,
    this.startDate,
    this.endDate,
    required this.seedSource,
    required this.initialSeedCount,
    required this.estimatedFishCount,
    required this.estimatedWeightKg,
    required this.avgWeightGrams,
    this.totalAddedFishCount = 0,
    this.totalMortalityCount = 0,
    this.totalHarvestedWeightKg = 0,
    this.totalHarvestedFishCount = 0,
    required this.additionNote,
    required this.mortalityNote,
    required this.harvestNote,
    required this.healthStatus,
    required this.createdBy,
    required this.createdAt,
    this.closedBy,
    this.closedAt,
    this.historicalCorrections = const [],
  });

  int get cultureDays {
    if (startDate == null) return 0;
    final referenceEnd = endDate ?? DateTime.now();
    final diff = referenceEnd.difference(startDate!).inDays;
    return diff < 0 ? 0 : diff;
  }

  CultivationPeriod copyWith({
    PeriodStatus? status,
    DateTime? plannedStockingDate,
    DateTime? startDate,
    DateTime? endDate,
    String? seedSource,
    int? initialSeedCount,
    int? estimatedFishCount,
    double? estimatedWeightKg,
    double? avgWeightGrams,
    int? totalAddedFishCount,
    int? totalMortalityCount,
    double? totalHarvestedWeightKg,
    int? totalHarvestedFishCount,
    String? additionNote,
    String? mortalityNote,
    String? harvestNote,
    PondStatus? healthStatus,
    String? closedBy,
    DateTime? closedAt,
    List<HistoricalCorrection>? historicalCorrections,
  }) {
    return CultivationPeriod(
      id: id,
      pondId: pondId,
      pondName: pondName,
      periodNumber: periodNumber,
      status: status ?? this.status,
      plannedStockingDate: plannedStockingDate ?? this.plannedStockingDate,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      seedSource: seedSource ?? this.seedSource,
      initialSeedCount: initialSeedCount ?? this.initialSeedCount,
      estimatedFishCount: estimatedFishCount ?? this.estimatedFishCount,
      estimatedWeightKg: estimatedWeightKg ?? this.estimatedWeightKg,
      avgWeightGrams: avgWeightGrams ?? this.avgWeightGrams,
      totalAddedFishCount: totalAddedFishCount ?? this.totalAddedFishCount,
      totalMortalityCount: totalMortalityCount ?? this.totalMortalityCount,
      totalHarvestedWeightKg:
          totalHarvestedWeightKg ?? this.totalHarvestedWeightKg,
      totalHarvestedFishCount:
          totalHarvestedFishCount ?? this.totalHarvestedFishCount,
      additionNote: additionNote ?? this.additionNote,
      mortalityNote: mortalityNote ?? this.mortalityNote,
      harvestNote: harvestNote ?? this.harvestNote,
      healthStatus: healthStatus ?? this.healthStatus,
      createdBy: createdBy,
      createdAt: createdAt,
      closedBy: closedBy ?? this.closedBy,
      closedAt: closedAt ?? this.closedAt,
      historicalCorrections:
          historicalCorrections ?? this.historicalCorrections,
    );
  }
}
