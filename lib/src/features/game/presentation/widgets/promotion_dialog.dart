import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'chess_piece_icon.dart';

Future<Role?> showPromotionDialog({
  required BuildContext context,
  required Side side,
  required String title,
  required String subtitle,
  required Map<Role, String> labels,
}) {
  return showDialog<Role>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        backgroundColor: AppColors.navySurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        title: Text(
          title,
          style: const TextStyle(color: AppColors.gold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.ivory),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final role in const [
                  Role.queen,
                  Role.rook,
                  Role.bishop,
                  Role.knight,
                ])
                  _PromotionChoice(
                    piece: Piece(color: side, role: role),
                    label: labels[role] ?? role.name,
                    onTap: () => Navigator.of(context).pop(role),
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _PromotionChoice extends StatelessWidget {
  const _PromotionChoice({
    required this.piece,
    required this.label,
    required this.onTap,
  });

  final Piece piece;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChessPieceIcon(piece: piece, size: 44),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(color: AppColors.ivory, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
