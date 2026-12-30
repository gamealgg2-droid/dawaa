import '../models/medication.dart';

/// Pure Dart calculation engine supporting ALL 7 medication recurrence types.
class RecurrenceService {
  /// Returns the inclusive end boundary DateTime if [med] has a duration limit,
  /// otherwise null.
  static DateTime? getEndBoundary(Medication med) {
    final days = med.durationDays;
    if (days == null || days <= 0) return null;
    final startDay = DateTime(
      med.startDateTime.year,
      med.startDateTime.month,
      med.startDateTime.day,
    );
    // Duration of N days includes start day through start day + (N - 1).
    return DateTime(
      startDay.year,
      startDay.month,
      startDay.day + days - 1,
      23,
      59,
      59,
    );
  }

  /// Computes every scheduled dose time for [med] that falls on [date].
  /// Returns times sorted chronologically.
  static List<DateTime> getDosesForDate(Medication med, DateTime date) {
    if (!med.isActive) return const [];

    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = DateTime(date.year, date.month, date.day, 23, 59, 59);
    final startDay = DateTime(
      med.startDateTime.year,
      med.startDateTime.month,
      med.startDateTime.day,
    );

    if (dayStart.isBefore(startDay)) return const [];

    final endBoundary = getEndBoundary(med);
    if (endBoundary != null && dayStart.isAfter(endBoundary)) return const [];

    final hour = med.startDateTime.hour;
    final minute = med.startDateTime.minute;
    final atStartTime = DateTime(date.year, date.month, date.day, hour, minute);

    switch (med.recurrenceType) {
      case RecurrenceType.dailyAtTime:
      case RecurrenceType.limitedDuration:
        return [atStartTime];

      case RecurrenceType.every24Hours:
        return _occurrencesByHours(
          firstDose: med.startDateTime,
          intervalHours: 24,
          rangeStart: dayStart,
          rangeEnd: endBoundary != null && endBoundary.isBefore(dayEnd)
              ? endBoundary
              : dayEnd,
        );

      case RecurrenceType.everyNHours:
        final hours = (med.intervalHours ?? 8).clamp(1, 168);
        return _occurrencesByHours(
          firstDose: med.startDateTime,
          intervalHours: hours,
          rangeStart: dayStart,
          rangeEnd: endBoundary != null && endBoundary.isBefore(dayEnd)
              ? endBoundary
              : dayEnd,
        );

      case RecurrenceType.everyOtherDay:
        final diffDays = dayStart.difference(startDay).inDays;
        if (diffDays % 2 == 0) {
          return [atStartTime];
        }
        return const [];

      case RecurrenceType.specificDaysOfWeek:
        if (med.weekdays.contains(dayStart.weekday)) {
          return [atStartTime];
        }
        return const [];

      case RecurrenceType.once:
        if (dayStart.year == startDay.year &&
            dayStart.month == startDay.month &&
            dayStart.day == startDay.day) {
          return [med.startDateTime];
        }
        return const [];
    }
  }

  /// Returns upcoming scheduled dose times for [med] between [from] and
  /// `from + daysAhead`, capped at [maxCount] notifications so we stay well
  /// within Android/iOS OS pending-notification limits.
  static List<DateTime> getUpcomingDoses(
    Medication med, {
    required DateTime from,
    int daysAhead = 14,
    int maxCount = 30,
  }) {
    if (!med.isActive) return const [];

    final result = <DateTime>[];
    final startDay = DateTime(from.year, from.month, from.day);

    for (var offset = 0; offset <= daysAhead; offset++) {
      final day = startDay.add(Duration(days: offset));
      final doses = getDosesForDate(med, day);
      for (final doseTime in doses) {
        if (doseTime.isAfter(from)) {
          result.add(doseTime);
          if (result.length >= maxCount) return result;
        }
      }
    }

    return result;
  }

  static List<DateTime> _occurrencesByHours({
    required DateTime firstDose,
    required int intervalHours,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    if (firstDose.isAfter(rangeEnd)) return const [];

    final result = <DateTime>[];
    final interval = Duration(hours: intervalHours);

    DateTime current = firstDose;
    if (current.isBefore(rangeStart)) {
      final elapsedHours = rangeStart.difference(current).inHours;
      final stepsToSkip = (elapsedHours / intervalHours).floor();
      current = current.add(Duration(hours: stepsToSkip * intervalHours));
      while (current.isBefore(rangeStart)) {
        current = current.add(interval);
      }
    }

    while (!current.isAfter(rangeEnd)) {
      result.add(current);
      current = current.add(interval);
    }

    return result;
  }
}
