import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';

/// Persistent application preferences.
class AppSettings {
  const AppSettings({
    this.localeCode = 'system',
    this.timeControlMinutes = AppConstants.defaultMinutes,
  });

  /// One of `'system'`, `'en'`, or `'ar'`.
  final String localeCode;
  final int timeControlMinutes;

  Locale? get locale => switch (localeCode) {
        'en' => const Locale('en'),
        'ar' => const Locale('ar'),
        _ => null,
      };

  AppSettings copyWith({
    String? localeCode,
    int? timeControlMinutes,
  }) {
    return AppSettings(
      localeCode: localeCode ?? this.localeCode,
      timeControlMinutes:
          timeControlMinutes ?? this.timeControlMinutes,
    );
  }

  static int normalizeTimeControl(int? minutes) {
    if (minutes == null || !AppConstants.supportedMinuteOptions.contains(minutes)) {
      return AppConstants.defaultMinutes;
    }
    return minutes;
  }
}
