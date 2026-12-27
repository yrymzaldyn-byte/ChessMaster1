import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/profiles/domain/player_profiles.dart';
import '../../features/profiles/domain/profiles_repository.dart';
import '../../features/settings/domain/app_settings.dart';
import '../../features/settings/domain/settings_repository.dart';

/// Application-wide preferences and player profiles.
class AppState extends ChangeNotifier {
  AppState({
    required this.settingsRepository,
    required this.profilesRepository,
    AppSettings? settings,
    PlayerProfiles? profiles,
  })  : settings = settings ?? const AppSettings(),
        profiles = profiles ?? const PlayerProfiles();

  static Future<AppState> create() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsRepo = SettingsRepository(prefs);
    final profilesRepo = ProfilesRepository(prefs);
    return AppState(
      settingsRepository: settingsRepo,
      profilesRepository: profilesRepo,
      settings: settingsRepo.load(),
      profiles: profilesRepo.load(),
    );
  }

  final SettingsRepository settingsRepository;
  final ProfilesRepository profilesRepository;

  AppSettings settings;
  PlayerProfiles profiles;

  Future<void> updateSettings(AppSettings next) async {
    await settingsRepository.save(next);
    settings = next;
    notifyListeners();
  }

  Future<void> updateProfiles(PlayerProfiles next) async {
    await profilesRepository.save(next);
    profiles = next;
    notifyListeners();
  }
}
