import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';

import '../common/choices/choice_group.dart';
import '../common/choices/choice_sheet.dart';
import '../common/choices/stepper_row.dart';
import '../common/choices/value_row.dart';
import '../common/option_sheet.dart';
import '../../domain/profile/training_profile.dart';
import '../../domain/week_planner/planner_input.dart';
import '../../l10n/generated/app_localizations.dart';
import 'planner_providers.dart';
import 'planner_text.dart';

/// Sets the planner up in a few taps: the goal and the lifting days only
/// when the profile does not know them yet, then cardio and rest days.
/// Returns whether the lifter saved.
Future<bool> showPlannerSetup(BuildContext context, PlannerSetup setup) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.c.bg,
    builder: (context) => _SetupSheet(setup: setup),
  );
  return saved ?? false;
}

class _SetupSheet extends ConsumerStatefulWidget {
  const _SetupSheet({required this.setup});

  final PlannerSetup setup;

  @override
  ConsumerState<_SetupSheet> createState() => _SetupSheetState();
}

class _SetupSheetState extends ConsumerState<_SetupSheet> {
  late TrainingProfile _profile = widget.setup.profile;
  late PlannerSettings _settings = widget.setup.settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final askProfile = !widget.setup.hasProfile;
    return SingleChildScrollView(
      key: const ValueKey('wp_setup'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: l10n.wpSetupTitle,
            leading: TextButton(
              key: const ValueKey('wp_setup_cancel'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.actionCancel),
            ),
          ),
          if (askProfile) ...[
            ChoiceGroup(
              children: [
                ValueRow(
                  key: const ValueKey('wp_goal'),
                  label: l10n.wpSetupGoal,
                  value: goalText(l10n, _profile.goal),
                  onTap: _pickGoal,
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          ChoiceGroup(
            children: [
              if (askProfile)
                StepperRow<int>(
                  key: const ValueKey('wp_days'),
                  label: l10n.wpSetupDays,
                  values: const [2, 3, 4, 5, 6],
                  value: _profile.daysPerWeek,
                  onChanged: (days) => setState(
                    () => _profile = _profile.copyWith(daysPerWeek: days),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ChoiceGroup(
            children: [
              ChoiceSwitchRow(
                key: const ValueKey('wp_rest'),
                title: l10n.wpSetupRest,
                hint: l10n.wpSetupRestHint,
                value: _settings.minRestDays > 0,
                onChanged: (on) => setState(
                  () => _settings = _settings.copyWith(minRestDays: on ? 1 : 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('wp_setup_done'),
            onPressed: _save,
            child: Text(l10n.wpSetupDone),
          ),
        ],
      ),
    );
  }

  Future<void> _pickGoal() async {
    final l10n = AppLocalizations.of(context);
    final goal = await pickOne<TrainingGoal>(
      context,
      title: l10n.wpSetupGoal,
      selected: _profile.goal,
      options: [
        for (final goal in TrainingGoal.values)
          SheetOption(goal, goalText(l10n, goal)),
      ],
    );
    if (goal != null) setState(() => _profile = _profile.copyWith(goal: goal));
  }

  Future<void> _save() async {
    final actions = ref.read(plannerActionsProvider);
    if (!widget.setup.hasProfile) await actions.saveProfile(_profile);
    await actions.saveSettings(_settings);
    if (mounted) Navigator.of(context).pop(true);
  }
}
