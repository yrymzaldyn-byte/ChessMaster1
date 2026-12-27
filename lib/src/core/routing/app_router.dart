import 'package:material_ui/material_ui.dart';

import '../../features/game/presentation/screens/game_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/profiles/presentation/screens/profiles_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../constants/app_routes.dart';

Route<dynamic> onGenerateAppRoute(RouteSettings settings) {
  final Widget page = switch (settings.name) {
    AppRoutes.game => const GameScreen(),
    AppRoutes.settings => const SettingsScreen(),
    AppRoutes.profiles => const ProfilesScreen(),
    _ => const HomeScreen(),
  };

  return MaterialPageRoute<dynamic>(
    builder: (_) => page,
    settings: settings,
  );
}
