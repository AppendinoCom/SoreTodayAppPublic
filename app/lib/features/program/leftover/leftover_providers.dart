import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/calendar/lifter_calendar.dart';
import '../../../domain/run/leftover_behavior.dart';
import '../../../domain/run/week_leftover.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../run_state.dart';

/// The synced settings about a week that ends with days left (ADR 0007),
/// and where the lifter's weeks begin.
class LeftoverSettings {
  const LeftoverSettings({
    this.behavior = LeftoverBehavior.ask,
    this.answer,
    this.firstWeekday = DateTime.monday,
  });

  final LeftoverBehavior behavior;
  final LeftoverAnswer? answer;

  /// ISO, 1 Monday … 7 Sunday: the synced `calendar.firstWeekday`.
  final int firstWeekday;
}

final leftoverSettingsProvider = FutureProvider<LeftoverSettings>((ref) async {
  ref.watch(dataEpochProvider);
  final all = await ref.watch(settingsRepositoryProvider).all();
  final first = all[firstWeekdaySetting];
  return LeftoverSettings(
    behavior: LeftoverBehavior.of(all[LeftoverBehavior.settingKey]),
    answer: LeftoverAnswer.of(all[LeftoverAnswer.settingKey]),
    firstWeekday: first is int && first >= 1 && first <= 7
        ? first
        : DateTime.monday,
  );
});

/// Saves what happens when a week ends with days left.
Future<void> setLeftoverBehavior(
  WidgetRef ref,
  LeftoverBehavior behavior,
) async {
  await ref
      .read(settingsRepositoryProvider)
      .put(LeftoverBehavior.settingKey, behavior.value);
  ref.invalidate(leftoverSettingsProvider);
}

/// The leftover of the run's week up next and what Today does about it.
class LeftoverState {
  const LeftoverState({
    required this.run,
    required this.leftover,
    required this.prompt,
  });

  final RunState run;
  final WeekLeftover leftover;
  final LeftoverPrompt prompt;

  String get key => leftover.keyOf(run.run.program.id, run.run.cycle);
}

/// `null` without a run, for a paused one, without a leftover, or once
/// the lifter answered.
final leftoverStateProvider = Provider<LeftoverState?>((ref) {
  final run = ref.watch(runStateProvider).value;
  final settings = ref.watch(leftoverSettingsProvider).value;
  if (run == null || run.run.isPaused || settings == null) return null;
  final now = ref.watch(clockProvider)();
  final leftover = weekLeftoverOf(
    run.progress,
    now: now,
    utcOffsetMinutes: now.timeZoneOffset.inMinutes,
    firstWeekday: settings.firstWeekday,
  );
  final prompt = leftoverPromptOf(
    leftover,
    key: leftover?.keyOf(run.run.program.id, run.run.cycle) ?? '',
    behavior: settings.behavior,
    answer: settings.answer,
    today: CalendarDay.of(now).toString(),
  );
  if (leftover == null || prompt == LeftoverPrompt.none) return null;
  return LeftoverState(run: run, leftover: leftover, prompt: prompt);
});
