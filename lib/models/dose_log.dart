enum DoseStatus {
  /// Not yet acted upon and still before/near scheduled time.
  pending,

  /// Taken on time (within 30 minutes after scheduled time).
  taken,

  /// Taken late (more than 30 minutes after scheduled time).
  late,

  /// Never taken and past the grace window.
  missed,

  /// Explicitly skipped by the user.
  skipped,
}

extension DoseStatusX on DoseStatus {
  String get storageKey => name;

  static DoseStatus fromStorageKey(String? key) {
    return DoseStatus.values.firstWhere(
      (e) => e.name == key,
      orElse: () => DoseStatus.pending,
    );
  }
}

class DoseLog {
  final int? id;
  final int medicationId;
  final String medicationName;
  final String dose;
  final DateTime scheduledTime;
  final DoseStatus status;
  final DateTime? actionTime;

  const DoseLog({
    this.id,
    required this.medicationId,
    required this.medicationName,
    required this.dose,
    required this.scheduledTime,
    required this.status,
    this.actionTime,
  });

  DoseLog copyWith({
    int? id,
    int? medicationId,
    String? medicationName,
    String? dose,
    DateTime? scheduledTime,
    DoseStatus? status,
    DateTime? actionTime,
  }) {
    return DoseLog(
      id: id ?? this.id,
      medicationId: medicationId ?? this.medicationId,
      medicationName: medicationName ?? this.medicationName,
      dose: dose ?? this.dose,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      actionTime: actionTime ?? this.actionTime,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'medication_id': medicationId,
      'medication_name': medicationName,
      'dose': dose,
      'scheduled_time': scheduledTime.toIso8601String(),
      'status': status.storageKey,
      'action_time': actionTime?.toIso8601String(),
    };
  }

  factory DoseLog.fromMap(Map<String, dynamic> map) {
    return DoseLog(
      id: map['id'] as int?,
      medicationId: map['medication_id'] as int,
      medicationName: map['medication_name'] as String,
      dose: map['dose'] as String,
      scheduledTime: DateTime.parse(map['scheduled_time'] as String),
      status: DoseStatusX.fromStorageKey(map['status'] as String?),
      actionTime: map['action_time'] != null
          ? DateTime.parse(map['action_time'] as String)
          : null,
    );
  }
}
