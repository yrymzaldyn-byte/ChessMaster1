import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _keyLocale = 'settings_locale';
  static const _keyTimeControl = 'settings_time_control_minutes';

  AppSettings load() {
    final locale = _prefs.getString(_keyLocale) ?? 'system';
    final safeLocale = {'system', 'en', 'ar'}.contains(locale) ? locale : 'system';
    return AppSettings(
      localeCode: safeLocale,
      timeControlMinutes: AppSettings.normalizeTimeControl(
        _prefs.getInt(_keyTimeControl),
      ),
    );
  }

  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _prefs.setString(_keyLocale, settings.localeCode),
      _prefs.setInt(_keyTimeControl, settings.timeControlMinutes),
    ]);
  }
}
