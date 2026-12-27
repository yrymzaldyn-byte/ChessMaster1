import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gold_components.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../domain/player_profiles.dart';

class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key});

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  late final TextEditingController _whiteController;
  late final TextEditingController _blackController;

  @override
  void initState() {
    super.initState();
    final profiles = context.read<AppState>().profiles;
    _whiteController = TextEditingController(text: profiles.whiteName);
    _blackController = TextEditingController(text: profiles.blackName);
  }

  @override
  void dispose() {
    _whiteController.dispose();
    _blackController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final appState = context.read<AppState>();
    await appState.updateProfiles(
      PlayerProfiles(
        whiteName: _whiteController.text.trim(),
        blackName: _blackController.text.trim(),
      ),
    );
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.profileSaved)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PremiumScaffold(
      title: l10n.playerProfiles,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                SectionHeading(l10n.white),
                const SizedBox(height: 12),
                TextField(
                  controller: _whiteController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.whitePlayerName,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(14),
                      child: _ColorDot(isWhite: true),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SectionHeading(l10n.black),
                const SizedBox(height: 12),
                TextField(
                  controller: _blackController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    labelText: l10n.blackPlayerName,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(14),
                      child: _ColorDot(isWhite: false),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                GoldActionButton(
                  label: l10n.save,
                  icon: Icons.save_outlined,
                  expand: true,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.isWhite});

  final bool isWhite;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isWhite ? AppColors.ivory : AppColors.navyDark,
        border: Border.all(color: AppColors.gold, width: 1.2),
      ),
    );
  }
}
