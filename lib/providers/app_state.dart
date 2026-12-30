import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';
import '../models/app_settings.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/recurrence_service.dart';

/// Represents one scheduled dose item shown on the Home screen.
class TodayDoseItem {
  final Medication medication;
  final DateTime scheduledTime;
  final DoseStatus status;
  final DateTime? actionTime;

  const TodayDoseItem({
    required this.medication,
    required this.scheduledTime,
    required this.status,
    this.actionTime,
  });

  bool get isCompleted =>
      status == DoseStatus.taken ||
      status == DoseStatus.late ||
      status == DoseStatus.skipped;
}

/// Central ChangeNotifier coordinating local DB, settings, recurrence, and notifications.
class AppState extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final NotificationService _notifs = NotificationService.instance;

  bool isLoading = true;
  AppSettings settings = const AppSettings();
  List<Medication> medications = [];
  List<TodayDoseItem> todayDoses = [];
  List<DoseLog> allLogs = [];

  AppStrings get strings => AppStrings(settings.languageCode);

  Future<void> initialize() async {
    await _loadSettings();
    await _notifs.initialize(
      onActionCompleted: () {
        refreshData();
      },
    );
    await refreshData();
    isLoading = false;
    notifyListeners();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    settings = AppSettings(
      soundEnabled: prefs.getBool('sound_enabled') ?? true,
      vibrationEnabled: prefs.getBool('vibration_enabled') ?? true,
      languageCode: prefs.getString('language_code') ?? 'ar',
    );
  }

  Future<void> updateSettings(AppSettings updated) async {
    settings = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', updated.soundEnabled);
    await prefs.setBool('vibration_enabled', updated.vibrationEnabled);
    await prefs.setString('language_code', updated.languageCode);

    // Reschedule active notifications with updated sound/vibration/language.
    for (final med in medications) {
      if (med.isActive) {
        await _notifs.scheduleMedicationReminders(med, settings);
      }
    }
    notifyListeners();
  }

  Future<void> refreshData() async {
    medications = await _db.getAllMedications();
    final now = DateTime.now();
    final todayLogs = await _db.getLogsForDate(now);

    final logIndex = <String, DoseLog>{};
    for (final log in todayLogs) {
      logIndex['${log.medicationId}|${log.scheduledTime.toIso8601String()}'] =
          log;
    }

    final items = <TodayDoseItem>[];
    for (final med in medications) {
      if (!med.isActive || med.id == null) continue;
      final times = RecurrenceService.getDosesForDate(med, now);
      for (final time in times) {
        final key = '${med.id}|${time.toIso8601String()}';
        final existing = logIndex[key];

        DoseStatus status;
        if (existing != null) {
          status = existing.status;
        } else if (now.difference(time).inMinutes > 120) {
          // Record as missed in history after 2 hours with no action.
          status = DoseStatus.missed;
          await _db.upsertDoseLog(
            DoseLog(
              medicationId: med.id!,
              medicationName: med.name,
              dose: med.dose,
              scheduledTime: time,
              status: DoseStatus.missed,
              actionTime: null,
            ),
          );
        } else {
          status = DoseStatus.pending;
        }

        items.add(
          TodayDoseItem(
            medication: med,
            scheduledTime: time,
            status: status,
            actionTime: existing?.actionTime,
          ),
        );
      }
    }

    items.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    todayDoses = items;
    allLogs = await _db.getAllLogs();
    notifyListeners();
  }

  Future<void> saveMedication(Medication med) async {
    Medication saved;
    if (med.id == null) {
      final id = await _db.insertMedication(med);
      saved = med.copyWith(id: id);
    } else {
      await _db.updateMedication(med);
      saved = med;
    }
    await _notifs.scheduleMedicationReminders(saved, settings);
    await refreshData();
  }

  Future<void> deleteMedication(int id) async {
    await _notifs.cancelMedicationReminders(id);
    await _db.deleteMedication(id);
    await refreshData();
  }

  Future<void> markTaken(TodayDoseItem item) async {
    final medId = item.medication.id;
    if (medId == null) return;

    final now = DateTime.now();
    final isLate = now.difference(item.scheduledTime).inMinutes > 30;
    await _notifs.cancelDoseAlerts(medId, item.scheduledTime);

    await _db.upsertDoseLog(
      DoseLog(
        medicationId: medId,
        medicationName: item.medication.name,
        dose: item.medication.dose,
        scheduledTime: item.scheduledTime,
        status: isLate ? DoseStatus.late : DoseStatus.taken,
        actionTime: now,
      ),
    );
    await refreshData();
  }

  Future<void> markSkipped(TodayDoseItem item) async {
    final medId = item.medication.id;
    if (medId == null) return;

    await _notifs.cancelDoseAlerts(medId, item.scheduledTime);
    await _db.upsertDoseLog(
      DoseLog(
        medicationId: medId,
        medicationName: item.medication.name,
        dose: item.medication.dose,
        scheduledTime: item.scheduledTime,
        status: DoseStatus.skipped,
        actionTime: DateTime.now(),
      ),
    );
    await refreshData();
  }

  Future<void> snoozeDose(TodayDoseItem item) async {
    final medId = item.medication.id;
    if (medId == null) return;

    await _notifs.cancelDoseAlerts(medId, item.scheduledTime);
    await _notifs.scheduleSnooze(
      medicationId: medId,
      medicationName: item.medication.name,
      dose: item.medication.dose,
      notes: item.medication.notes,
      originalScheduledTime: item.scheduledTime,
      settings: settings,
    );
    notifyListeners();
  }

  Future<void> sendTestNotification() async {
    await _notifs.showTestNotification(settings);
  }

  int get takenTodayCount => todayDoses
      .where((d) => d.status == DoseStatus.taken || d.status == DoseStatus.late)
      .length;

  int get remainingTodayCount =>
      todayDoses.where((d) => d.status == DoseStatus.pending).length;

  double get adherencePercentage {
    final tracked = allLogs
        .where((l) => l.status != DoseStatus.pending && l.status != DoseStatus.skipped)
        .toList();
    if (tracked.isEmpty) return 0;
    final done = tracked
        .where((l) => l.status == DoseStatus.taken || l.status == DoseStatus.late)
        .length;
    return (done / tracked.length) * 100;
  }
}
