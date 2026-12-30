/// Simple built-in localization supporting Arabic (RTL) and English (LTR)
/// without requiring any code generation step.
class AppStrings {
  final String languageCode;

  const AppStrings(this.languageCode);

  bool get isArabic => languageCode == 'ar';

  String get appTitle => isArabic ? 'مُذكّر الدواء' : 'Medication Reminder';

  // Bottom Navigation
  String get navHome => isArabic ? 'اليوم' : 'Today';
  String get navLog => isArabic ? 'السجل' : 'History';
  String get navSettings => isArabic ? 'الإعدادات' : 'Settings';

  // Home Screen
  String get todayGreeting => isArabic ? 'صحتك تهمنا اليوم' : 'Stay healthy today';
  String get todayProgress => isArabic ? 'تقدّمك اليوم' : 'Today’s Progress';
  String get takenLabel => isArabic ? 'تم أخذها' : 'Taken';
  String get remainingLabel => isArabic ? 'متبقية' : 'Remaining';
  String get allDoneMessage => isArabic
      ? 'أحسنت! أخذت جميع أدويتك لليوم.'
      : 'Great job! You took all your medications today.';
  String get noMedsTodayTitle => isArabic
      ? 'لا توجد أدوية مجدولة اليوم'
      : 'No medications scheduled today';
  String get noMedsTodaySubtitle => isArabic
      ? 'اضغط على زر "إضافة دواء" بالأسفل لإضافة أول دواء لك.'
      : 'Tap "Add Medication" below to add your first reminder.';
  String get addMedication => isArabic ? 'إضافة دواء' : 'Add Medication';
  String get editMedication => isArabic ? 'تعديل الدواء' : 'Edit Medication';
  String get allMedications => isArabic ? 'كل الأدوية' : 'All Medications';
  String get todaysSchedule => isArabic ? 'مواعيد اليوم' : 'Today’s Schedule';

  // Actions
  String get actionTaken => isArabic ? 'أخذت الدواء' : 'Taken';
  String get actionSnooze => isArabic ? 'تأجيل 10 دقائق' : 'Snooze 10m';
  String get actionSkip => isArabic ? 'تخطي هذه الجرعة' : 'Skip Dose';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get confirmDeleteTitle =>
      isArabic ? 'حذف الدواء؟' : 'Delete medication?';
  String get confirmDeleteBody => isArabic
      ? 'سيتم إيقاف جميع التنبيهات المرتبطة بهذا الدواء.'
      : 'All reminders for this medication will be stopped.';

  // Status labels
  String get statusPending => isArabic ? 'قادم' : 'Upcoming';
  String get statusDue => isArabic ? 'حان الوقت' : 'Due now';
  String get statusTaken => isArabic ? 'في وقته' : 'On time';
  String get statusLate => isArabic ? 'متأخر' : 'Late';
  String get statusMissed => isArabic ? 'فات الموعد' : 'Missed';
  String get statusSkipped => isArabic ? 'تم التخطي' : 'Skipped';

  // Add/Edit fields
  String get medName => isArabic ? 'اسم الدواء' : 'Medication name';
  String get medNameHint => isArabic ? 'مثال: دواء الضغط، فيتامين د' : 'e.g. Blood pressure pill';
  String get medNameRequired =>
      isArabic ? 'الرجاء كتابة اسم الدواء' : 'Please enter the medication name';
  String get dose => isArabic ? 'الجرعة' : 'Dosage';
  String get doseHint => isArabic ? 'مثال: حبة واحدة' : 'e.g. 1 pill';
  String get doseRequired =>
      isArabic ? 'الرجاء تحديد الجرعة' : 'Please enter the dosage';
  String get notes => isArabic ? 'ملاحظات (اختياري)' : 'Notes (optional)';
  String get notesHint => isArabic
      ? 'مثال: بعد الأكل، مع كوب ماء كبير'
      : 'e.g. After meal, with water';
  String get photoLabel =>
      isArabic ? 'صورة الدواء (اختياري)' : 'Medication photo (optional)';
  String get takePhoto => isArabic ? 'الكاميرا' : 'Camera';
  String get pickGallery => isArabic ? 'المعرض' : 'Gallery';
  String get removePhoto => isArabic ? 'إزالة الصورة' : 'Remove photo';

  // Quick dose presets
  List<String> get dosePresets => isArabic
      ? ['حبة', 'حبتين', 'نصف حبة', 'ملعقة', 'إبرة', 'قطرة']
      : ['1 pill', '2 pills', 'Half pill', '1 spoon', 'Injection', 'Drops'];

  // Recurrence labels (all 7 types)
  String get recurrenceTitle => isArabic ? 'نظام التكرار' : 'Repeat schedule';
  String get recDaily =>
      isArabic ? 'يومياً في وقت محدد' : 'Daily at a specific time';
  String get recEvery24 =>
      isArabic ? 'كل 24 ساعة من أول جرعة' : 'Every 24 hours from first dose';
  String get recEveryNHours =>
      isArabic ? 'كل عدد ساعات محدد' : 'Every N hours';
  String get recEveryOtherDay =>
      isArabic ? 'يوم ويوم لا (يوم بعد يوم)' : 'Every other day';
  String get recSpecificDays =>
      isArabic ? 'أيام محددة في الأسبوع' : 'Specific days of the week';
  String get recOnce => isArabic ? 'مرة واحدة فقط' : 'Once only';
  String get recLimitedDuration =>
      isArabic ? 'لمدة محددة (يتوقف تلقائياً)' : 'For a limited duration';

  String get startTimeLabel => isArabic ? 'وقت أول جرعة' : 'First dose time';
  String get startDateLabel => isArabic ? 'تاريخ البداية' : 'Start date';
  String get intervalHoursLabel =>
      isArabic ? 'التكرار كل كم ساعة؟' : 'Repeat every how many hours?';
  String get durationDaysLabel =>
      isArabic ? 'المدة بالأيام' : 'Duration in days';
  String get pickDaysHint => isArabic
      ? 'اختر يوماً واحداً على الأقل'
      : 'Select at least one day';
  String get hoursUnit => isArabic ? 'ساعات' : 'hours';
  String get daysUnit => isArabic ? 'أيام' : 'days';
  String get optionalDuration =>
      isArabic ? 'تحديد مدة للتوقف تلقائياً (اختياري)' : 'Stop after days (optional)';

  // Weekdays (1=Mon ... 7=Sun)
  String weekdayShort(int weekday) {
    if (isArabic) {
      const names = {
        1: 'الإثنين',
        2: 'الثلاثاء',
        3: 'الأربعاء',
        4: 'الخميس',
        5: 'الجمعة',
        6: 'السبت',
        7: 'الأحد',
      };
      return names[weekday] ?? '';
    } else {
      const names = {
        1: 'Mon',
        2: 'Tue',
        3: 'Wed',
        4: 'Thu',
        5: 'Fri',
        6: 'Sat',
        7: 'Sun',
      };
      return names[weekday] ?? '';
    }
  }

  // Notifications
  String get notifChannelName =>
      isArabic ? 'تذكير مواعيد الدواء' : 'Medication Reminders';
  String get notifChannelDesc => isArabic
      ? 'إشعارات قوية مع صوت واهتزاز لتذكيرك بموعد الدواء'
      : 'Loud reminders with sound and vibration for your medication';
  String notifTitle(String medName) =>
      isArabic ? 'حان وقت دوائك: $medName' : 'Time for your medication: $medName';
  String notifRepeatTitle(String medName) =>
      isArabic ? 'تذكير مهم: $medName' : 'Reminder: $medName';
  String notifBody(String dose, String? notes) {
    final base = isArabic ? 'الجرعة: $dose' : 'Dose: $dose';
    if (notes != null && notes.trim().isNotEmpty) {
      return '$base • ${notes.trim()}';
    }
    return base;
  }

  // Adherence Log
  String get logTitle => isArabic ? 'سجل الالتزام' : 'Adherence History';
  String get adherenceRate => isArabic ? 'نسبة الالتزام' : 'Adherence Rate';
  String get noLogsYet => isArabic
      ? 'لا يوجد سجل جرعات بعد. ستظهر هنا كل جرعة تأخذها أو تؤجلها.'
      : 'No dose history yet. Taken, late, missed, or skipped doses appear here.';
  String get filterAll => isArabic ? 'الكل' : 'All';

  // Settings
  String get settingsTitle => isArabic ? 'الإعدادات' : 'Settings';
  String get soundSetting => isArabic ? 'صوت التنبيه' : 'Notification sound';
  String get soundSubtitle => isArabic
      ? 'تشغيل صوت قوي عند حلول موعد الدواء'
      : 'Play a clear alert sound when a dose is due';
  String get vibrationSetting => isArabic ? 'الاهتزاز' : 'Vibration';
  String get vibrationSubtitle => isArabic
      ? 'اهتزاز الهاتف مع التنبيه'
      : 'Vibrate the phone along with the alert';
  String get languageSetting => isArabic ? 'اللغة' : 'Language';
  String get testNotification =>
      isArabic ? 'تجربة التنبيه الآن' : 'Test notification now';
  String get testNotificationSent => isArabic
      ? 'تم إرسال إشعار تجريبي!'
      : 'Test notification sent!';
  String get repeatInfo => isArabic
      ? 'عند عدم الرد، يُكرّر التنبيه تلقائياً بعد 15 دقيقة.'
      : 'If unanswered, the alert repeats automatically after 15 minutes.';
  String get offlineInfo => isArabic
      ? 'جميع بياناتك محفوظة على هاتفك فقط وتعمل بدون إنترنت.'
      : 'All your data stays locally on your phone and works offline.';

  // Encouragement snackbars
  String get markedTakenMsg =>
      isArabic ? 'أحسنت! تم تسجيل أخذ الدواء بنجاح.' : 'Well done! Dose marked as taken.';
  String get markedSnoozedMsg => isArabic
      ? 'تم تأجيل التنبيه لمدة 10 دقائق.'
      : 'Reminder snoozed for 10 minutes.';
  String get markedSkippedMsg =>
      isArabic ? 'تم تخطي هذه الجرعة.' : 'Dose skipped.';
  String get savedMsg =>
      isArabic ? 'تم حفظ الدواء وتفعيل التنبيهات!' : 'Medication saved and reminders scheduled!';
  String get deletedMsg =>
      isArabic ? 'تم حذف الدواء.' : 'Medication deleted.';
}
