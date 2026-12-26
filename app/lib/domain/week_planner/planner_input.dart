import '../generator/session_target.dart';
import '../model/week_kind.dart';
import '../profile/training_profile.dart';
import '../recovery/recovery.dart';
import '../week_plan/calendar_day.dart';
import 'cardio_needs.dart';
import 'planned_session.dart';
import 'strength_load.dart';

/// What the lifter told the planner beyond their training profile. Stored
/// as one setting ([settingsKey]); a lifter who never set it has not set
/// the planner up.
class PlannerSettings {
  const PlannerSettings({this.minRestDays = 1});

  /// Reads stored settings. A `cardioPerWeek` stored before the weekly
  /// cardio target is ignored: the cardio settings say it now.
  factory PlannerSettings.fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const PlannerSettings();
    return PlannerSettings(
      minRestDays: ((json['minRestDays'] as num?)?.toInt() ?? 1).clamp(0, 3),
    );
  }

  static const settingsKey = 'weekPlanner';

  /// Days of the week with nothing at all; 0 when the lifter chose to
  /// train every day.
  final int minRestDays;

  PlannerSettings copyWith({int? minRestDays}) =>
      PlannerSettings(minRestDays: minRestDays ?? this.minRestDays);

  Map<String, Object?> toJson() => {'minRestDays': minRestDays};

  @override
  bool operator ==(Object other) =>
      other is PlannerSettings && other.minRestDays == minRestDays;

  @override
  int get hashCode => minRestDays.hashCode;
}

/// A strength session the week should have: on a fixed [weekday] (the
/// program's schedule, the lifter's week plan) or wherever it fits best.
class StrengthCandidate {
  const StrengthCandidate({
    required this.plan,
    required this.load,
    required this.minutes,
    required this.reason,
    this.title,
    this.weekday,
  });

  final StrengthPlan plan;
  final StrengthLoad load;
  final int minutes;
  final PlanReason reason;
  final String? title;

  /// 1 is Monday; `null` lets the planner choose.
  final int? weekday;

  bool get isFixed => weekday != null;
}

/// What was trained on a day of this week so far.
class DoneDay {
  const DoneDay({
    required this.day,
    this.strength,
    this.cardioCount = 0,
    this.hardCardio = false,
  });

  final CalendarDay day;

  /// What the lifting of the day trained; `null` without lifting.
  final StrengthLoad? strength;
  final int cardioCount;
  final bool hardCardio;

  bool get isEmpty => strength == null && cardioCount == 0;
}

/// Everything a week is planned from. Nothing here reads a clock.
class WeekPlannerInput {
  const WeekPlannerInput({
    required this.today,
    required this.profile,
    required this.strength,
    this.cardio = const [],
    this.cardioBudget = CardioBudget.none,
    this.settings = const PlannerSettings(),
    this.done = const [],
    this.recovery,
    this.weekKind = WeekKind.normal,
    this.fixed = const [],
    this.forecast = const {},
  });

  final CalendarDay today;
  final TrainingProfile profile;
  final PlannerSettings settings;

  /// The strength sessions still to do this week, in the order they are
  /// to be done.
  final List<StrengthCandidate> strength;

  /// Cardio sessions of a set length to place as they are, before the
  /// [cardioBudget].
  final List<CardioNeed> cardio;

  /// What the week's cardio target still needs ([cardioBudget]).
  final CardioBudget cardioBudget;

  /// The days of this week up to today with training in them.
  final List<DoneDay> done;

  /// How fresh each muscle is now; `null` is all fresh.
  final RecoveryState? recovery;

  /// The kind of the program's week, normal without a program.
  final WeekKind weekKind;

  /// The activities the lifter fixed this week ([PlannedSession.fixed]):
  /// the planner plans around them and leaves them as they are.
  final List<PlannedSession> fixed;

  /// How fresh each muscle will be on the mornings of the days after
  /// today (`forecastOn`, from the log and [fixed]); a day without one is
  /// read as fresh.
  final Map<CalendarDay, RecoveryState> forecast;
}

/// The Smart sessions a lifter without a program or a week plan still
/// needs this week: their profile's days less the [doneSessions], each
/// the next day of their split from where the week stands.
List<StrengthCandidate> smartCandidates(
  TrainingProfile profile, {
  required int doneSessions,
}) {
  final split = splitDays(profile.resolvedSplit);
  final left = profile.daysPerWeek - doneSessions;
  return [
    for (var i = 0; i < left; i++)
      if (split[(doneSessions + i) % split.length] case final focus)
        StrengthCandidate(
          plan: StrengthPlan(
            source: StrengthSource.smart,
            focus: focus,
            legHeavy: loadOfFocus(focus).legHeavy,
          ),
          load: loadOfFocus(focus),
          minutes: profile.sessionMinutes,
          reason: PlanReason.splitRotation,
        ),
  ];
}
