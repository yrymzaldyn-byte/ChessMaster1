import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chess_master/l10n/app_localizations.dart';
import 'package:chess_master/main.dart';
import 'package:chess_master/src/core/state/app_state.dart';
import 'package:chess_master/src/features/home/presentation/screens/home_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen renders and navigates to game', (tester) async {
    final appState = await AppState.create();
    await tester.pumpWidget(ChessMasterApp(appState: appState));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)))!;
    expect(find.text(l10n.appTitle), findsWidgets);
    expect(find.text(l10n.playNow), findsOneWidget);

    await tester.ensureVisible(find.text(l10n.playNow));
    await tester.tap(find.text(l10n.playNow));
    // The game screen starts a periodic chess clock, so avoid pumpAndSettle here.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text(l10n.gameScreenTitle), findsOneWidget);
    expect(find.text('10:00'), findsNWidgets(2));
  });

  testWidgets('Arabic locale uses RTL directionality', (tester) async {
    SharedPreferences.setMockInitialValues({'settings_locale': 'ar'});
    final appState = await AppState.create();
    await tester.pumpWidget(ChessMasterApp(appState: appState));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(HomeScreen));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(AppLocalizations.of(context)!.appTitle, 'أستاذ الشطرنج');
  });
}
