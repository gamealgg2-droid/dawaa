class AppSettings {
  final bool soundEnabled;
  final bool vibrationEnabled;
  final String languageCode; // 'ar' or 'en'
  final int snoozeMinutes;
  final int autoRepeatMinutes;

  const AppSettings({
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.languageCode = 'ar',
    this.snoozeMinutes = 10,
    this.autoRepeatMinutes = 15,
  });

  AppSettings copyWith({
    bool? soundEnabled,
    bool? vibrationEnabled,
    String? languageCode,
    int? snoozeMinutes,
    int? autoRepeatMinutes,
  }) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      languageCode: languageCode ?? this.languageCode,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      autoRepeatMinutes: autoRepeatMinutes ?? this.autoRepeatMinutes,
    );
  }
}
