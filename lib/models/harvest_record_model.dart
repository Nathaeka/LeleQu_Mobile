enum HarvestType {
  partial,
  full,
}

extension HarvestTypeLabel on HarvestType {
  String get label {
    switch (this) {
      case HarvestType.partial:
        return 'Panen Sebagian';
      case HarvestType.full:
        return 'Panen Seluruhnya';
    }
  }
}

enum HarvestConfirmationStatus {
  pendingConfirmation,
  confirmed,
}

extension HarvestConfirmationStatusLabel on HarvestConfirmationStatus {
  String get label {
    switch (this) {
      case HarvestConfirmationStatus.pendingConfirmation:
        return 'Menunggu Konfirmasi';
      case HarvestConfirmationStatus.confirmed:
        return 'Dikonfirmasi';
    }
  }
}

class HarvestRecord {
  final String id;
  final String pondId;
  final String pondName;
  final String periodId;
  final int periodNumber;
  final HarvestType harvestType;
  final DateTime harvestDate;
  final int? fishCount;
  final double weightKg;
  final String officerName;
  final String notes;
  final HarvestConfirmationStatus confirmationStatus;
  final String? confirmedBy;
  final DateTime? confirmedAt;
  final String? stockMovementId;

  const HarvestRecord({
    required this.id,
    required this.pondId,
    required this.pondName,
    required this.periodId,
    required this.periodNumber,
    required this.harvestType,
    required this.harvestDate,
    this.fishCount,
    required this.weightKg,
    required this.officerName,
    required this.notes,
    required this.confirmationStatus,
    this.confirmedBy,
    this.confirmedAt,
    this.stockMovementId,
  });

  HarvestRecord copyWith({
    HarvestConfirmationStatus? confirmationStatus,
    String? confirmedBy,
    DateTime? confirmedAt,
    String? stockMovementId,
  }) {
    return HarvestRecord(
      id: id,
      pondId: pondId,
      pondName: pondName,
      periodId: periodId,
      periodNumber: periodNumber,
      harvestType: harvestType,
      harvestDate: harvestDate,
      fishCount: fishCount,
      weightKg: weightKg,
      officerName: officerName,
      notes: notes,
      confirmationStatus: confirmationStatus ?? this.confirmationStatus,
      confirmedBy: confirmedBy ?? this.confirmedBy,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      stockMovementId: stockMovementId ?? this.stockMovementId,
    );
  }
}
