import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/history_providers.dart';
import '../../data/today_training_providers.dart';
import '../../domain/model/program.dart';
import '../../domain/model/workout.dart';
import '../../domain/stats/workout_names.dart';
import '../../domain/today/today_training.dart';
import '../../domain/week_planner/planned_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../cardio/cardio_labels.dart';
import '../cardio/cardio_settings_sheet.dart';
import '../common/cardio_text.dart';
import '../today/day_advice_providers.dart';
import 'proposal_day.dart';
import 'sentence_case.dart';
import '../../domain/model/workout_time.dart';

export '../today/day_advice_providers.dart';

/// The day a suggestion is for inside a sentence: `today`,
/// `tomorrow · Thursday`, `Friday · in 2 days`.
String proposalDayInline(AppLocalizations l10n, ProposalDay day) {
  if (day.isToday) return l10n.daTodayInline;
  final weekday = DateFormat.EEEE(l10n.localeName).format(day.day.at(12, 0));
  return day.isTomorrow
      ? l10n.daTomorrowInline(weekday)
      : l10n.tsInDays(weekday, day.daysAway);
}

/// What today's training was, for the sentences that name it.
class TodayDone {
  const TodayDone({this.lifting = const [], this.cardio = const []});

  /// Each lifting workout finished today, first to last.
  final List<({String title, int minutes})> lifting;

  /// The cardio sessions of today, first to last.
  final List<DoneCardio> cardio;

  bool get isEmpty => lifting.isEmpty && cardio.isEmpty;
}

/// Why [advice] is for its day, in the words every screen uses.
/// [liftedWhat] names today's lifting; [cardioWhat] today's cardio, from
/// [store] when another app recorded it.
String adviceWhyText(
  AppLocalizations l10n,
  DayAdvice advice, {
  String liftedWhat = '',
  String cardioWhat = '',
  String? store,
}) {
  final when = proposalDayInline(l10n, advice.day);
  final cardio = advice.kind == PlannedKind.cardio;
  final why = switch (advice.why) {
    AdviceWhy.inProgress => l10n.daWhyInProgress,
    AdviceWhy.nothingYet => cardio ? l10n.daWhyNoCardio : l10n.daWhyNoLifting,
    AdviceWhy.plannedToday => l10n.daWhyPlanned,
    AdviceWhy.weekNeedsToday => l10n.daWhyWeekNeeds,
    AdviceWhy.afterLifting => l10n.daWhyAfterLifting,
    AdviceWhy.doneToday when cardio =>
      store == null
          ? l10n.daWhyCardioDone(when, cardioWhat)
          : l10n.daWhyCardioDoneFrom(when, cardioWhat, store),
    AdviceWhy.doneToday => l10n.daWhyLifted(when, liftedWhat),
    AdviceWhy.trainedToday when cardio => l10n.daWhyLiftedNoCardio(
      when,
      liftedWhat,
    ),
    AdviceWhy.trainedToday =>
      store == null
          ? l10n.daWhyCardioCounts(when, cardioWhat)
          : l10n.daWhyCardioCountsFrom(when, cardioWhat, store),
  };
  return l10n.asSentence(why);
}

/// `Based on what you trained today, Apple Health included, your
/// recovery and your week plan.`
String adviceBasisText(
  AppLocalizations l10n,
  PlannedKind kind,
  AdviceBasis basis,
) {
  final parts = [
    if (basis.trainedToday)
      basis.fromHealth
          ? l10n.daPartTodayHealth(importStoreName(l10n, basis.healthOrigin))
          : l10n.daPartToday,
    if (kind == PlannedKind.strength) l10n.daPartRecovery,
    if (basis.cardioGoal) l10n.daPartCardioGoal,
    if (basis.weekPlan) l10n.daPartWeekPlan,
  ];
  final list = switch (parts) {
    [final a] => a,
    [final a, final b] => l10n.daJoin2(a, b),
    [final a, final b, final c] => l10n.daJoin3(a, b, c),
    [...final rest, final last] => l10n.daJoin2(rest.join(', '), last),
    [] => l10n.daPartRecovery,
  };
  return l10n.daBasis(list);
}

/// The word under a quick start: `For today`, `Done today`, `In progress`.
String adviceCaption(AppLocalizations l10n, DayAdvice advice) =>
    advice.inProgress
    ? l10n.daCaptionInProgress
    : advice.forToday
    ? l10n.daCaptionToday
    : l10n.daCaptionDone;

/// Today's training, read from the log and the cardio done today.
TodayDone todayDoneOf(WidgetRef ref, AppLocalizations l10n) {
  final training = ref.watch(todayTrainingProvider);
  final log = ref.watch(trainingLogProvider).value ?? const <Workout>[];
  final programs = ref.watch(programsProvider).value ?? const {};
  final ids = training.strengthWorkoutIds;
  return TodayDone(
    lifting: [
      for (final w in log)
        if (ids.contains(w.id) && w.completedAt != null)
          (
            title: workoutName(l10n, programs, w),
            minutes: activeTime(w, w.completedAt!).inMinutes,
          ),
    ],
    cardio: training.cardioSessions,
  );
}

/// A finished workout's name: its program day's, its own, its plan's, else
/// `Workout`.
String workoutName(
  AppLocalizations l10n,
  Map<String, Program> programs,
  Workout workout,
) {
  final title = workoutTitle(programs, workout);
  if (title != null) return title;
  final plan = workout.plan?.name.trim() ?? '';
  return plan.isNotEmpty ? plan : l10n.tsWorkout;
}

/// The day a suggestion is for and why, with what it is based on and the
/// way to change that: the same on every screen that suggests training.
class DayAdviceNote extends ConsumerWidget {
  const DayAdviceNote(this.advice, {super.key});

  final DayAdvice advice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final done = todayDoneOf(ref, l10n);
    final unit = ref.watch(distanceUnitProvider);
    final cardio =
        done.cardio.where((d) => d.coversCardio).firstOrNull ??
        done.cardio.firstOrNull;
    final basis = ref.watch(adviceBasisProvider(advice.kind));
    final why = adviceWhyText(
      l10n,
      advice,
      liftedWhat: done.lifting.firstOrNull?.title ?? '',
      cardioWhat: cardio == null ? '' : doneCardioWhat(l10n, cardio, unit),
      store: cardio != null && cardio.imported
          ? importStoreName(l10n, cardio.importedFrom)
          : null,
    );
    return Column(
      key: const ValueKey('day_advice'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!advice.inProgress) ...[
          ProposalDayPill(advice.day),
          const SizedBox(height: 6),
        ],
        Text(
          why,
          key: const ValueKey('day_advice_why'),
          style: AppText.secondary.copyWith(
            color: c.tx,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          adviceBasisText(l10n, advice.kind, basis),
          key: const ValueKey('day_advice_basis'),
          style: AppText.caption.copyWith(color: c.mu),
        ),
        _ChangeLink(kind: advice.kind, weekPlan: basis.weekPlan),
      ],
    );
  }
}

/// The way to the inputs: the week plan, else the training profile or
/// the cardio settings.
class _ChangeLink extends StatelessWidget {
  const _ChangeLink({required this.kind, required this.weekPlan});

  final PlannedKind kind;
  final bool weekPlan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, open) = weekPlan
        ? (l10n.daChangeWeekPlan, () => context.push(plannedWeekRoute))
        : kind == PlannedKind.cardio
        ? (l10n.daChangeCardio, () => showCardioSettingsSheet(context))
        : (l10n.daChangeProfile, () => context.push(trainingProfileRoute));
    return TextButton.icon(
      key: const ValueKey('day_advice_change'),
      onPressed: open,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 36),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(Icons.tune_rounded, size: 16),
      label: Text(label),
    );
  }
}
