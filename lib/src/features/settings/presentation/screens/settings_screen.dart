import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gold_components.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../domain/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appState = context.watch<AppState>();
    final settings = appState.settings;

    return PremiumScaffold(
      title: l10n.settings,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                SectionHeading(l10n.language),
                const SizedBox(height: 12),
                Card(
                  child: RadioGroup<String>(
                    groupValue: settings.localeCode,
                    onChanged: (value) {
                      if (value == null) return;
                      appState.updateSettings(
                        settings.copyWith(localeCode: value),
                      );
                    },
                    child: Column(
                      children: [
                        for (final option in const ['system', 'en', 'ar'])
                          RadioListTile<String>(
                            value: option,
                            title: Text(
                              switch (option) {
                                'en' => l10n.english,
                                'ar' => l10n.arabic,
                                _ => l10n.systemDefault,
                              },
                              style: const TextStyle(color: AppColors.ivory),
                            ),
                            fillColor: WidgetStateProperty.resolveWith(
                              (states) => states.contains(WidgetState.selected)
                                  ? AppColors.gold
                                  : AppColors.ivory,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeading(l10n.timeControl),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final minutes
                            in AppConstants.supportedMinuteOptions)
                          ChoiceChip(
                            label: Text('$minutes ${l10n.minutes}'),
                            selected: settings.timeControlMinutes == minutes,
                            onSelected: (_) => appState.updateSettings(
                              settings.copyWith(
                                timeControlMinutes:
                                    AppSettings.normalizeTimeControl(minutes),
                              ),
                            ),
                            backgroundColor: AppColors.navyDark,
                            selectedColor: AppColors.gold,
                            labelStyle: TextStyle(
                              color: settings.timeControlMinutes == minutes
                                  ? AppColors.navyDark
                                  : AppColors.ivory,
                              fontWeight: FontWeight.w700,
                            ),
                            side: BorderSide(
                              color: AppColors.gold.withValues(alpha: 0.4),
                            ),
                            showCheckmark: false,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.timeControlNote,
                  style: const TextStyle(
                    color: AppColors.goldSoft,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeading(l10n.appearance),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.palette_outlined,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.themeNote,
                            style: const TextStyle(color: AppColors.ivory),
                          ),
                        ),
                      ],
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
