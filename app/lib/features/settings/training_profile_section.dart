import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../generate/smart_entry.dart';
import 'cardio_settings_row.dart';
import 'settings_widgets.dart';

/// The way to the training profile the Smart workout follows, to the
/// cardio settings and to the exercise library.
class TrainingProfileSection extends ConsumerWidget {
  const TrainingProfileSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsGroup(
      label: l10n.profileSettingsGroup,
      children: [
        SettingsTile(
          key: const Key('settings_training_profile'),
          icon: Icons.flag_outlined,
          color: c.acd,
          tint: c.acl,
          title: l10n.profileTitle,
          subtitle: trainingProfileSubtitle(context, ref),
          onTap: () => context.push(trainingProfileRoute),
        ),
        const CardioSettingsRow(),
        SettingsTile(
          key: const Key('settings_exercises'),
          icon: Icons.menu_book_rounded,
          color: c.acd,
          tint: c.acl,
          title: l10n.tabExercises,
          subtitle: l10n.profileExercisesHint,
          onTap: () => context.push(exercisesRoute),
        ),
      ],
    );
  }
}
