import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'chess_piece_icon.dart';

/// Interactive 8x8 chessboard with legal-move indicators, last-move highlighting,
/// check highlighting, and algebraic coordinates.
class ChessBoard extends StatelessWidget {
  const ChessBoard({
    super.key,
    required this.position,
    required this.legalTargets,
    required this.selectedSquare,
    required this.lastMove,
    required this.onSquareTap,
  });

  final Position position;
  final Set<Square> legalTargets;
  final Square? selectedSquare;
  final NormalMove? lastMove;
  final ValueChanged<Square> onSquareTap;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final boardSize = (size.width - 32).clamp(260.0, 560.0).toDouble();
    final checkedKing = position.isCheck
        ? position.board.kingOf(position.turn)
        : null;

    // Chess coordinates are always a1 bottom-left, even in RTL Arabic layout.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: Container(
          width: boardSize + 12,
          height: boardSize + 12,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.gold, AppColors.goldSoft, AppColors.gold],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 64,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemBuilder: (context, index) {
                final row = index ~/ 8;
                final col = index % 8;
                final square = Square((7 - row) * 8 + col);
                final piece = position.board.pieceAt(square);
                final isLight = (row + col).isEven;
                final isSelected = selectedSquare == square;
                final isTarget = legalTargets.contains(square);
                final isLastMove =
                    lastMove != null && lastMove!.hasSquare(square);
                final isCheckedKing = checkedKing == square;

                return _SquareCell(
                  square: square,
                  piece: piece,
                  isLight: isLight,
                  isSelected: isSelected,
                  isTarget: isTarget,
                  isLastMove: isLastMove,
                  isCheckedKing: isCheckedKing,
                  showRank: col == 0,
                  showFile: row == 7,
                  rankLabel: '${8 - row}',
                  fileLabel: 'abcdefgh'[col],
                  cellSize: boardSize / 8,
                  onTap: () => onSquareTap(square),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SquareCell extends StatelessWidget {
  const _SquareCell({
    required this.square,
    required this.piece,
    required this.isLight,
    required this.isSelected,
    required this.isTarget,
    required this.isLastMove,
    required this.isCheckedKing,
    required this.showRank,
    required this.showFile,
    required this.rankLabel,
    required this.fileLabel,
    required this.cellSize,
    required this.onTap,
  });

  final Square square;
  final Piece? piece;
  final bool isLight;
  final bool isSelected;
  final bool isTarget;
  final bool isLastMove;
  final bool isCheckedKing;
  final bool showRank;
  final bool showFile;
  final String rankLabel;
  final String fileLabel;
  final double cellSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color base = isLight ? AppColors.boardLight : AppColors.boardDark;
    if (isLastMove) {
      base = Color.lerp(base, AppColors.gold, 0.32) ?? base;
    }
    if (isSelected) {
      base = Color.lerp(base, AppColors.goldSoft, 0.5) ?? base;
    }
    if (isCheckedKing) {
      base = Color.lerp(base, AppColors.danger, 0.55) ?? base;
    }

    final coordinateColor = isLight ? AppColors.boardDark : AppColors.boardLight;

    return Semantics(
      label: '${square.name}${piece == null ? '' : ' ${piece!.fenChar}'}',
      button: true,
      child: Material(
        color: base,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (piece != null)
                ChessPieceIcon(
                  piece: piece!,
                  size: cellSize * 0.78,
                ),
              if (isTarget && piece == null)
                Container(
                  width: cellSize * 0.26,
                  height: cellSize * 0.26,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.75),
                    shape: BoxShape.circle,
                  ),
                ),
              if (isTarget && piece != null)
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(cellSize * 0.06),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.gold,
                          width: 3.5,
                        ),
                        borderRadius: BorderRadius.circular(cellSize * 0.14),
                      ),
                    ),
                  ),
                ),
              if (isSelected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.gold, width: 3),
                    ),
                  ),
                ),
              if (showRank)
                Positioned(
                  top: 2,
                  left: 3,
                  child: Text(
                    rankLabel,
                    style: TextStyle(
                      color: coordinateColor,
                      fontSize: cellSize * 0.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (showFile)
                Positioned(
                  bottom: 1,
                  right: 3,
                  child: Text(
                    fileLabel,
                    style: TextStyle(
                      color: coordinateColor,
                      fontSize: cellSize * 0.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
