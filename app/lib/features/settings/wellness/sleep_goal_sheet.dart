import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/settings/wellness_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../wellness/wellness.dart' show durationText;

/// The steps of the sleep goal.
const sleepGoalStep = 15;

/// Asks for the sleep goal, from [current]: 15-minute steps from 6 h to
/// 10 h. Gives back the goal picked, or `null` when the sheet was left.
Future<int?> showSleepGoalSheet(BuildContext context, {required int current}) =>
    showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _SleepGoalSheet(current: current),
    );

class _SleepGoalSheet extends StatefulWidget {
  const _SleepGoalSheet({required this.current});

  final int current;

  @override
  State<_SleepGoalSheet> createState() => _SleepGoalSheetState();
}

class _SleepGoalSheetState extends State<_SleepGoalSheet> {
  late var _minutes = widget.current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    const min = WellnessPrefs.minSleepGoalMinutes;
    const max = WellnessPrefs.maxSleepGoalMinutes;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.wlSleepGoal,
              style: AppText.cardTitle.copyWith(color: c.tx),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.wlSleepGoalBody,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
            const SizedBox(height: 18),
            Text(
              durationText(l10n, _minutes),
              key: const Key('sleep_goal_value'),
              textAlign: TextAlign.center,
              style: AppText.big.copyWith(color: c.tx),
            ),
            Slider(
              key: const Key('sleep_goal_slider'),
              value: _minutes.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: (max - min) ~/ sleepGoalStep,
              onChanged: (value) => setState(() => _minutes = value.round()),
            ),
            Text(
              l10n.wlSleepGoalSteps,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: c.mu),
            ),
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('sleep_goal_done'),
              onPressed: () => Navigator.of(context).pop(_minutes),
              child: Text(l10n.wlDone),
            ),
          ],
        ),
      ),
    );
  }
}
