import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chess_master/src/core/state/app_state.dart';
import 'package:chess_master/src/features/game/domain/models/game_enums.dart';
import 'package:chess_master/src/features/game/presentation/controllers/game_controller.dart';
import 'package:chess_master/src/features/profiles/domain/profiles_repository.dart';
import 'package:chess_master/src/features/settings/domain/settings_repository.dart';

Future<AppState> _mockAppState({int minutes = 5}) async {
  SharedPreferences.setMockInitialValues({'settings_time_control_minutes': minutes});
  final prefs = await SharedPreferences.getInstance();
  return AppState(
    settingsRepository: SettingsRepository(prefs),
    profilesRepository: ProfilesRepository(prefs),
    settings: SettingsRepository(prefs).load(),
    profiles: ProfilesRepository(prefs).load(),
  );
}

void main() {
  group('GameController', () {
    test('selects pieces, shows legal targets, and plays moves', () async {
      final appState = await _mockAppState();
      final controller = GameController(
        appState: appState,
        whiteFallback: 'White',
        blackFallback: 'Black',
        tickInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      expect(controller.timeControlMinutes, 5);
      expect(controller.turn, Side.white);
      expect(controller.whiteRemaining, const Duration(minutes: 5));

      controller.selectSquare(Square.e2);
      expect(controller.selectedSquare, Square.e2);
      expect(controller.legalTargets, contains(Square.e4));
      expect(controller.legalTargets, isNot(contains(Square.e5)));

      expect(controller.requestMove(Square.e2, Square.e4), MoveRequest.played);
      expect(controller.moves.single.san, 'e4');
      expect(controller.turn, Side.black);
      expect(controller.selectedSquare, isNull);
      expect(controller.canUndo, isTrue);
    });

    test('promotion requires a piece choice and completes it', () async {
      final appState = await _mockAppState();
      final controller = GameController(
        appState: appState,
        whiteFallback: 'White',
        blackFallback: 'Black',
        tickInterval: const Duration(hours: 1),
        initialPosition: Chess.fromSetup(
          Setup.parseFen('4k3/P7/8/8/8/8/8/4K3 w - - 0 1'),
        ),
      );
      addTearDown(controller.dispose);

      expect(controller.requestMove(Square.a7, Square.a8),
          MoveRequest.promotion);
      expect(controller.pendingPromotion, isNotNull);
      expect(controller.moves, isEmpty);

      expect(controller.completePromotion(Role.queen), isTrue);
      expect(controller.pendingPromotion, isNull);
      expect(controller.moves.single.san, startsWith('a8=Q'));
      expect(controller.position.board.pieceAt(Square.a8), Piece.whiteQueen);
    });

    test('undo restores both board and clock snapshot', () async {
      var now = DateTime(2026, 1, 1);
      final appState = await _mockAppState();
      final controller = GameController(
        appState: appState,
        whiteFallback: 'White',
        blackFallback: 'Black',
        now: () => now,
        tickInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      controller.requestMove(Square.e2, Square.e4);
      now = now.add(const Duration(seconds: 12));
      controller.handleTick();
      expect(controller.blackRemaining, const Duration(minutes: 4, seconds: 48));
      expect(controller.whiteRemaining, const Duration(minutes: 5));

      controller.undo();
      expect(controller.moves, isEmpty);
      expect(controller.canUndo, isFalse);
      expect(controller.whiteRemaining, const Duration(minutes: 5));
      expect(controller.position.fen, Chess.initial.fen);
    });

    test('newGame reads saved time control and restart keeps current', () async {
      final appState = await _mockAppState(minutes: 3);
      final controller = GameController(
        appState: appState,
        whiteFallback: 'White',
        blackFallback: 'Black',
        tickInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      expect(controller.timeControlMinutes, 3);
      controller.requestMove(Square.e2, Square.e4);
      controller.restart();
      expect(controller.moves, isEmpty);
      expect(controller.timeControlMinutes, 3);

      await appState.updateSettings(
        appState.settings.copyWith(timeControlMinutes: 15),
      );
      controller.newGame();
      expect(controller.timeControlMinutes, 15);
    });

    test('resign and timeout produce the right results', () async {
      var now = DateTime(2026, 1, 1);
      final appState = await _mockAppState(minutes: 3);
      final controller = GameController(
        appState: appState,
        whiteFallback: 'White',
        blackFallback: 'Black',
        now: () => now,
        tickInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      now = now.add(const Duration(minutes: 4));
      controller.handleTick();
      expect(controller.result?.reason, GameEndReason.timeout);
      expect(controller.result?.winner, Side.black);

      controller.newGame();
      expect(controller.result, isNull);
      controller.resign();
      expect(controller.result?.reason, GameEndReason.resignation);
      expect(controller.result?.winner, Side.black);
    });
  });
}
