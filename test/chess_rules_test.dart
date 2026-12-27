import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chess_master/src/features/game/domain/models/game_enums.dart';
import 'package:chess_master/src/features/game/domain/services/chess_game.dart';

NormalMove? playSan(ChessGame game, String san) {
  final move = game.position.parseSan(san);
  if (move is! NormalMove) return null;
  return game.play(move) == null ? null : move;
}

void main() {
  group('ChessGame rules (powered by dartchess)', () {
    test('initial position has 20 legal moves', () {
      final game = ChessGame();
      expect(game.turn, Side.white);
      expect(game.moves, isEmpty);
      expect(game.canUndo, isFalse);
      expect(game.boardEndReason, isNull);
      expect(game.position.legalMoves.values.fold<int>(
            0,
            (sum, targets) => sum + targets.size,
          ), 20);
    });

    test('rejects illegal moves', () {
      final game = ChessGame();
      // White king cannot jump from e1 to e4.
      expect(game.play(const NormalMove(from: Square.e1, to: Square.e4)),
          isNull);
      expect(game.moves, isEmpty);
    });

    test('detects check and checkmate (Scholar\'s mate)', () {
      final game = ChessGame();
      expect(playSan(game, 'e4'), isNotNull);
      expect(playSan(game, 'e5'), isNotNull);
      expect(playSan(game, 'Bc4'), isNotNull);
      expect(playSan(game, 'Nc6'), isNotNull);
      expect(playSan(game, 'Qh5'), isNotNull);
      expect(playSan(game, 'Nf6'), isNotNull);
      expect(playSan(game, 'Qxf7'), isNotNull);
      expect(game.isCheck, isTrue);
      expect(game.boardEndReason, GameEndReason.checkmate);
      expect(game.boardWinner, Side.white);
    });

    test('detects stalemate', () {
      final position = Chess.fromSetup(
        Setup.parseFen('7k/5Q2/6K1/8/8/8/8/8 b - - 0 1'),
      );
      final game = ChessGame(initialPosition: position);
      expect(game.position.isStalemate, isTrue);
      expect(game.boardEndReason, GameEndReason.stalemate);
      expect(game.boardWinner, isNull);
    });

    test('supports kingside and queenside castling', () {
      final game = ChessGame();
      expect(playSan(game, 'e4'), isNotNull);
      expect(playSan(game, 'e5'), isNotNull);
      expect(playSan(game, 'Nf3'), isNotNull);
      expect(playSan(game, 'Nc6'), isNotNull);
      expect(playSan(game, 'Bc4'), isNotNull);
      expect(playSan(game, 'Bc5'), isNotNull);
      expect(playSan(game, 'O-O'), isNotNull);
      expect(game.moves.last.san, 'O-O');
      expect(game.position.board.pieceAt(Square.g1), Piece.whiteKing);
      expect(game.position.board.pieceAt(Square.f1), Piece.whiteRook);


      final blackQueenside = ChessGame(
        initialPosition: Chess.fromSetup(
          Setup.parseFen('r3k2r/8/8/8/8/8/8/4K3 b kq - 0 1'),
        ),
      );
      expect(playSan(blackQueenside, 'O-O-O'), isNotNull);
      expect(
        blackQueenside.position.board.pieceAt(Square.c8),
        Piece.blackKing,
      );
      expect(
        blackQueenside.position.board.pieceAt(Square.d8),
        Piece.blackRook,
      );
    });

    test('supports queenside castling when path is clear', () {
      final game = ChessGame(
        initialPosition: Chess.fromSetup(
          Setup.parseFen('r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1'),
        ),
      );
      expect(playSan(game, 'O-O-O'), isNotNull);
      expect(game.position.board.pieceAt(Square.c1), Piece.whiteKing);
      expect(game.position.board.pieceAt(Square.d1), Piece.whiteRook);
    });

    test('disallows castling through an attacked square', () {
      final game = ChessGame(
        initialPosition: Chess.fromSetup(
          Setup.parseFen('4k3/8/8/8/8/8/6r1/R3K2R w KQ - 0 1'),
        ),
      );
      // Black rook on g2 attacks g1, so white cannot castle kingside.
      expect(playSan(game, 'O-O'), isNull);
      expect(playSan(game, 'O-O-O'), isNotNull);
    });

    test('supports en passant capture', () {
      final game = ChessGame();
      expect(playSan(game, 'e4'), isNotNull);
      expect(playSan(game, 'a6'), isNotNull);
      expect(playSan(game, 'e5'), isNotNull);
      expect(playSan(game, 'd5'), isNotNull);
      expect(game.position.epSquare, Square.d6);
      expect(playSan(game, 'exd6'), isNotNull);
      expect(game.position.board.pieceAt(Square.d6), Piece.whitePawn);
      expect(game.position.board.pieceAt(Square.d5), isNull);
    });

    test('offers all four promotion choices', () {
      final game = ChessGame(
        initialPosition: Chess.fromSetup(
          Setup.parseFen('4k3/P7/8/8/8/8/8/4K3 w - - 0 1'),
        ),
      );
      final moves = game.legalMovesFrom(Square.a7);
      expect(moves.length, 4);
      expect(
        moves.map((m) => m.promotion).toSet(),
        {Role.queen, Role.rook, Role.bishop, Role.knight},
      );

      expect(
        game.play(
          const NormalMove(
            from: Square.a7,
            to: Square.a8,
            promotion: Role.knight,
          ),
        ),
        'a8=N',
      );
      expect(game.position.board.pieceAt(Square.a8), Piece.whiteKnight);
    });

    test('undo restores previous position and move list', () {
      final game = ChessGame();
      playSan(game, 'Nf3');
      playSan(game, 'Nc6');
      expect(game.moves.length, 2);
      expect(game.turn, Side.white);

      expect(game.undo(), isTrue);
      expect(game.moves.length, 1);
      expect(game.turn, Side.black);
      expect(game.position.board.pieceAt(Square.f3), Piece.whiteKnight);

      game.restart();
      expect(game.moves, isEmpty);
      expect(game.position.fen, Chess.initial.fen);
    });

    test('detects threefold repetition using move history', () {
      final game = ChessGame();
      for (final san in [
        'Nf3', 'Nf6',
        'Ng1', 'Ng8',
        'Nf3', 'Nf6',
        'Ng1', 'Ng8',
      ]) {
        expect(playSan(game, san), isNotNull);
      }
      expect(game.boardEndReason, GameEndReason.threefoldRepetition);
      expect(game.boardWinner, isNull);
    });

    test('detects fifty-move rule and insufficient material', () {
      final fiftyMoveGame = ChessGame(
        initialPosition: Chess.fromSetup(
          Setup.parseFen('7k/8/8/8/8/8/6R1/7K w - - 99 50'),
        ),
      );
      expect(playSan(fiftyMoveGame, 'Rg3'), isNotNull);
      expect(fiftyMoveGame.boardEndReason, GameEndReason.fiftyMoveRule);

      final bareKings = ChessGame(
        initialPosition: Chess.fromSetup(
          Setup.parseFen('4k3/8/8/8/8/8/8/4K3 w - - 0 1'),
        ),
      );
      expect(bareKings.boardEndReason, GameEndReason.insufficientMaterial);
    });
  });
}
