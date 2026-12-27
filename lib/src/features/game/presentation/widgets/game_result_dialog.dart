import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gold_components.dart';

Future<void> showGameResultDialog({
  required BuildContext context,
  required String title,
  required String body,
  required String newGameLabel,
  required String homeLabel,
  required VoidCallback onNewGame,
  required VoidCallback onHome,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.navySurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.gold),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.gold,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          body,
          style: const TextStyle(color: AppColors.ivory, fontSize: 16),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          GoldActionButton(
            label: homeLabel,
            outlined: true,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onHome();
            },
          ),
          GoldActionButton(
            label: newGameLabel,
            onPressed: () {
              Navigator.of(dialogContext).pop();
              onNewGame();
            },
          ),
        ],
      );
    },
  );
}
