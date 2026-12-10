enum PondStatus {
  normal,
  attention,
  critical,
}

extension PondStatusLabel on PondStatus {
  String get label {
    switch (this) {
      case PondStatus.normal:
        return 'Normal';
      case PondStatus.attention:
        return 'Perlu Perhatian';
      case PondStatus.critical:
        return 'Kritis';
    }
  }
}

enum PondOperationalStatus {
  aktif,
  pascaPanen,
  persiapan,
  nonaktif,
}

extension PondOperationalStatusLabel on PondOperationalStatus {
  String get label {
    switch (this) {
      case PondOperationalStatus.aktif:
        return 'Aktif';
      case PondOperationalStatus.pascaPanen:
        return 'Pasca Panen';
      case PondOperationalStatus.persiapan:
        return 'Persiapan';
      case PondOperationalStatus.nonaktif:
        return 'Nonaktif';
    }
  }
}

enum PondCategory {
  siapPanen,
  pembesaran,
  karantina,
}

extension PondCategoryLabel on PondCategory {
  String get label {
    switch (this) {
      case PondCategory.siapPanen:
        return 'Siap Panen';
      case PondCategory.pembesaran:
        return 'Pembesaran';
      case PondCategory.karantina:
        return 'Karantina';
    }
  }
}

class Pond {
  final String id;
  final String code;
  final String name;
  final String type;
  final String location;
  final PondCategory category;
  final double maxCapacityKg;
  final PondOperationalStatus operationalStatus;
  final String? activePeriodId;
  final PondStatus status;

  // Snapshot kesehatan & kondisi air manual terbaru (tanpa DO dan tanpa Amonia)
  final String fishActivity;
  final String fishAppetite;
  final String feedResponse;
  final String physicalCondition;
  final String symptoms;
  final String suspectedIssue;
  final String healthSummaryNote;

  final double waterTempC;
  final double waterPh;
  final String waterClarity;
  final String waterCleanliness;
  final String waterNote;

  final DateTime lastMonitoredAt;
  final String lastMonitoredBy;

  const Pond({
    required this.id,
    required this.code,
    required this.name,
    this.type = 'Bioflok',
    required this.location,
    required this.category,
    required this.maxCapacityKg,
    required this.operationalStatus,
    this.activePeriodId,
    required this.status,
    required this.fishActivity,
    required this.fishAppetite,
    required this.feedResponse,
    required this.physicalCondition,
    required this.symptoms,
    required this.suspectedIssue,
    required this.healthSummaryNote,
    required this.waterTempC,
    required this.waterPh,
    required this.waterClarity,
    required this.waterCleanliness,
    required this.waterNote,
    required this.lastMonitoredAt,
    required this.lastMonitoredBy,
  });

  Pond copyWith({
    String? code,
    String? name,
    String? type,
    String? location,
    PondCategory? category,
    double? maxCapacityKg,
    PondOperationalStatus? operationalStatus,
    String? activePeriodId,
    bool clearActivePeriodId = false,
    PondStatus? status,
    String? fishActivity,
    String? fishAppetite,
    String? feedResponse,
    String? physicalCondition,
    String? symptoms,
    String? suspectedIssue,
    String? healthSummaryNote,
    double? waterTempC,
    double? waterPh,
    String? waterClarity,
    String? waterCleanliness,
    String? waterNote,
    DateTime? lastMonitoredAt,
    String? lastMonitoredBy,
  }) {
    return Pond(
      id: id,
      code: code ?? this.code,
      name: name ?? this.name,
      type: type ?? this.type,
      location: location ?? this.location,
      category: category ?? this.category,
      maxCapacityKg: maxCapacityKg ?? this.maxCapacityKg,
      operationalStatus: operationalStatus ?? this.operationalStatus,
      activePeriodId:
          clearActivePeriodId ? null : (activePeriodId ?? this.activePeriodId),
      status: status ?? this.status,
      fishActivity: fishActivity ?? this.fishActivity,
      fishAppetite: fishAppetite ?? this.fishAppetite,
      feedResponse: feedResponse ?? this.feedResponse,
      physicalCondition: physicalCondition ?? this.physicalCondition,
      symptoms: symptoms ?? this.symptoms,
      suspectedIssue: suspectedIssue ?? this.suspectedIssue,
      healthSummaryNote: healthSummaryNote ?? this.healthSummaryNote,
      waterTempC: waterTempC ?? this.waterTempC,
      waterPh: waterPh ?? this.waterPh,
      waterClarity: waterClarity ?? this.waterClarity,
      waterCleanliness: waterCleanliness ?? this.waterCleanliness,
      waterNote: waterNote ?? this.waterNote,
      lastMonitoredAt: lastMonitoredAt ?? this.lastMonitoredAt,
      lastMonitoredBy: lastMonitoredBy ?? this.lastMonitoredBy,
    );
  }
}

typedef PondModel = Pond;
