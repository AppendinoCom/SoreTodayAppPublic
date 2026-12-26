import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/profile/training_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/option_sheet.dart';
import 'progress_providers.dart';
import 'progress_text.dart';

/// Asks for the lifter's goal, starting from [current], and saves it.
Future<void> pickProgressGoal(
  BuildContext context,
  WidgetRef ref,
  TrainingGoal? current,
) async {
  final l10n = AppLocalizations.of(context);
  final picked = await showOptionSheet<TrainingGoal>(
    context,
    title: l10n.obGoalTitle,
    selected: {?current},
    groups: [
      SheetOptionGroup([
        for (final goal in const [
          TrainingGoal.buildMuscle,
          TrainingGoal.getStronger,
          TrainingGoal.loseFat,
          TrainingGoal.generalFitness,
        ])
          SheetOption(goal, goalName(l10n, goal)),
      ]),
    ],
  );
  final goal = picked?.firstOrNull;
  if (goal == null || goal == current) return;
  await setProgressGoal(ref, goal);
}
