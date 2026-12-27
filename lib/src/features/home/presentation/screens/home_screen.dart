import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gold_components.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../settings/domain/app_settings.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appState = context.watch<AppState>();
    final selectedMinutes = appState.settings.timeControlMinutes;

    return PremiumScaffold(
      title: l10n.appTitle,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                _HeroCard(
                  title: l10n.appTitle,
                  subtitle: l10n.homeSubtitle,
                ),
                const SizedBox(height: 28),
                SectionHeading(l10n.timeControl),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final minutes
                        in AppConstants.supportedMinuteOptions)
                      _TimeChip(
                        minutes: minutes,
                        label: '$minutes ${l10n.minutes}',
                        selected: minutes == selectedMinutes,
                        onTap: () => appState.updateSettings(
                          appState.settings.copyWith(
                            timeControlMinutes: AppSettings
                                .normalizeTimeControl(minutes),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                GoldActionButton(
                  label: l10n.playNow,
                  icon: Icons.play_arrow_rounded,
                  expand: true,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.game),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GoldActionButton(
                        label: l10n.settings,
                        icon: Icons.settings_outlined,
                        outlined: true,
                        expand: true,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.settings),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GoldActionButton(
                        label: l10n.profiles,
                        icon: Icons.person_outline_rounded,
                        outlined: true,
                        expand: true,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.profiles),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.touch_app_outlined,
                      color: AppColors.gold,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.localTwoPlayer,
                      style: TextStyle(
                        color: AppColors.ivory.withValues(alpha: 0.7),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.gold.withValues(alpha: 0.25),
                    AppColors.gold.withValues(alpha: 0.04),
                  ],
                ),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
              ),
              alignment: Alignment.center,
              child: const Text(
                '♞',
                style: TextStyle(
                  fontSize: 56,
                  color: AppColors.gold,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      blurRadius: 6,
                      offset: Offset(2, 3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.ivory.withValues(alpha: 0.82),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.minutes,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int minutes;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: AppColors.navySurface,
      selectedColor: AppColors.gold,
      labelStyle: TextStyle(
        color: selected ? AppColors.navyDark : AppColors.ivory,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: selected ? AppColors.gold : AppColors.gold.withValues(alpha: 0.3),
      ),
      showCheckmark: false,
      tooltip: '$minutes',
    );
  }
}
