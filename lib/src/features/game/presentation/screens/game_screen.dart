import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gold_components.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../domain/models/game_enums.dart';
import '../controllers/game_controller.dart';
import '../widgets/chess_board.dart';
import '../widgets/game_result_dialog.dart';
import '../widgets/move_history_list.dart';
import '../widgets/player_clock_card.dart';
import '../widgets/promotion_dialog.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appState = context.read<AppState>();

    return ChangeNotifierProvider<GameController>(
      create: (_) => GameController(
        appState: appState,
        whiteFallback: l10n.white,
        blackFallback: l10n.black,
      ),
      child: const _GameView(),
    );
  }
}

class _GameView extends StatefulWidget {
  const _GameView();

  @override
  State<_GameView> createState() => _GameViewState();
}

class _GameViewState extends State<_GameView> {
  GameEndReason? _shownResult;
  bool _promotionDialogOpen = false;
  late final GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<GameController>();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final controller = _controller;
    final result = controller.result;

    if (result == null) {
      _shownResult = null;
    } else if (result.reason != _shownResult) {
      _shownResult = result.reason;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showResultDialog(controller, result);
      });
    }

    if (controller.pendingPromotion != null && !_promotionDialogOpen) {
      _promotionDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showPromotionDialog(controller);
      });
    } else if (controller.pendingPromotion == null) {
      _promotionDialogOpen = false;
    }
  }

  Future<void> _showPromotionDialog(GameController controller) async {
    final l10n = AppLocalizations.of(context)!;
    final role = await showPromotionDialog(
      context: context,
      side: controller.turn,
      title: l10n.promotion,
      subtitle: l10n.choosePromotionPiece,
      labels: {
        Role.queen: l10n.queen,
        Role.rook: l10n.rook,
        Role.bishop: l10n.bishop,
        Role.knight: l10n.knight,
      },
    );
    _promotionDialogOpen = false;
    if (!mounted) return;
    if (role == null) {
      controller.cancelPromotion();
    } else {
      controller.completePromotion(role);
    }
  }

  void _showResultDialog(GameController controller, GameResult result) {
    final l10n = AppLocalizations.of(context)!;
    final winnerName = result.winner == null
        ? ''
        : controller.playerName(result.winner!);
    final title = switch (result.reason) {
      GameEndReason.checkmate => l10n.checkmate,
      GameEndReason.stalemate => l10n.stalemate,
      GameEndReason.timeout => l10n.timeOut,
      _ => l10n.gameOver,
    };
    final body = switch (result.reason) {
      GameEndReason.checkmate => '${l10n.winner}: $winnerName',
      GameEndReason.stalemate => l10n.drawByStalemate,
      GameEndReason.insufficientMaterial =>
        l10n.drawByInsufficientMaterial,
      GameEndReason.fiftyMoveRule => l10n.drawByFiftyMoveRule,
      GameEndReason.threefoldRepetition => l10n.drawByThreefoldRepetition,
      GameEndReason.timeout =>
        result.winner == Side.white
            ? l10n.blackTimeOut
            : l10n.whiteTimeOut,
      GameEndReason.resignation => '${l10n.winner}: $winnerName',
    };

    showGameResultDialog(
      context: context,
      title: title,
      body: body,
      newGameLabel: l10n.newGame,
      homeLabel: l10n.backToHome,
      onNewGame: controller.newGame,
      onHome: () => Navigator.of(context).popUntil(
        (route) => route.settings.name == AppRoutes.home,
      ),
    );
  }

  Future<void> _confirmResign(GameController controller) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.navySurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.gold),
        ),
        title: Text(
          l10n.resignConfirmTitle,
          style: const TextStyle(color: AppColors.gold),
        ),
        content: Text(
          l10n.resignConfirmBody,
          style: const TextStyle(color: AppColors.ivory),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.confirm,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) controller.resign();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<GameController>();

    return PremiumScaffold(
      title: l10n.gameScreenTitle,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PlayerClockCard(
                      side: Side.black,
                      name: controller.blackName,
                      time: controller.blackRemaining,
                      isActive: !controller.isGameOver &&
                          controller.turn == Side.black,
                      isCheck: controller.isInCheck &&
                          controller.turn == Side.black,
                      checkLabel: l10n.onCheck,
                    ),
                    const SizedBox(height: 12),
                    ChessBoard(
                      position: controller.position,
                      legalTargets: controller.legalTargets,
                      selectedSquare: controller.selectedSquare,
                      lastMove: controller.lastMove,
                      onSquareTap: controller.selectSquare,
                    ),
                    const SizedBox(height: 12),
                    PlayerClockCard(
                      side: Side.white,
                      name: controller.whiteName,
                      time: controller.whiteRemaining,
                      isActive: !controller.isGameOver &&
                          controller.turn == Side.white,
                      isCheck: controller.isInCheck &&
                          controller.turn == Side.white,
                      checkLabel: l10n.onCheck,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${l10n.turn}: ${controller.playerName(controller.turn)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.goldSoft,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.legalMovesHint,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.ivory.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        GoldActionButton(
                          label: l10n.newGame,
                          icon: Icons.add_circle_outline,
                          onPressed: () {
                            _shownResult = null;
                            controller.newGame();
                          },
                        ),
                        GoldActionButton(
                          label: l10n.undo,
                          icon: Icons.undo_rounded,
                          outlined: true,
                          onPressed: controller.canUndo
                              ? () {
                                  _shownResult = null;
                                  controller.undo();
                                }
                              : null,
                        ),
                        GoldActionButton(
                          label: l10n.restart,
                          icon: Icons.restart_alt_rounded,
                          outlined: true,
                          onPressed: () {
                            _shownResult = null;
                            controller.restart();
                          },
                        ),
                        GoldActionButton(
                          label: l10n.resign,
                          icon: Icons.flag_outlined,
                          outlined: true,
                          danger: true,
                          onPressed: controller.isGameOver
                              ? null
                              : () => _confirmResign(controller),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionHeading(l10n.moveHistory),
                    const SizedBox(height: 8),
                    Card(
                      child: SizedBox(
                        height: 170,
                        child: MoveHistoryList(
                          moves: controller.moves,
                          emptyLabel: l10n.noMovesYet,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}
