import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/game_enums.dart';

class MoveHistoryList extends StatelessWidget {
  const MoveHistoryList({
    super.key,
    required this.moves,
    required this.emptyLabel,
  });

  final List<MoveRecord> moves;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (moves.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            emptyLabel,
            style: TextStyle(color: AppColors.ivory.withValues(alpha: 0.6)),
          ),
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < moves.length; i += 2) {
      final white = moves[i];
      final black = i + 1 < moves.length ? moves[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '${(i ~/ 2) + 1}.',
                  style: const TextStyle(color: AppColors.gold),
                ),
              ),
              Expanded(
                child: Text(
                  white.san,
                  style: const TextStyle(color: AppColors.ivory),
                ),
              ),
              Expanded(
                child: Text(
                  black?.san ?? '',
                  style: const TextStyle(color: AppColors.ivory),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      children: rows,
    );
  }
}
