import 'pond_model.dart';

class MonitoringRecord {
  final String id;
  final String pondId;
  final String pondName;
  final String periodId;
  final int periodNumber;
  final DateTime recordedAt;
  final String officerName;
  final double waterTempC;
  final double waterPh;
  final String waterCondition;
  final String waterCleanliness;
  final String fishActivity;
  final String fishAppetite;
  final String feedResponse;
  final String physicalCondition;
  final String symptoms;
  final String suspectedIssue;
  final int mortalityCount;
  final PondStatus resultStatus;
  final String notes;

  const MonitoringRecord({
    required this.id,
    required this.pondId,
    required this.pondName,
    required this.periodId,
    required this.periodNumber,
    required this.recordedAt,
    required this.officerName,
    required this.waterTempC,
    required this.waterPh,
    required this.waterCondition,
    required this.waterCleanliness,
    required this.fishActivity,
    required this.fishAppetite,
    required this.feedResponse,
    required this.physicalCondition,
    required this.symptoms,
    required this.suspectedIssue,
    required this.mortalityCount,
    required this.resultStatus,
    required this.notes,
  });

  MonitoringRecord copyWith({
    DateTime? recordedAt,
    double? waterTempC,
    double? waterPh,
    String? waterCondition,
    String? waterCleanliness,
    String? fishActivity,
    String? fishAppetite,
    String? feedResponse,
    String? physicalCondition,
    String? symptoms,
    String? suspectedIssue,
    int? mortalityCount,
    PondStatus? resultStatus,
    String? notes,
  }) {
    return MonitoringRecord(
      id: id,
      pondId: pondId,
      pondName: pondName,
      periodId: periodId,
      periodNumber: periodNumber,
      recordedAt: recordedAt ?? this.recordedAt,
      officerName: officerName,
      waterTempC: waterTempC ?? this.waterTempC,
      waterPh: waterPh ?? this.waterPh,
      waterCondition: waterCondition ?? this.waterCondition,
      waterCleanliness: waterCleanliness ?? this.waterCleanliness,
      fishActivity: fishActivity ?? this.fishActivity,
      fishAppetite: fishAppetite ?? this.fishAppetite,
      feedResponse: feedResponse ?? this.feedResponse,
      physicalCondition: physicalCondition ?? this.physicalCondition,
      symptoms: symptoms ?? this.symptoms,
      suspectedIssue: suspectedIssue ?? this.suspectedIssue,
      mortalityCount: mortalityCount ?? this.mortalityCount,
      resultStatus: resultStatus ?? this.resultStatus,
      notes: notes ?? this.notes,
    );
  }
}

typedef MonitoringRecordModel = MonitoringRecord;
