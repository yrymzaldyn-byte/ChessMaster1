import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/state/app_state.dart';
import '../../domain/models/game_enums.dart';
import '../../domain/services/chess_clock.dart';
import '../../domain/services/chess_game.dart';

enum MoveRequest {
  played,
  promotion,
  illegal,
  ignored,
}

class _ClockSnapshot {
  const _ClockSnapshot({
    required this.white,
    required this.black,
    required this.active,
  });

  final Duration white;
  final Duration black;
  final Side? active;
}

/// Presentation state for a local two-player game.
class GameController extends ChangeNotifier {
  GameController({
    required this.appState,
    required this.whiteFallback,
    required this.blackFallback,
    DateTime Function()? now,
    Duration? tickInterval,
    Position? initialPosition,
  })  : _now = now,
        _tickInterval = tickInterval ?? const Duration(milliseconds: 250),
        _initialPosition = initialPosition,
        _game = ChessGame(initialPosition: initialPosition) {
    appState.addListener(_onAppStateChanged);
    newGame();
  }

  final AppState appState;
  final String whiteFallback;
  final String blackFallback;
  final DateTime Function()? _now;
  final Duration _tickInterval;
  final Position? _initialPosition;

  ChessGame _game;
  late ChessClock _clock;
  Timer? _timer;

  Square? selectedSquare;
  NormalMove? lastMove;
  GameResult? result;
  (Square, Square)? _pendingPromotion;

  final List<_ClockSnapshot> _clockHistory = <_ClockSnapshot>[];

  Position get position => _game.position;
  Side get turn => _game.turn;
  List<MoveRecord> get moves => _game.moves;
  bool get canUndo => _game.canUndo;
  bool get isInCheck => _game.isCheck;
  bool get isGameOver => result != null;
  int get timeControlMinutes => _clock.initialTime.inMinutes;
  Duration get whiteRemaining => _clock.whiteRemaining;
  Duration get blackRemaining => _clock.blackRemaining;

  String get whiteName => appState.profiles.displayName(true, whiteFallback);
  String get blackName => appState.profiles.displayName(false, blackFallback);

  String playerName(Side side) => side == Side.white ? whiteName : blackName;

  Set<Square> get legalTargets => selectedSquare == null
      ? const <Square>{}
      : _game.legalTargets(selectedSquare!);

  Duration remaining(Side side) => _clock.remaining(side);

  ({Square from, Square to})? get pendingPromotion {
    final pending = _pendingPromotion;
    return pending == null ? null : (from: pending.$1, to: pending.$2);
  }

  bool isLegalTarget(Square square) => legalTargets.contains(square);

  void _onAppStateChanged() {
    // Names are read directly from appState, so a rebuild is enough.
    notifyListeners();
  }

  void _startClock() {
    _timer?.cancel();
    _clock.start(Side.white);
    _timer = Timer.periodic(_tickInterval, (_) => _onTick());
  }

  /// Starts a fresh game using the currently saved time control.
  void newGame() {
    final minutes = appState.settings.timeControlMinutes;
    _game = ChessGame(initialPosition: _initialPosition);
    _clock = ChessClock(
      initialTime: Duration(minutes: minutes),
      now: _now,
    );
    _clockHistory.clear();
    selectedSquare = null;
    lastMove = null;
    result = null;
    _pendingPromotion = null;
    _startClock();
    notifyListeners();
  }

  /// Restarts the current game with the same time control.
  void restart() {
    _game = ChessGame(initialPosition: _initialPosition);
    _clock.reset();
    _clockHistory.clear();
    selectedSquare = null;
    lastMove = null;
    result = null;
    _pendingPromotion = null;
    _startClock();
    notifyListeners();
  }

  /// Handles a tap on [square].
  void selectSquare(Square square) {
    if (result != null) return;
    if (selectedSquare != null && isLegalTarget(square)) {
      requestMove(selectedSquare!, square);
      return;
    }
    final piece = position.board.pieceAt(square);
    if (selectedSquare == square) {
      selectedSquare = null;
    } else if (piece != null && piece.color == turn) {
      selectedSquare = square;
    } else {
      selectedSquare = null;
    }
    notifyListeners();
  }

  /// Attempts a move from [from] to [to].
  ///
  /// Returns [MoveRequest.promotion] when the UI must ask for a promotion piece,
  /// after which [completePromotion] must be called.
  MoveRequest requestMove(Square from, Square to) {
    if (result != null) return MoveRequest.ignored;
    final candidate = NormalMove(from: from, to: to);
    if (!_game.isLegal(candidate)) return MoveRequest.illegal;
    if (_game.needsPromotion(from, to)) {
      _pendingPromotion = (from, to);
      selectedSquare = null;
      notifyListeners();
      return MoveRequest.promotion;
    }
    _commit(candidate);
    return MoveRequest.played;
  }

  /// Completes a pending promotion move with the chosen [role].
  bool completePromotion(Role role) {
    final pending = _pendingPromotion;
    if (pending == null) return false;
    final move = NormalMove(from: pending.$1, to: pending.$2, promotion: role);
    _pendingPromotion = null;
    if (!_game.isLegal(move)) {
      notifyListeners();
      return false;
    }
    _commit(move);
    return true;
  }

  void cancelPromotion() {
    _pendingPromotion = null;
    notifyListeners();
  }

  void _commit(NormalMove move) {
    final san = _game.play(move);
    if (san == null) return;
    _clockHistory.add(
      _ClockSnapshot(
        white: _clock.whiteRemaining,
        black: _clock.blackRemaining,
        active: _clock.activeSide,
      ),
    );
    lastMove = move;
    selectedSquare = null;
    final endReason = _game.boardEndReason;
    if (endReason != null) {
      _clock.pause();
      _timer?.cancel();
      result = GameResult(reason: endReason, winner: _game.boardWinner);
    } else {
      _clock.switchTo(_game.turn);
    }
    notifyListeners();
  }

  /// Takes back the last move and restores the clock state of that ply.
  void undo() {
    final snapshot = _clockHistory.isEmpty ? null : _clockHistory.removeLast();
    if (!_game.undo() || snapshot == null) return;
    selectedSquare = null;
    _pendingPromotion = null;
    result = null;
    final last = _game.moves.isEmpty ? null : _game.moves.last;
    lastMove = last == null ? null : NormalMove.fromUci(last.uci);
    _clock.pause();
    _clock.whiteRemaining = snapshot.white;
    _clock.blackRemaining = snapshot.black;
    _clock.start(snapshot.active ?? _game.turn);
    if (_timer == null || !_timer!.isActive) {
      _timer = Timer.periodic(_tickInterval, (_) => _onTick());
    }
    notifyListeners();
  }

  /// Resigns on behalf of the player whose turn it is.
  void resign() {
    if (result != null) return;
    _clock.pause();
    _timer?.cancel();
    result = GameResult(
      reason: GameEndReason.resignation,
      winner: turn.opposite,
    );
    notifyListeners();
  }

  @visibleForTesting
  void handleTick() => _onTick();

  void _onTick() {
    if (result != null) return;
    if (!_clock.tick()) return;
    _clock.pause();
    _timer?.cancel();
    result = GameResult(
      reason: GameEndReason.timeout,
      winner: _clock.isWhiteFlagged ? Side.black : Side.white,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clock.pause();
    appState.removeListener(_onAppStateChanged);
    super.dispose();
  }
}
