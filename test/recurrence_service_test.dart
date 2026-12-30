import 'package:dawaa_reminder/models/medication.dart';
import 'package:dawaa_reminder/services/recurrence_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final baseStart = DateTime(2026, 1, 1, 8, 0); // Thursday

  Medication buildMed({
    required RecurrenceType type,
    int? intervalHours,
    List<int> weekdays = const [],
    int? durationDays,
    DateTime? start,
  }) {
    return Medication(
      id: 1,
      name: 'Test Med',
      dose: '1 pill',
      recurrenceType: type,
      startDateTime: start ?? baseStart,
      intervalHours: intervalHours,
      weekdays: weekdays,
      durationDays: durationDays,
      createdAt: baseStart,
    );
  }

  group('RecurrenceService - all 7 types', () {
    test('1. dailyAtTime schedules once per day at exact hour/minute', () {
      final med = buildMed(type: RecurrenceType.dailyAtTime);
      expect(
        RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 1)),
        [DateTime(2026, 1, 1, 8, 0)],
      );
      expect(
        RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 10)),
        [DateTime(2026, 1, 10, 8, 0)],
      );
      expect(
        RecurrenceService.getDosesForDate(med, DateTime(2025, 12, 31)),
        isEmpty,
      );
    });

    test('2. every24Hours repeats every 24h from first dose', () {
      final med = buildMed(type: RecurrenceType.every24Hours);
      expect(
        RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 3)),
        [DateTime(2026, 1, 3, 8, 0)],
      );
    });

    test('3. everyNHours (8h) generates 3 doses per day starting from 8:00', () {
      final med = buildMed(type: RecurrenceType.everyNHours, intervalHours: 8);
      expect(
        RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 1)),
        [
          DateTime(2026, 1, 1, 8, 0),
          DateTime(2026, 1, 1, 16, 0),
        ],
      );
      expect(
        RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 2)),
        [
          DateTime(2026, 1, 2, 0, 0),
          DateTime(2026, 1, 2, 8, 0),
          DateTime(2026, 1, 2, 16, 0),
        ],
      );
    });

    test('4. everyOtherDay fires on day 0, 2, 4 and skips day 1, 3', () {
      final med = buildMed(type: RecurrenceType.everyOtherDay);
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 1)), hasLength(1));
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 2)), isEmpty);
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 3)), hasLength(1));
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 4)), isEmpty);
    });

    test('5. specificDaysOfWeek fires only on chosen weekdays', () {
      final med = buildMed(
        type: RecurrenceType.specificDaysOfWeek,
        weekdays: [DateTime.saturday, DateTime.monday, DateTime.wednesday],
      );
      // 2026-01-01 is Thursday (skipped)
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 1)), isEmpty);
      // 2026-01-03 is Saturday (included)
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 3)), hasLength(1));
      // 2026-01-05 is Monday (included)
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 5)), hasLength(1));
    });

    test('6. once fires strictly on the start date only', () {
      final med = buildMed(type: RecurrenceType.once);
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 1)), hasLength(1));
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 2)), isEmpty);
    });

    test('7. limitedDuration (7 days) stops automatically after day 7', () {
      final med = buildMed(
        type: RecurrenceType.limitedDuration,
        durationDays: 7,
      );
      // Day 1 (inclusive) and Day 7 (inclusive)
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 1)), hasLength(1));
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 7)), hasLength(1));
      // Day 8 stops automatically
      expect(RecurrenceService.getDosesForDate(med, DateTime(2026, 1, 8)), isEmpty);
    });
  });
}
