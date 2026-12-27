import 'package:dartchess/dartchess.dart';

import '../models/game_enums.dart';

/// Pure chess game state built on top of the `dartchess` rules engine.
///
/// Handles legal move generation, SAN records, undo, and draw detection that
/// requires move history (threefold repetition).
class ChessGame {
  ChessGame({Position? initialPosition})
      : _positions = <Position>[initialPosition ?? Chess.initial],
        _moves = <MoveRecord>[];

  final List<Position> _positions;
  final List<MoveRecord> _moves;

  Position get position => _positions.last;
  List<MoveRecord> get moves => List.unmodifiable(_moves);
  bool get canUndo => _moves.isNotEmpty;
  Side get turn => position.turn;
  bool get isCheck => position.isCheck;

  /// Target squares for all legal moves originating from [from].
  Set<Square> legalTargets(Square from) =>
      position.legalMovesOf(from).squares.toSet();

  /// All fully expanded legal [NormalMove]s from [from] (including each
  /// promotion choice as a separate move).
  List<NormalMove> legalMovesFrom(Square from) {
    final targets = legalTargets(from);
    final result = <NormalMove>[];
    for (final to in targets) {
      if (_isPromotionTarget(from, to)) {
        for (final role in const [Role.queen, Role.rook, Role.bishop, Role.knight]) {
          result.add(NormalMove(from: from, to: to, promotion: role));
        }
      } else {
        result.add(NormalMove(from: from, to: to));
      }
    }
    return result;
  }

  bool isLegal(NormalMove move) => position.isLegal(move);

  /// Whether a move from [from] to [to] is a pawn promotion.
  bool needsPromotion(Square from, Square to) => _isPromotionTarget(from, to);

  bool _isPromotionTarget(Square from, Square to) {
    final piece = position.board.pieceAt(from);
    if (piece == null || piece.role != Role.pawn) return false;
    return to.rank == Rank.eighth || to.rank == Rank.first;
  }

  /// Plays [move] if legal. Returns the SAN of the move, or `null` when the
  /// move is illegal.
  String? play(NormalMove move) {
    if (!position.isLegal(move)) return null;
    final (nextPosition, san) = position.makeSan(move);
    _positions.add(nextPosition);
    _moves.add(
      MoveRecord(
        san: san,
        uci: move.uci,
        side: position.turn,
        ply: _moves.length + 1,
      ),
    );
    return san;
  }

  /// Undoes the last move, returning `true` when a move was taken back.
  bool undo() {
    if (_positions.length < 2) return false;
    _positions.removeLast();
    _moves.removeLast();
    return true;
  }

  /// Restarts from the standard starting position.
  void restart() {
    _positions
      ..clear()
      ..add(Chess.initial);
    _moves.clear();
  }

  /// Returns the rules-based end reason, or `null` while the game is ongoing.
  GameEndReason? get boardEndReason {
    if (position.isCheckmate) return GameEndReason.checkmate;
    if (position.isStalemate) return GameEndReason.stalemate;
    if (position.isInsufficientMaterial) {
      return GameEndReason.insufficientMaterial;
    }
    if (position.halfmoves >= 100) return GameEndReason.fiftyMoveRule;
    if (_hasThreefoldRepetition) return GameEndReason.threefoldRepetition;
    return null;
  }

  /// Winner determined purely by board rules (`null` for a draw or ongoing game).
  Side? get boardWinner {
    final reason = boardEndReason;
    if (reason == GameEndReason.checkmate) return position.turn.opposite;
    return null;
  }

  bool get _hasThreefoldRepetition {
    final counts = <String, int>{};
    for (final pos in _positions) {
      final key = pos.fen.split(' ').take(4).join(' ');
      final count = (counts[key] ?? 0) + 1;
      if (count >= 3) return true;
      counts[key] = count;
    }
    return false;
  }
}
