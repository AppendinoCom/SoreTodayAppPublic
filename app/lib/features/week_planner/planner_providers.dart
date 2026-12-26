import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/account/plan_manager_providers.dart';
import '../../data/cardio_providers.dart';
import '../../data/history_providers.dart';
import '../../data/planned_session_providers.dart';
import '../../data/planned_session_repository.dart';
import '../../data/providers.dart';
import '../../data/recovery_providers.dart';
import '../../data/training_profile_providers.dart';
import '../../data/week_plan_providers.dart';
import '../../domain/cardio/cardio_prefs.dart';
import '../../domain/model/week_kind.dart';
import '../../domain/profile/training_profile.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/activity_series.dart';
import '../../domain/week_planner/cardio_needs.dart';
import '../../domain/week_planner/cardio_rebalance.dart';
import '../../domain/week_planner/load_forecast.dart';
import '../../domain/week_planner/strength_sources.dart';
import '../../domain/week_planner/week_actuals.dart';
import '../../domain/week_planner/week_edits.dart';
import '../../domain/week_planner/week_planner.dart';
import '../../domain/week_planner/week_progress.dart';
import '../program/program.dart';
import 'forecast_providers.dart';

/// What the lifter told the app that the planner needs, as stored.
class PlannerSetup {
  const PlannerSetup({
    required this.profile,
    required this.hasProfile,
    required this.settings,
    required this.hasSettings,
    this.cardio,
  });

  final TrainingProfile profile;
  final bool hasProfile;
  final PlannerSettings settings;

  /// Whether the lifter set the planner up; until then the week screen
  /// welcomes them.
  final bool hasSettings;

  /// The lifter's cardio settings; `null` when they never set any.
  final CardioPrefs? cardio;

  /// The cardio settings in force: the lifter's, else their goal's.
  CardioPrefs get cardioPrefs => cardio ?? CardioPrefs.defaultFor(profile.goal);
}

final plannerSetupProvider = FutureProvider<PlannerSetup>((ref) async {
  ref.watch(dataEpochProvider);
  final setup = await ref.watch(trainingSetupProvider.future);
  final all = await ref.watch(settingsRepositoryProvider).all();
  final stored = all[PlannerSettings.settingsKey];
  final cardio = all[cardioPrefsKey];
  return PlannerSetup(
    profile: setup.profile,
    hasProfile: setup.hasProfile,
    settings: PlannerSettings.fromJson(stored),
    hasSettings: stored != null,
    cardio: cardio == null
        ? null
        : CardioPrefs.fromJson(cardio, goal: setup.profile.goal),
  );
});

/// This week as planned and as done.
class PlannedWeek {
  const PlannedWeek({
    required this.today,
    required this.stored,
    required this.proposal,
    required this.actuals,
    required this.setup,
    required this.weekKind,
    this.workoutIds = const {},
    this.anchor,
  });

  final CalendarDay today;

  /// A day of the week shown when it is not this one.
  final CalendarDay? anchor;

  /// The seven days of the week shown, Monday first; this week unless it
  /// is another one ([plannedWeekAtProvider]).
  List<CalendarDay> get days => (anchor ?? today).week;

  /// Whether it is the week of [today]: the only one the planner plans.
  bool get isCurrent => anchor?.isSameWeek(today) ?? true;

  /// The items the lifter accepted for this week.
  final List<PlannedSession> stored;

  /// What the planner proposes from today on.
  final List<PlannedSession> proposal;
  final Map<CalendarDay, DayActual> actuals;
  final PlannerSetup setup;

  /// The kind of the program's week; normal without a program.
  final WeekKind weekKind;

  /// Every workout of the log, to tell a started item done.
  final Set<String> workoutIds;

  /// Whether the lifter accepted a plan for the week; their own
  /// activities alone are not one.
  bool get isAccepted => stored.any((s) => !s.fixed);

  /// What the week screen shows: the accepted week, its cardio planned
  /// again around what really happened ([rebalanceCardio]), else the
  /// proposal.
  List<PlannedSession> get shown {
    if (!isAccepted) return proposal;
    final target = weekCardioTarget(setup.cardioPrefs, weekKind);
    if (!isCurrent || target == null) return stored;
    return rebalanceCardio(
      stored,
      today: today,
      target: target,
      doneMinutes: actuals.values.fold(0, (sum, d) => sum + d.cardioMinutes),
      sessionMinutes: setup.cardioPrefs.standalone.minutes,
      isDone: (s) => status(s) == PlannedStatus.done,
      isGone: (s) =>
          s.isAfterLifting &&
          (actuals[s.day]?.lifted ?? false) &&
          !(actuals[s.day]?.didAfterLifting ?? false),
    );
  }

  WeekTotals get totals => weekTotals(
    shown,
    actuals,
    cardioTarget: weekCardioTarget(setup.cardioPrefs, weekKind),
  );

  PlannedStatus status(PlannedSession session) => statusOf(
    session,
    today: today,
    actual: actuals[session.day],
    startedIds: workoutIds,
  );

  /// Today's items of the accepted week, rest days left out.
  List<PlannedSession> get todayItems => [
    for (final s in sessionsOn(stored, today))
      if (!s.isRest) s,
  ];

  List<PlannedSession> on(CalendarDay day) => sessionsOn(shown, day);
}

/// This week; `null` while what it is made from loads.
final plannedWeekProvider = Provider<PlannedWeek?>((ref) {
  final setup = ref.watch(plannerSetupProvider).value;
  final stored = ref.watch(storedWeekProvider).value;
  final log = ref.watch(trainingLogProvider).value;
  final exercises = ref.watch(exerciseCatalogueProvider).value;
  final runLoad = ref.watch(runStateProvider);
  final week = ref.watch(weekStateProvider).value;
  if (setup == null || stored == null || log == null || exercises == null) {
    return null;
  }
  if (runLoad.isLoading && !runLoad.hasValue) return null;
  final now = ref.watch(clockProvider)();
  final today = CalendarDay.of(now);
  final cardio = ref.watch(cardioActivitiesProvider);
  final actuals = weekActuals(
    anyDay: today,
    workouts: log,
    exercises: exercises,
    cardio: cardio,
  );
  final run = runLoad.value;
  final follows = run != null && !run.run.isPaused;
  final weekKind = follows ? programWeekKind(run.progress) : WeekKind.normal;
  final strength = follows
      ? programCandidates(
          run.progress,
          exercises,
          moves: week?.moves ?? const [],
          today: today,
        )
      : week != null && !week.plan.isEmpty
      ? routineCandidates(
          plan: week.plan,
          moves: week.moves,
          routines: week.routines,
          exercises: exercises,
          today: today,
        )
      : smartCandidates(
          setup.profile,
          doneSessions: actuals.values.where((d) => d.lifted).length,
        );
  final workoutIds = {for (final w in log) w.id};
  // What was really done replaces the estimate of the lifter's own
  // activity of that day: the done session counts, the plan no more.
  final fixed = [
    for (final s in stored)
      if (s.fixed && !replacedByActual(s, cardio, workoutIds)) s,
  ];
  final input = WeekPlannerInput(
    today: today,
    profile: setup.profile,
    settings: setup.settings,
    strength: strength,
    cardioBudget: _cardioOf(setup, ref, now, weekKind),
    done: [
      for (final day in actuals.values)
        if (!day.day.isAfter(today) && (day.lifted || day.didCardio))
          day.asDone,
    ],
    recovery: ref.watch(recoveryProvider),
    weekKind: weekKind,
    fixed: fixed,
    forecast: weekForecast(
      today: today,
      now: now,
      log: log,
      exercises: exercises,
      plans: fixed,
      cardio: cardio,
    ),
  );
  return PlannedWeek(
    today: today,
    stored: stored,
    proposal: planWeek(input),
    actuals: actuals,
    setup: setup,
    weekKind: weekKind,
    workoutIds: workoutIds,
  );
});

/// The week starting on the Monday given: this week as
/// [plannedWeekProvider] has it; any other with what is kept for it (the
/// lifter's own plans, the weeks of their series) and, once gone, what
/// was done. The planner proposes nothing for another week.
final plannedWeekAtProvider = Provider.autoDispose
    .family<PlannedWeek?, CalendarDay>((ref, monday) {
      final today = CalendarDay.of(ref.watch(clockProvider)());
      if (monday.isSameWeek(today)) return ref.watch(plannedWeekProvider);
      final setup = ref.watch(plannerSetupProvider).value;
      final stored = ref.watch(storedWeekOfProvider(monday)).value;
      final log = ref.watch(trainingLogProvider).value;
      final exercises = ref.watch(exerciseCatalogueProvider).value;
      if (setup == null || stored == null || log == null) return null;
      if (exercises == null) return null;
      return PlannedWeek(
        today: today,
        anchor: monday,
        stored: stored,
        proposal: stored,
        actuals: weekActuals(
          anyDay: monday,
          workouts: log,
          exercises: exercises,
          cardio: ref.watch(cardioActivitiesProvider),
        ),
        setup: setup,
        weekKind: WeekKind.normal,
        workoutIds: {for (final w in log) w.id},
      );
    });

/// How many weeks from this one the week screen shows: 0 this week, 1
/// the next, -1 the last. Back to this week when the screen closes.
final weekOffsetProvider = NotifierProvider.autoDispose<WeekOffset, int>(
  WeekOffset.new,
);

class WeekOffset extends Notifier<int> {
  @override
  int build() => 0;

  void go(int weeks) => state += weeks;

  void thisWeek() => state = 0;
}

CardioBudget _cardioOf(
  PlannerSetup setup,
  Ref ref,
  DateTime now,
  WeekKind weekKind,
) => cardioBudget(
  prefs: setup.cardioPrefs,
  history: ref.watch(cardioActivitiesProvider),
  now: now,
  available: ref.watch(availableCardioProvider),
  weekKind: weekKind,
);

final plannerActionsProvider = Provider((ref) => PlannerActions(ref));

/// What the lifter can do with their planned week.
class PlannerActions {
  PlannerActions(this._ref);

  final Ref _ref;

  PlannedWeek? get _week => _ref.read(plannedWeekProvider);

  /// Keeps [sessions] (the proposal) as this week's plan from today on,
  /// each with an id of its own.
  Future<void> accept(List<PlannedSession> sessions) async {
    final week = _week;
    if (week == null) return;
    await _repository.replaceFrom(week.today, [
      for (final s in sessions)
        if (!s.day.isBefore(week.today)) s.fixed ? s : s.copyWith(id: _newId()),
    ]);
  }

  /// Plans the rest of the week again from what stands now.
  Future<void> regenerate() async {
    final week = _week;
    if (week != null) await accept(week.proposal);
  }

  Future<void> move(String id, CalendarDay to) =>
      _edit((items, today) => moveSession(items, id, to, today));

  Future<void> swap(CalendarDay a, CalendarDay b) =>
      _edit((items, today) => swapDays(items, a, b, today));

  Future<void> remove(String id) =>
      _edit((items, today) => removeSession(items, id));

  Future<void> add(PlannedSession session) => _edit(
    (items, today) => addSession(items, session.copyWith(id: _newId())),
  );

  /// Marks [session] as started as the workout [workoutId]. Starting from
  /// a proposal accepts it. While a coach manages the plan the planned
  /// sessions are theirs and the server would not keep the mark: the
  /// workout is still logged, only the link is left out.
  Future<void> link(PlannedSession session, String workoutId) async {
    if (_ref.read(planManagerProvider).value != null) return;
    final week = _week;
    if (week != null && !week.isAccepted) {
      return accept([
        for (final s in week.proposal)
          s.id == session.id ? s.copyWith(workoutId: workoutId) : s,
      ]);
    }
    await _repository.save(session.copyWith(workoutId: workoutId));
  }

  /// Keeps the lifter's own [activity], new or edited. In an accepted
  /// week it goes in after what its day has; a rest day they keep takes
  /// the day from what the planner put there. Any other day (before the
  /// week is accepted, or in the next one) keeps it as it is.
  ///
  /// A new one that repeats is kept as the template of its series and
  /// shows each week (`activity_series.dart`). A week of a series changes
  /// on its own, or with [everyWeek] the series does (its template, from
  /// its own day; the week changed keeps its row if it has one).
  Future<void> saveActivity(
    PlannedSession activity, {
    bool everyWeek = false,
  }) async {
    if (activity.isSeries) {
      await _repository.save(activity);
      return _addToWeek(occurrenceOf(activity, activity.day));
    }
    final seriesId = activity.seriesId;
    if (everyWeek && seriesId != null) {
      final template = await _repository.template(seriesId);
      if (template != null) {
        await _repository.save(_asTemplate(template, activity));
      }
      final stored = _week?.stored.firstWhereOrNull((s) => s.id == activity.id);
      if (stored == null || stored.generated) return;
    }
    await _addToWeek(activity);
  }

  /// [template] with what [week] now says, on its own day and repeat.
  PlannedSession _asTemplate(PlannedSession template, PlannedSession week) {
    final plan = week.activity!;
    return PlannedSession.ofActivity(
      id: template.id,
      day: template.day,
      minutes: week.minutes,
      title: week.title,
      strength: week.strength,
      cardio: week.cardio,
      activity: ActivityPlan(
        type: plan.type,
        modality: plan.modality,
        distanceKm: plan.distanceKm,
        effort: plan.effort,
        importance: plan.importance,
        repeat: template.activity?.repeat ?? const ActivityRepeat(),
      ),
    );
  }

  Future<void> _addToWeek(PlannedSession activity) async {
    final week = _week;
    final inWeek =
        week != null &&
        week.isAccepted &&
        activity.day.isSameWeek(week.today) &&
        !activity.day.isBefore(week.today);
    if (!inWeek) {
      if (!activity.generated) await _repository.save(activity);
      return;
    }
    await _edit((items, today) {
      final others = [
        for (final s in items)
          if (s.id != activity.id &&
              !(activity.isRest && s.day == activity.day && !s.fixed))
            s,
      ];
      return addSession(others, activity);
    });
  }

  /// Takes the lifter's own [activity] out of the plan. A week of a
  /// series is skipped, the series kept; with [everyWeek] the series ends
  /// before that week.
  Future<void> removeActivity(
    PlannedSession activity, {
    bool everyWeek = false,
  }) async {
    final seriesId = activity.seriesId;
    if (seriesId != null) {
      if (everyWeek) return _repository.endSeries(seriesId, activity.day);
      return markActivity(activity, skipped: true);
    }
    final id = activity.id;
    final week = _week;
    if (week != null && week.isAccepted && week.stored.any((s) => s.id == id)) {
      return remove(id);
    }
    await _repository.delete(id);
  }

  /// Marks the lifter's own [activity] done or skipped (or neither).
  Future<void> markActivity(
    PlannedSession activity, {
    bool done = false,
    bool skipped = false,
  }) async {
    final plan = activity.activity;
    if (plan == null) return;
    await _repository.save(
      activity.copyWith(
        activity: plan.copyWith(done: done, skipped: skipped),
      ),
    );
  }

  /// A new id for an item the lifter adds.
  String newId() => _newId();

  Future<void> saveSettings(PlannerSettings settings) async {
    await _ref
        .read(settingsRepositoryProvider)
        .put(PlannerSettings.settingsKey, settings.toJson());
    _ref.invalidate(plannerSetupProvider);
  }

  Future<void> saveProfile(TrainingProfile profile) async {
    await _ref.read(trainingSetupProvider.notifier).saveProfile(profile);
    _ref.invalidate(plannerSetupProvider);
  }

  Future<void> _edit(
    List<PlannedSession> Function(List<PlannedSession>, CalendarDay) change,
  ) async {
    final week = _week;
    if (week == null) return;
    final today = week.today;
    // Changing the proposal keeps it: the changed week is accepted, each
    // item of the planner's with an id of its own.
    final proposed = week.isAccepted
        ? const <String>{}
        : {
            for (final s in week.proposal)
              if (!s.fixed) s.id,
          };
    final busy = {
      for (final day in week.actuals.values)
        if (day.lifted || day.didCardio) day.day,
    };
    final edited = withRestDays(
      change(week.isAccepted ? week.stored : week.proposal, today),
      today: today,
      busy: busy,
      restOn: (day) => PlannedSession(
        id: _newId(),
        day: day,
        kind: PlannedKind.rest,
        reason: PlanReason.restDay,
      ),
    );
    await _repository.replaceFrom(today, [
      for (final s in edited)
        if (!s.day.isBefore(today))
          proposed.contains(s.id) ? s.copyWith(id: _newId()) : s,
    ]);
  }

  PlannedSessionRepository get _repository =>
      _ref.read(plannedSessionRepositoryProvider);

  String _newId() => const Uuid().v7();
}
