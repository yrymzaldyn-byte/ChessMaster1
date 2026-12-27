import 'package:shared_preferences/shared_preferences.dart';

import 'player_profiles.dart';

class ProfilesRepository {
  ProfilesRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _keyWhiteName = 'profile_white_name';
  static const _keyBlackName = 'profile_black_name';

  PlayerProfiles load() {
    return PlayerProfiles(
      whiteName: _prefs.getString(_keyWhiteName) ?? 'Player 1',
      blackName: _prefs.getString(_keyBlackName) ?? 'Player 2',
    );
  }

  Future<void> save(PlayerProfiles profiles) async {
    await Future.wait([
      _prefs.setString(_keyWhiteName, profiles.whiteName.trim()),
      _prefs.setString(_keyBlackName, profiles.blackName.trim()),
    ]);
  }
}
