import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/services/chess_clock.dart';
import 'chess_piece_icon.dart';

class PlayerClockCard extends StatelessWidget {
  const PlayerClockCard({
    super.key,
    required this.side,
    required this.name,
    required this.time,
    required this.isActive,
    required this.isCheck,
    this.checkLabel,
  });

  final Side side;
  final String name;
  final Duration time;
  final bool isActive;
  final bool isCheck;
  final String? checkLabel;

  @override
  Widget build(BuildContext context) {
    final isWhite = side == Side.white;
    final isLow = time <= const Duration(seconds: 30);
    final borderColor = isActive
        ? AppColors.gold
        : AppColors.gold.withValues(alpha: 0.22);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.navySurface
            : AppColors.navyDark.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isActive ? 1.8 : 1),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isWhite ? AppColors.ivory : AppColors.navy,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
            ),
            child: ChessPieceIcon(
              piece: isWhite ? Piece.whiteKing : Piece.blackKing,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ivory,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                if (isCheck)
                  Text(
                    checkLabel ?? '!',
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            ChessClock.formatDuration(time),
            style: TextStyle(
              color: isLow ? AppColors.danger : AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

}
