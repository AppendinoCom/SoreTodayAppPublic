import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/training_profile_providers.dart';
import '../../../domain/analysis/plan_analysis.dart';
import '../../../domain/model/exercise.dart';
import '../../../domain/model/program.dart';
import '../../../domain/model/routine.dart';
import '../../../domain/week_plan/week_plan.dart';

/// What a plan check looks at.
sealed class AnalysisSubject {
  const AnalysisSubject();
}

/// A program, every week of it.
class ProgramSubject extends AnalysisSubject {
  const ProgramSubject(this.program);

  final Program program;
}

/// The lifter's standing week of routines.
class WeekPlanSubject extends AnalysisSubject {
  const WeekPlanSubject(this.plan, this.routines);

  final WeekPlan plan;

  /// The lifter's routines by id.
  final Map<String, Routine> routines;
}

/// One routine, or one day of a program, on its own.
class RoutineSubject extends AnalysisSubject {
  const RoutineSubject(this.routine);

  final Routine routine;
}

/// Who plans are checked for: the training profile's goal and level, and
/// its session length once the lifter saved a profile.
final analysisSettingsProvider = Provider<AnalysisSettings>((ref) {
  final setup = ref.watch(trainingSetupProvider).value;
  if (setup == null) return const AnalysisSettings();
  return AnalysisSettings.of(
    setup.profile,
    knowsTime: setup.hasProfile,
    tracksEffort: setup.tracksEffort,
  );
});

/// A plan checked: the program as a whole when it is one, and the week
/// on show.
class PlanCheck {
  const PlanCheck({
    required this.subject,
    required this.settings,
    required this.exercises,
    required this.weeks,
    required this.summary,
    this.program,
  });

  final AnalysisSubject subject;
  final AnalysisSettings settings;
  final Map<String, Exercise> exercises;

  /// The program checked as a whole; `null` for a week plan or a routine.
  final ProgramAnalysis? program;

  /// Each week; one for a week plan or a routine.
  final List<WeekAnalysis> weeks;

  /// What the card and the top of the screen say: the whole program, or
  /// the one week.
  final CheckSummary summary;

  bool get isSession => weeks.first.week.isSession;

  bool get isEmpty => weeks.every((w) => w.week.isEmpty);

  /// The week to show first.
  int get typicalWeek => program?.typicalWeekIndex ?? 0;

  /// The name of [dayId] in [week]: the routine of that day.
  String dayName(WeekAnalysis week, String dayId) {
    for (final day in week.week.days) {
      if (day.id == dayId) return day.name;
    }
    return dayId;
  }

  /// The name of [dayId] in the week of [finding], or the typical week.
  String dayNameOf(Finding finding, String dayId) {
    final number = finding.week;
    final week = number != null && number >= 1 && number <= weeks.length
        ? weeks[number - 1]
        : weeks[typicalWeek];
    return dayName(week, dayId);
  }

  String exerciseName(String exerciseId) =>
      exercises[exerciseId]?.name ?? exerciseId;
}

/// Checks [subject] for [settings] against the [exercises] the app has.
PlanCheck checkPlan(
  AnalysisSubject subject,
  Map<String, Exercise> exercises,
  AnalysisSettings settings,
) {
  switch (subject) {
    case ProgramSubject(:final program):
      final analysis = analyzeProgram(program, exercises, settings);
      return PlanCheck(
        subject: subject,
        settings: settings,
        exercises: {for (final e in program.exercises) e.id: e, ...exercises},
        program: analysis,
        weeks: analysis.weeks,
        summary: analysis.summary,
      );
    case WeekPlanSubject(:final plan, :final routines):
      return _single(subject, weekOfPlan(plan, routines), exercises, settings);
    case RoutineSubject(:final routine):
      return _single(subject, sessionOf(routine), exercises, settings);
  }
}

PlanCheck _single(
  AnalysisSubject subject,
  PlanWeek week,
  Map<String, Exercise> exercises,
  AnalysisSettings settings,
) {
  final analysis = analyzeWeek(week, exercises, settings);
  return PlanCheck(
    subject: subject,
    settings: settings,
    exercises: exercises,
    weeks: [analysis],
    summary: analysis.summary,
  );
}
