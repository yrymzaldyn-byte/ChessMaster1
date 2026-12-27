import 'package:dartchess/dartchess.dart';

/// A two-player countdown clock that only runs for the side to move.
///
/// An injectable [now] function makes flag-fall behaviour easy to unit test.
class ChessClock {
  ChessClock({
    required this.initialTime,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        whiteRemaining = initialTime,
        blackRemaining = initialTime;

  final Duration initialTime;
  final DateTime Function() _now;

  Duration whiteRemaining;
  Duration blackRemaining;
  Side? activeSide;
  DateTime? _lastTick;

  bool get isRunning => activeSide != null;
  bool get isWhiteFlagged => whiteRemaining <= Duration.zero;
  bool get isBlackFlagged => blackRemaining <= Duration.zero;

  Duration remaining(Side side) =>
      side == Side.white ? whiteRemaining : blackRemaining;

  /// Starts or resumes the clock for [side].
  void start(Side side) {
    _elapse();
    activeSide = side;
    _lastTick = _now();
  }

  /// Stops the clock and commits any elapsed time.
  void pause() {
    _elapse();
    activeSide = null;
    _lastTick = null;
  }

  /// Switches the active clock to [side] after charging the previous side.
  void switchTo(Side side) {
    _elapse();
    activeSide = side;
    _lastTick = _now();
  }

  /// Commits elapsed time and returns `true` if a player's flag has fallen.
  bool tick() {
    _elapse();
    _lastTick = isRunning ? _now() : null;
    return isWhiteFlagged || isBlackFlagged;
  }

  void reset({Duration? initialTime}) {
    final duration = initialTime ?? this.initialTime;
    whiteRemaining = duration;
    blackRemaining = duration;
    activeSide = null;
    _lastTick = null;
  }

  void _elapse() {
    final running = activeSide;
    final last = _lastTick;
    if (running == null || last == null) return;
    final elapsed = _now().difference(last);
    if (elapsed <= Duration.zero) return;
    if (running == Side.white) {
      whiteRemaining -= elapsed;
      if (whiteRemaining < Duration.zero) {
        whiteRemaining = Duration.zero;
      }
    } else {
      blackRemaining -= elapsed;
      if (blackRemaining < Duration.zero) {
        blackRemaining = Duration.zero;
      }
    }
  }

  String format(Side side) => formatDuration(remaining(side));

  static String formatDuration(Duration duration) {
    final clamped = duration < Duration.zero ? Duration.zero : duration;
    final totalSeconds = clamped.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
