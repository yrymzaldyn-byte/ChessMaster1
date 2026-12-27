import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Renders chess pieces using filled Unicode glyphs tinted for contrast.
class ChessPieceIcon extends StatelessWidget {
  const ChessPieceIcon({
    super.key,
    required this.piece,
    this.size = 40,
  });

  final Piece piece;
  final double size;

  static const Map<Role, String> filledGlyphs = {
    Role.king: '♚',
    Role.queen: '♛',
    Role.rook: '♜',
    Role.bishop: '♝',
    Role.knight: '♞',
    Role.pawn: '♟',
  };

  @override
  Widget build(BuildContext context) {
    final isWhite = piece.color == Side.white;
    return Text(
      filledGlyphs[piece.role] ?? '',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: size,
        height: 1,
        color: isWhite ? AppColors.ivory : AppColors.navyDark,
        shadows: [
          Shadow(
            color: isWhite
                ? AppColors.navyDark.withValues(alpha: 0.85)
                : AppColors.gold.withValues(alpha: 0.55),
            blurRadius: 3,
            offset: const Offset(1, 1),
          ),
        ],
      ),
    );
  }
}
