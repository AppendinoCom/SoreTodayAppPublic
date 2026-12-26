import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../data/week_plan_providers.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/week_planner/week_edits.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../domain/wellness/readiness_offer.dart';
import '../../week_planner/week_planner.dart';
import '../wellness_providers.dart';
import 'readiness_providers.dart';

final readinessActionsProvider = Provider(ReadinessActions.new);

/// What the day's answers do (docs/WELLNESS.md §3.4,
/// READINESS_PLAN.md §11.3). Nothing changes by itself: each is the
/// lifter's pick, for that day only, and each can be undone.
class ReadinessActions {
  ReadinessActions(this._ref);

  final Ref _ref;

  CalendarDay get _today => _ref.read(wellnessTodayProvider);

  /// Keeps [choice] as today's answer to the offer on show, with the
  /// morning's band, score and confidence; `null` forgets it, so the
  /// offer comes back (*Change*, *Undo*). Answers older than
  /// [ReadinessAnswers.daysKept] days go at the same time. From the Smart
  /// workout screen ([smart]) the offer is the lifting one even with
  /// nothing planned; the answer is the day's, the same as on Today.
  Future<void> answer(ReadinessChoice? choice, {bool smart = false}) async {
    final today = _today;
    final prefs = await _ref.read(prefsProvider.future);
    final view = smart
        ? _ref.read(smartReadinessViewProvider)
        : _ref.read(readinessViewProvider(today));
    final plan = view.readinessPlan;
    final readiness = view.readiness;
    await _ref.read(prefsProvider.notifier).setAll({
      for (final key in prefs.wellness.planAnswers.staleKeys(today)) key: null,
      ReadinessAnswers.settingsKeyOf(today): choice == null
          ? null
          : ReadinessAnswer(
              level: plan.level,
              choice: choice,
              restFirst: plan.restFirst,
              cardioOnly: view.offer?.kind == ReadinessOfferKind.cardio,
              band: readiness?.band,
              score: readiness?.score,
              confidence: plan.confidence,
              at: _ref.read(clockProvider)().toUtc(),
            ).toJson(),
    });
  }

  /// Moves today's session to tomorrow: an item of the weekly plan goes
  /// itself, a program day or a routine with the day move. `null` when it
  /// cannot, else how to take it back.
  Future<Future<void> Function()?> moveToTomorrow() async {
    final today = _today;
    final tomorrow = today.addDays(1);
    final item = _ref.read(readinessViewProvider(today)).plan.item;
    if (item != null) {
      if (!canMoveSession(item, tomorrow, today)) return null;
      final planner = _ref.read(plannerActionsProvider);
      // Answered first: once the session is gone the offer is too, and
      // with it the level the answer is about.
      await answer(ReadinessChoice.move);
      await planner.saveActivity(item.copyWith(day: tomorrow));
      return () async {
        await planner.saveActivity(item);
        await answer(null);
      };
    }
    final actions = _ref.read(weekPlanActionsProvider);
    final move = await actions.move(today, tomorrow);
    if (move == null) return null;
    await answer(ReadinessChoice.move);
    return () async {
      await actions.undoMove(move);
      await answer(null);
    };
  }
}
