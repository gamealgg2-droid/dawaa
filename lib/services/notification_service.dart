import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_strings.dart';
import '../models/app_settings.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';
import 'database_service.dart';
import 'recurrence_service.dart';

const String actionTakenId = 'action_taken';
const String actionSnoozeId = 'action_snooze';
const String actionSkipId = 'action_skip';

/// Handles background notification button taps even when the app is closed.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await NotificationService.instance.handleActionResponse(response);
}

/// Manages real local notifications with sound, vibration, exact alarms,
/// interactive action buttons, 10-minute snooze, and 15-minute auto-repeat.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  VoidCallback? onActionCompleted;

  bool _initialized = false;

  Future<void> initialize({VoidCallback? onActionCompleted}) async {
    this.onActionCompleted = onActionCompleted;
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: (response) async {
        await handleActionResponse(response);
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await requestPermissions();
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();

    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosImpl?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// Generates a stable positive notification ID for a medication dose slot.
  int _buildNotificationId(int medId, int slotIndex, {required bool isRepeat}) {
    // Reserves IDs in range [medId * 1000, medId * 1000 + 999]
    final base = medId * 1000 + (slotIndex * 2);
    return isRepeat ? base + 1 : base;
  }

  int _snoozeNotificationId(int medId, DateTime scheduledTime) {
    return (medId * 1000 + 900 + (scheduledTime.hour * 60 + scheduledTime.minute) % 90);
  }

  String _channelId(AppSettings settings) {
    return 'med_alarm_s${settings.soundEnabled ? 1 : 0}_v${settings.vibrationEnabled ? 1 : 0}';
  }

  NotificationDetails _buildDetails(AppSettings settings) {
    final strings = AppStrings(settings.languageCode);
    final vibrationPattern = Int64List.fromList([0, 600, 300, 600, 300, 600]);

    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId(settings),
        strings.notifChannelName,
        channelDescription: strings.notifChannelDesc,
        importance: Importance.max,
        priority: Priority.max,
        playSound: settings.soundEnabled,
        enableVibration: settings.vibrationEnabled,
        vibrationPattern: settings.vibrationEnabled ? vibrationPattern : null,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        autoCancel: true,
        ongoing: false,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            actionTakenId,
            strings.actionTaken,
            showsUserInterface: false,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            actionSnoozeId,
            strings.actionSnooze,
            showsUserInterface: false,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            actionSkipId,
            strings.actionSkip,
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: settings.soundEnabled,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

  /// Schedules upcoming notifications for a single medication, plus a
  /// 15-minute auto-repeat alert for each dose in case the user doesn't respond.
  Future<void> scheduleMedicationReminders(
    Medication med,
    AppSettings settings,
  ) async {
    final medId = med.id;
    if (medId == null) return;

    await cancelMedicationReminders(medId);
    if (!med.isActive) return;

    final strings = AppStrings(settings.languageCode);
    final now = DateTime.now();
    final upcoming = RecurrenceService.getUpcomingDoses(
      med,
      from: now,
      daysAhead: 14,
      maxCount: 25,
    );

    final details = _buildDetails(settings);

    for (var i = 0; i < upcoming.length; i++) {
      final scheduledTime = upcoming[i];
      final mainId = _buildNotificationId(medId, i, isRepeat: false);
      final repeatId = _buildNotificationId(medId, i, isRepeat: true);

      final payload = jsonEncode({
        'medicationId': medId,
        'medicationName': med.name,
        'dose': med.dose,
        'notes': med.notes ?? '',
        'scheduledTime': scheduledTime.toIso8601String(),
        'repeatNotificationId': repeatId,
        'mainNotificationId': mainId,
      });

      final tzScheduled = tz.TZDateTime.from(scheduledTime, tz.local);

      await _plugin.zonedSchedule(
        mainId,
        strings.notifTitle(med.name),
        strings.notifBody(med.dose, med.notes),
        tzScheduled,
        details,
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      // Schedule automatic repeat 15 minutes later if unanswered.
      final repeatTime =
          scheduledTime.add(Duration(minutes: settings.autoRepeatMinutes));
      final tzRepeat = tz.TZDateTime.from(repeatTime, tz.local);

      await _plugin.zonedSchedule(
        repeatId,
        strings.notifRepeatTitle(med.name),
        strings.notifBody(med.dose, med.notes),
        tzRepeat,
        details,
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// Cancels all pending reminders for a medication.
  Future<void> cancelMedicationReminders(int medId) async {
    for (var i = 0; i < 60; i++) {
      await _plugin.cancel(_buildNotificationId(medId, i, isRepeat: false));
      await _plugin.cancel(_buildNotificationId(medId, i, isRepeat: true));
    }
  }

  /// Cancels the 15-minute auto-repeat alert for a specific dose once the
  /// user responds in-app or via notification button.
  Future<void> cancelDoseAlerts(int medId, DateTime scheduledTime) async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final req in pending) {
      final raw = req.payload;
      if (raw == null) continue;
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        if (data['medicationId'] == medId &&
            data['scheduledTime'] == scheduledTime.toIso8601String()) {
          await _plugin.cancel(req.id);
        }
      } catch (_) {}
    }
  }

  /// Schedules a 10-minute snooze notification for a dose.
  Future<void> scheduleSnooze({
    required int medicationId,
    required String medicationName,
    required String dose,
    required String? notes,
    required DateTime originalScheduledTime,
    required AppSettings settings,
  }) async {
    final strings = AppStrings(settings.languageCode);
    final snoozeTime =
        DateTime.now().add(Duration(minutes: settings.snoozeMinutes));
    final snoozeId = _snoozeNotificationId(medicationId, originalScheduledTime);

    final payload = jsonEncode({
      'medicationId': medicationId,
      'medicationName': medicationName,
      'dose': dose,
      'notes': notes ?? '',
      'scheduledTime': originalScheduledTime.toIso8601String(),
      'repeatNotificationId': null,
      'mainNotificationId': snoozeId,
    });

    await _plugin.zonedSchedule(
      snoozeId,
      strings.notifRepeatTitle(medicationName),
      strings.notifBody(dose, notes),
      tz.TZDateTime.from(snoozeTime, tz.local),
      _buildDetails(settings),
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Sends an immediate test notification so the user can verify sound/vibration.
  Future<void> showTestNotification(AppSettings settings) async {
    final strings = AppStrings(settings.languageCode);
    await _plugin.show(
      999999,
      strings.notifTitle(strings.isArabic ? 'دواء تجريبي' : 'Test Medication'),
      strings.notifBody(
        strings.isArabic ? 'حبة واحدة' : '1 pill',
        strings.isArabic ? 'التنبيه يعمل بنجاح!' : 'Notifications work!',
      ),
      _buildDetails(settings),
    );
  }

  /// Processes action button taps (Taken / Snooze / Skip) from foreground or background.
  Future<void> handleActionResponse(NotificationResponse response) async {
    final payloadRaw = response.payload;
    if (payloadRaw == null || payloadRaw.isEmpty) return;

    Map<String, dynamic> data;
    try {
      data = jsonDecode(payloadRaw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final actionId = response.actionId;
    final medId = data['medicationId'] as int?;
    final medName = data['medicationName'] as String? ?? '';
    final dose = data['dose'] as String? ?? '';
    final notes = data['notes'] as String?;
    final scheduledStr = data['scheduledTime'] as String?;
    final repeatId = data['repeatNotificationId'] as int?;

    if (medId == null || scheduledStr == null) return;
    final scheduledTime = DateTime.parse(scheduledStr);
    final now = DateTime.now();

    // Load latest settings from SharedPreferences (works in background isolate too).
    final prefs = await SharedPreferences.getInstance();
    final settings = AppSettings(
      soundEnabled: prefs.getBool('sound_enabled') ?? true,
      vibrationEnabled: prefs.getBool('vibration_enabled') ?? true,
      languageCode: prefs.getString('language_code') ?? 'ar',
    );

    if (actionId == actionTakenId) {
      if (repeatId != null) await _plugin.cancel(repeatId);
      final isLate = now.difference(scheduledTime).inMinutes > 30;
      await DatabaseService.instance.upsertDoseLog(
        DoseLog(
          medicationId: medId,
          medicationName: medName,
          dose: dose,
          scheduledTime: scheduledTime,
          status: isLate ? DoseStatus.late : DoseStatus.taken,
          actionTime: now,
        ),
      );
      onActionCompleted?.call();
    } else if (actionId == actionSkipId) {
      if (repeatId != null) await _plugin.cancel(repeatId);
      await DatabaseService.instance.upsertDoseLog(
        DoseLog(
          medicationId: medId,
          medicationName: medName,
          dose: dose,
          scheduledTime: scheduledTime,
          status: DoseStatus.skipped,
          actionTime: now,
        ),
      );
      onActionCompleted?.call();
    } else if (actionId == actionSnoozeId) {
      if (repeatId != null) await _plugin.cancel(repeatId);
      await scheduleSnooze(
        medicationId: medId,
        medicationName: medName,
        dose: dose,
        notes: notes,
        originalScheduledTime: scheduledTime,
        settings: settings,
      );
      onActionCompleted?.call();
    }
  }
}
