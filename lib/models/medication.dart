/// All 7 supported recurrence patterns requested by the user.
enum RecurrenceType {
  /// يومياً في وقت محدد
  dailyAtTime,

  /// كل 24 ساعة من وقت أول جرعة
  every24Hours,

  /// كل 8 ساعات / كل 12 ساعة / عدد ساعات يحدده المستخدم
  everyNHours,

  /// يوم ويوم لا (يوم بعد يوم)
  everyOtherDay,

  /// أيام محددة في الأسبوع (السبت، الاثنين، الأربعاء...)
  specificDaysOfWeek,

  /// مرة واحدة فقط
  once,

  /// لمدة محددة (مثلاً لمدة 7 أيام ثم يتوقف تلقائياً)
  limitedDuration,
}

extension RecurrenceTypeX on RecurrenceType {
  String get storageKey => name;

  static RecurrenceType fromStorageKey(String? key) {
    return RecurrenceType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => RecurrenceType.dailyAtTime,
    );
  }
}

class Medication {
  final int? id;
  final String name;
  final String dose;
  final String? notes;
  final String? imagePath;
  final RecurrenceType recurrenceType;

  /// Exact DateTime of the very first dose (date + hour + minute).
  final DateTime startDateTime;

  /// Used when [recurrenceType] == [RecurrenceType.everyNHours].
  final int? intervalHours;

  /// Weekdays (DateTime.monday=1 .. DateTime.sunday=7)
  /// used when [recurrenceType] == [RecurrenceType.specificDaysOfWeek].
  final List<int> weekdays;

  /// Optional auto-stop duration in days (required for [RecurrenceType.limitedDuration]).
  final int? durationDays;

  final bool isActive;
  final DateTime createdAt;

  const Medication({
    this.id,
    required this.name,
    required this.dose,
    this.notes,
    this.imagePath,
    required this.recurrenceType,
    required this.startDateTime,
    this.intervalHours,
    this.weekdays = const [],
    this.durationDays,
    this.isActive = true,
    required this.createdAt,
  });

  Medication copyWith({
    int? id,
    String? name,
    String? dose,
    String? notes,
    String? imagePath,
    bool clearImage = false,
    RecurrenceType? recurrenceType,
    DateTime? startDateTime,
    int? intervalHours,
    List<int>? weekdays,
    int? durationDays,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      notes: notes ?? this.notes,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      recurrenceType: recurrenceType ?? this.recurrenceType,
      startDateTime: startDateTime ?? this.startDateTime,
      intervalHours: intervalHours ?? this.intervalHours,
      weekdays: weekdays ?? this.weekdays,
      durationDays: durationDays ?? this.durationDays,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'dose': dose,
      'notes': notes,
      'image_path': imagePath,
      'recurrence_type': recurrenceType.storageKey,
      'start_date_time': startDateTime.toIso8601String(),
      'interval_hours': intervalHours,
      'weekdays': weekdays.join(','),
      'duration_days': durationDays,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    final weekdaysRaw = (map['weekdays'] as String? ?? '').trim();
    final parsedWeekdays = weekdaysRaw.isEmpty
        ? <int>[]
        : weekdaysRaw
            .split(',')
            .map((s) => int.tryParse(s.trim()))
            .whereType<int>()
            .toList();

    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,
      dose: map['dose'] as String,
      notes: map['notes'] as String?,
      imagePath: map['image_path'] as String?,
      recurrenceType: RecurrenceTypeX.fromStorageKey(
        map['recurrence_type'] as String?,
      ),
      startDateTime: DateTime.parse(map['start_date_time'] as String),
      intervalHours: map['interval_hours'] as int?,
      weekdays: parsedWeekdays,
      durationDays: map['duration_days'] as int?,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
