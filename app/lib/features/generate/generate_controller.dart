import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cardio_providers.dart';
import '../../data/gym_providers.dart';
import '../../data/history_providers.dart';
import '../../data/planned_session_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../data/recovery_providers.dart';
import '../../data/training_profile_providers.dart';
import '../../domain/cardio/cardio_conditioning.dart';
import '../../domain/cardio/cardio_log.dart';
import '../../domain/cardio/cardio_prefs.dart';
import '../../domain/generator/ahead_plan.dart';
import '../../domain/generator/conditioning.dart';
import '../../domain/generator/load_advice.dart';
import '../../domain/generator/session_target.dart';
import '../../domain/generator/smart_generator.dart';
import '../../domain/generator/smart_readiness.dart';
import '../../domain/generator/smart_workout.dart';
import '../../domain/gym/gym.dart';
import '../../domain/gym/load_grid.dart';
import '../../domain/gym/substitutes.dart';
import '../../domain/model/exercise.dart';
import '../../domain/profile/exercise_preference.dart';
import '../../domain/profile/training_profile.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/today/proposal_day.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../domain/week_planner/planned_session.dart';
import '../wellness/wellness.dart' show smartReadinessProvider;
import 'smart_day.dart';

export 'smart_day.dart' show SmartDay;

/// The lengths a workout can be made for, in minutes.
const generateMinutes = [20, 30, 45, 60, 75, 90];

/// What the Smart workout screen shows: what was asked for and the
/// session proposed for it.
class GenerateState {
  const GenerateState({
    required this.gym,
    required this.minutes,
    required this.choice,
    required this.profile,
    required this.hasProfile,
    required this.workout,
    required this.prefs,
    required this.smartDay,
    this.upcoming = const [],
    this.planAsUsual = false,
  });

  /// The gym the workout is for; `null` is every exercise.
  final Gym? gym;
  final int minutes;
  final SessionChoice choice;
  final TrainingProfile profile;

  /// Whether the lifter ever set up their profile.
  final bool hasProfile;
  final SmartWorkout workout;
  final AppPrefs prefs;

  /// The lifter's own activities of the next [aheadDays] days, which the
  /// workout takes into account unless they asked to [planAsUsual].
  final List<PlannedSession> upcoming;
  final bool planAsUsual;

  /// The day the workout is for and what today's training changed.
  final SmartDay smartDay;

  ProposalDay get day => smartDay.day;

  GenerateState withWorkout(SmartWorkout workout) => GenerateState(
    gym: gym,
    minutes: minutes,
    choice: choice,
    profile: profile,
    hasProfile: hasProfile,
    workout: workout,
    prefs: prefs,
    upcoming: upcoming,
    planAsUsual: planAsUsual,
    smartDay: smartDay,
  );
}

/// The proposal of the Smart workout screen; `null` while the exercises,
/// the log, the gyms and the profile load.
final generateProvider =
    NotifierProvider.autoDispose<GenerateController, GenerateState?>(
      GenerateController.new,
    );

class GenerateController extends Notifier<GenerateState?> {
  /// The gym the lifter chose here; until they do, the one they train at.
  String? _gymId;
  bool _choseGym = false;
  int? _minutes;
  SessionChoice _choice = const AutoSession();

  /// The lifter asked for a workout as if nothing were planned ahead.
  bool _planAsUsual = false;

  /// After lifting today, the lifter asked for a second session today.
  bool _againToday = false;

  /// Moves with every shuffle; starts at the day, so that a day's first
  /// proposal stays the same however often the screen is opened.
  int _shuffles = 0;

  /// The lifter's changes to the proposal, kept while what it was made
  /// from stays the same; a new mark on an exercise does not undo them.
  SmartWorkout? _edited;
  Object? _editedFor;

  @override
  GenerateState? build() {
    final exercises = ref.watch(exerciseCatalogueProvider).value;
    final log = ref.watch(trainingLogProvider).value;
    final gyms = ref.watch(gymsProvider).value;
    final setup = ref.watch(trainingSetupProvider).value;
    if (exercises == null || log == null || gyms == null || setup == null) {
      return null;
    }
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final Gym? gym = _choseGym
        ? gyms.where((gym) => gym.id == _gymId).firstOrNull
        : ref.watch(activeGymProvider);
    final smart = smartDayOf(
      ref,
      againToday: _againToday,
      planAsUsual: _planAsUsual,
    );
    final now = smart.now;
    final minutes = _minutes ?? _nearestMinutes(setup.profile.sessionMinutes);
    final plans = smart.plans;
    final ahead = smart.ahead;
    final focus = smart.focus;
    final choice = _choice is AutoSession && focus != null
        ? SplitSession(focus)
        : _choice;
    final coach = _planner(watch: true, now: now, day: smart.day.day);
    // The day's Readiness answer is today's only (READINESS_PLAN.md §11.6).
    final readiness = smart.day.isToday
        ? ref.watch(smartReadinessProvider)
        : ReadinessAdjustment.none;
    final key = (
      gym?.id,
      minutes,
      _choice,
      focus,
      smart.day,
      smart.againToday,
      Object.hashAll([
        ...smart.training.strengthWorkoutIds,
        for (final c in smart.training.cardio) c.workoutId,
      ]),
      _shuffles,
      setup.profile,
      _planAsUsual,
      Object.hashAll([for (final p in plans) p.toDocument().toString()]),
      // The cardio block follows the settings, the week's minutes and plan.
      (coach.prefs, coach.minutesLeft, coach.plannedMinutes),
      // An answer to the day's offer, here or on Today, makes it anew.
      readiness,
    );
    final edited = _editedFor == key ? _edited : null;
    final workout =
        edited ??
        generateSmartWorkout(
          SmartRequest(
            exercises: exercises,
            workouts: log,
            now: now,
            minutes: minutes,
            profile: setup.profile,
            preferences: setup.preferences,
            choice: choice,
            gym: gym,
            recovery: smart.recovery,
            seed: now.year * 1000 + _dayOfYear(now) + _shuffles * 7919,
            grid: loadGridFor(gym, prefs),
            barWeight: platesAt(gym, prefs.plates).barWeight.toDouble(),
            conditioning: coach,
            ahead: ahead,
            readiness: readiness,
          ),
        );
    _editedFor = key;
    _edited = workout;
    return GenerateState(
      gym: gym,
      minutes: minutes,
      choice: choice,
      profile: setup.profile,
      hasProfile: setup.hasProfile,
      workout: workout,
      prefs: prefs,
      smartDay: smart,
      upcoming: [
        for (final plan in plans)
          if (plan.fixed) plan,
      ],
      planAsUsual: _planAsUsual,
    );
  }

  void _restart(void Function() change) {
    change();
    _edited = null;
    ref.invalidateSelf();
  }

  void setGym(Gym? gym) => _restart(() {
    _choseGym = true;
    _gymId = gym?.id;
  });

  void setMinutes(int minutes) => _restart(() => _minutes = minutes);

  void setChoice(SessionChoice choice) => _restart(() => _choice = choice);

  /// A workout as if nothing were planned ahead, or ([usual] false) back
  /// to one that takes the plans into account.
  void setPlanAsUsual(bool usual) => _restart(() => _planAsUsual = usual);

  /// After lifting today, a second session today ([again]) or back to
  /// the proposal for the next lifting day.
  void setAgainToday(bool again) => _restart(() => _againToday = again);

  /// Another proposal for the same wishes.
  void shuffle() => _restart(() => _shuffles++);

  void _edit(SmartWorkout Function(SmartWorkout workout) change) {
    final shown = state;
    if (shown == null) return;
    final workout = change(shown.workout);
    _edited = workout;
    state = shown.withWorkout(workout);
  }

  LoadAdvisor _advisor() {
    final prefs = state?.prefs ?? const AppPrefs();
    return LoadAdvisor(
      workouts: ref.read(trainingLogProvider).value ?? const [],
      exercises: ref.read(exerciseCatalogueProvider).value ?? const {},
      now: ref.read(clockProvider)(),
      level: state?.profile.level ?? ExperienceLevel.intermediate,
      grid: loadGridFor(state?.gym, prefs),
      barWeight: platesAt(state?.gym, prefs.plates).barWeight.toDouble(),
    );
  }

  void remove(int index) => _edit((w) => w.without(index));

  void replace(int index, Exercise exercise) =>
      _edit((w) => w.replaced(index, exercise, advisor: _advisor()));

  void move(int from, int to) => _edit((w) => w.moved(from, to));

  void setSets(int index, int count) =>
      _edit((w) => w.withWorkingSets(index, count));

  void add(Exercise exercise) =>
      _edit((w) => w.added(exercise, advisor: _advisor()));

  void dropConditioning() => _edit((w) => w.withoutConditioning());

  /// The cardio block [choice] asks for in place of the one there.
  void setCardio(CardioBlockChoice choice) {
    final shown = state;
    if (shown == null) return;
    final block = _planner().plan(
      ConditioningRequest(
        profile: shown.profile,
        sessionMinutes: shown.minutes,
        gym: shown.gym,
        recovery: ref.read(recoveryProvider),
        choice: choice,
      ),
    );
    _edit((w) => w.withConditioning(block));
  }

  /// The Smart workout's cardio coach: the lifter's settings and what
  /// the week's cardio target still needs; watched while the proposal is
  /// built, read for a block chosen by hand.
  CardioConditioning _planner({
    bool watch = false,
    DateTime? now,
    CalendarDay? day,
  }) {
    if (watch) {
      return _coach(
        ref.watch(cardioPrefsProvider).value,
        ref.watch(cardioActivitiesProvider),
        now ?? ref.watch(clockProvider)(),
        ref.watch(cardioSuggestionProvider)?.progress.minutesLeft,
        _plannedBlock(ref.watch(storedWeekProvider).value, day),
      );
    }
    final shown = day ?? state?.day.day;
    return _coach(
      ref.read(cardioPrefsProvider).value,
      ref.read(cardioActivitiesProvider),
      now ?? ref.read(clockProvider)(),
      ref.read(cardioSuggestionProvider)?.progress.minutesLeft,
      _plannedBlock(ref.read(storedWeekProvider).value, shown),
    );
  }

  /// Minutes of the block after lifting the kept week has on [day].
  static int? _plannedBlock(List<PlannedSession>? week, CalendarDay? day) {
    if (week == null || day == null) return null;
    return blockMinutesOf(week.where((s) => s.day == day));
  }

  static CardioConditioning _coach(
    CardioPrefs? prefs,
    List<CardioActivity> activities,
    DateTime now,
    int? minutesLeft,
    int? plannedMinutes,
  ) => CardioConditioning(
    efforts: [for (final activity in activities) ...activity.efforts],
    skipped: prefs?.skipped ?? const {},
    now: now,
    prefs: prefs,
    minutesLeft: minutesLeft,
    plannedMinutes: plannedMinutes,
  );

  /// "Recommend less": the mark is kept for later proposals; this one
  /// keeps the exercise.
  Future<void> recommendLess(int index) => ref
      .read(trainingSetupProvider.notifier)
      .setPreference(
        state!.workout.picks[index].exercise.id,
        ExercisePreference.less,
      );

  /// "Don't recommend again": the mark is kept, and the exercise makes
  /// way for the best stand-in, or goes when there is none.
  Future<void> neverRecommend(int index) async {
    final exercise = state!.workout.picks[index].exercise;
    final substitute = substitutesFor(index, limit: 1).firstOrNull;
    if (substitute == null) {
      remove(index);
    } else {
      replace(index, substitute);
    }
    await ref
        .read(trainingSetupProvider.notifier)
        .setPreference(exercise.id, ExercisePreference.never);
  }

  /// What could stand in for the exercise at [index]: the same muscle,
  /// possible in the gym, not in the proposal yet and not marked "never";
  /// best first.
  List<Exercise> substitutesFor(int index, {int limit = 8}) {
    final shown = state;
    final exercises = ref.read(exerciseCatalogueProvider).value;
    if (shown == null || exercises == null) return const [];
    final setup = ref.read(trainingSetupProvider).value;
    return rankSubstitutes(
      shown.workout.picks[index].exercise,
      exercises.values,
      gym: shown.gym,
      trained: ref.read(exerciseUseProvider).keys.toSet(),
      except: {
        for (final pick in shown.workout.picks) pick.exercise.id,
        ...?setup?.preferences.marked(ExercisePreference.never),
      },
      limit: limit,
    );
  }
}

/// The offered length closest to [minutes].
int _nearestMinutes(int minutes) => generateMinutes.reduce(
  (a, b) => (a - minutes).abs() <= (b - minutes).abs() ? a : b,
);

int _dayOfYear(DateTime day) => day.difference(DateTime(day.year)).inDays + 1;
