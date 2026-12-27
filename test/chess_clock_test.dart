import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chess_master/src/features/game/domain/services/chess_clock.dart';

void main() {
  group('ChessClock', () {
    test('only deducts time from the active side', () {
      var now = DateTime(2026, 1, 1);
      final clock = ChessClock(
        initialTime: const Duration(minutes: 5),
        now: () => now,
      );
      clock.start(Side.white);
      now = now.add(const Duration(seconds: 10));
      expect(clock.tick(), isFalse);
      expect(clock.whiteRemaining, const Duration(minutes: 4, seconds: 50));
      expect(clock.blackRemaining, const Duration(minutes: 5));

      clock.switchTo(Side.black);
      now = now.add(const Duration(seconds: 4));
      expect(clock.tick(), isFalse);
      expect(clock.whiteRemaining, const Duration(minutes: 4, seconds: 50));
      expect(clock.blackRemaining, const Duration(minutes: 4, seconds: 56));
    });

    test('pause stops the countdown', () {
      var now = DateTime(2026, 1, 1);
      final clock = ChessClock(
        initialTime: const Duration(minutes: 1),
        now: () => now,
      );
      clock.start(Side.white);
      now = now.add(const Duration(seconds: 15));
      clock.pause();
      now = now.add(const Duration(seconds: 40));
      expect(clock.tick(), isFalse);
      expect(clock.whiteRemaining, const Duration(seconds: 45));
    });

    test('flags fall when time runs out', () {
      var now = DateTime(2026, 1, 1);
      final clock = ChessClock(
        initialTime: const Duration(seconds: 3),
        now: () => now,
      );
      clock.start(Side.white);
      now = now.add(const Duration(seconds: 5));
      expect(clock.tick(), isTrue);
      expect(clock.isWhiteFlagged, isTrue);
      expect(clock.whiteRemaining, Duration.zero);
    });

    test('formats and resets times', () {
      final clock = ChessClock(initialTime: const Duration(minutes: 10));
      expect(clock.format(Side.white), '10:00');
      clock.start(Side.black);
      clock.reset(initialTime: const Duration(minutes: 3));
      expect(clock.isRunning, isFalse);
      expect(clock.whiteRemaining, const Duration(minutes: 3));
      expect(ChessClock.formatDuration(const Duration(seconds: 65)), '01:05');
    });
  });
}
