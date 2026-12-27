import 'package:dartchess/dartchess.dart';

/// Reason a chess game ended.
enum GameEndReason {
  checkmate,
  stalemate,
  insufficientMaterial,
  fiftyMoveRule,
  threefoldRepetition,
  timeout,
  resignation,
}

/// A recorded move in standard algebraic notation.
class MoveRecord {
  const MoveRecord({
    required this.san,
    required this.uci,
    required this.side,
    required this.ply,
  });

  final String san;
  final String uci;
  final Side side;
  final int ply;

  @override
  bool operator ==(Object other) =>
      other is MoveRecord &&
      other.san == san &&
      other.uci == uci &&
      other.side == side &&
      other.ply == ply;

  @override
  int get hashCode => Object.hash(san, uci, side, ply);
}

/// The final result of a game, including reasons outside the board rules
/// (timeout and resignation).
class GameResult {
  const GameResult({
    required this.reason,
    this.winner,
  });

  final GameEndReason reason;
  final Side? winner;

  bool get isDraw => winner == null;
}
