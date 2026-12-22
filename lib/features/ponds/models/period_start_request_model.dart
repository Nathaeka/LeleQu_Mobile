enum PeriodRequestStatus {
  pending,
  approved,
  rejected,
}

extension PeriodRequestStatusLabel on PeriodRequestStatus {
  String get label {
    switch (this) {
      case PeriodRequestStatus.pending:
        return 'Menunggu Persetujuan';
      case PeriodRequestStatus.approved:
        return 'Disetujui';
      case PeriodRequestStatus.rejected:
        return 'Ditolak';
    }
  }
}

class PeriodStartRequest {
  final String id;
  final String pondId;
  final String pondName;
  final int proposedPeriodNumber;
  final int seedCount;
  final double initialWeightKg;
  final DateTime plannedStockingDate;
  final String seedSource;
  final String notes;
  final String requestedBy;
  final DateTime requestedAt;
  final PeriodRequestStatus status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNote;
  final String? createdPeriodId;

  const PeriodStartRequest({
    required this.id,
    required this.pondId,
    required this.pondName,
    required this.proposedPeriodNumber,
    required this.seedCount,
    required this.initialWeightKg,
    required this.plannedStockingDate,
    required this.seedSource,
    required this.notes,
    required this.requestedBy,
    required this.requestedAt,
    required this.status,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNote,
    this.createdPeriodId,
  });

  PeriodStartRequest copyWith({
    PeriodRequestStatus? status,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? reviewNote,
    String? createdPeriodId,
  }) {
    return PeriodStartRequest(
      id: id,
      pondId: pondId,
      pondName: pondName,
      proposedPeriodNumber: proposedPeriodNumber,
      seedCount: seedCount,
      initialWeightKg: initialWeightKg,
      plannedStockingDate: plannedStockingDate,
      seedSource: seedSource,
      notes: notes,
      requestedBy: requestedBy,
      requestedAt: requestedAt,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewNote: reviewNote ?? this.reviewNote,
      createdPeriodId: createdPeriodId ?? this.createdPeriodId,
    );
  }
}
