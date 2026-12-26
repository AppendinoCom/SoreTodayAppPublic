import '../model/exercise.dart';
import '../model/program.dart';
import 'analysis_settings.dart';
import 'finding.dart';
import 'key_lift_check.dart';
import 'pattern_checks.dart';
import 'plan_week.dart';
import 'program_checks.dart';
import 'session_checks.dart';
import 'volume_checks.dart';
import 'week_tally.dart';

export '../model/week_kind.dart';
export 'analysis_settings.dart';
export 'finding.dart';
export 'plan_standards.dart';
export 'plan_week.dart';
export 'pattern_checks.dart'
    show
        RepMix,
        balanceSets,
        patternSets,
        pushPullGuideline,
        quadHingeGuideline,
        repMixOf;
export 'program_checks.dart' show WeekVolume;
export 'week_tally.dart';

/// How the checks of a plan came out: the status of each check (the worst
/// of its findings) and the finding to show first.
class CheckSummary {
  CheckSummary(List<Finding> findings)
    : worstFirstFindings = worstFirst(findings),
      statuses = {
        for (final kind in {for (final f in findings) f.kind})
          kind: worstOf([
            for (final f in findings)
              if (f.kind == kind) f.status,
          ]),
      };

  /// Every finding, worst first.
  final List<Finding> worstFirstFindings;

  /// Each check's status.
  final Map<CheckKind, CheckStatus> statuses;

  /// How many rows are listed as [status]: each finding that wants a
  /// change, and each check on target.
  int count(CheckStatus status) => status == CheckStatus.onTarget
      ? onTarget.length
      : worstFirstFindings.where((f) => f.status == status).length;

  /// The worst finding that is not on target; `null` when all are.
  Finding? get worst => worstFirstFindings
      .where((f) => f.status != CheckStatus.onTarget)
      .firstOrNull;

  /// The findings that want a change, worst first.
  List<Finding> get issues => [
    for (final f in worstFirstFindings)
      if (f.status != CheckStatus.onTarget) f,
  ];

  /// The checks with nothing to change.
  List<CheckKind> get onTarget => [
    for (final kind in CheckKind.values)
      if (statuses[kind] == CheckStatus.onTarget) kind,
  ];
}

/// One week (or one session) analysed.
class WeekAnalysis {
  WeekAnalysis._(this.tally, List<Finding> findings)
    : summary = CheckSummary(findings);

  final WeekTally tally;
  final CheckSummary summary;

  PlanWeek get week => tally.week;
  List<Finding> get findings => summary.worstFirstFindings;
}

/// Grades [week] for [settings]. A session on its own gets only what one
/// session can say: sets per muscle, its workload and its time.
WeekAnalysis analyzeWeek(
  PlanWeek week,
  Map<String, Exercise> exercises,
  AnalysisSettings settings,
) {
  final tally = WeekTally.of(week, exercises);
  if (week.isEmpty) return WeekAnalysis._(tally, const []);
  final session = [
    ...sessionMuscleFindings(tally, settings),
    ...sessionWorkloadFindings(tally, settings),
    ...sessionTimeFindings(tally, settings),
  ];
  if (week.isSession) return WeekAnalysis._(tally, session);
  final usual = [
    ...keyLiftFindings(tally, settings),
    ...muscleFrequencyFindings(tally, settings),
    ...patternFindings(tally),
    ...pushPullFindings(tally),
    ...quadHingeFindings(tally),
    ...repMixFindings(tally, settings),
  ];
  final findings = [
    ...muscleVolumeFindings(tally, settings),
    if (week.isTest) ..._allOnTarget(usual) else ...usual,
    ...backToBackFindings(tally),
    ...session,
  ];
  return WeekAnalysis._(tally, onePerSubject(findings));
}

/// The checks of [findings] with nothing to change: what a usual week has
/// to have is not asked of one that tests the maxima.
List<Finding> _allOnTarget(List<Finding> findings) => [
  for (final kind in {for (final f in findings) f.kind})
    Finding(kind: kind, status: CheckStatus.onTarget),
];

/// A whole program analysed: every week on its own, and the program as a
/// whole on top.
class ProgramAnalysis {
  ProgramAnalysis._({
    required this.program,
    required this.weeks,
    required this.volumes,
    required this.programFindings,
  }) : summary = CheckSummary([..._mergeWeeks(weeks), ...programFindings]);

  final Program program;

  /// Each week, first week first; one for a program without weeks.
  final List<WeekAnalysis> weeks;

  /// The week strip: total weekly sets of each week.
  final List<WeekVolume> volumes;

  /// Progression, deload and effort targets.
  final List<Finding> programFindings;

  /// The weeks merged (each finding with the weeks it shows in) and the
  /// program findings.
  final CheckSummary summary;

  /// The week to show first: the first week of usual training.
  int get typicalWeekIndex {
    final index = weeks.indexWhere((w) => !w.week.isLighter);
    return index < 0 ? 0 : index;
  }
}

/// Grades every week of [program] and the program as a whole.
ProgramAnalysis analyzeProgram(
  Program program,
  Map<String, Exercise> exercises,
  AnalysisSettings settings,
) {
  final catalogue = {
    for (final exercise in program.exercises) exercise.id: exercise,
    ...exercises,
  };
  final count = program.weeks.isEmpty ? 1 : program.weeks.length;
  final weeks = [
    for (var week = 1; week <= count; week++)
      analyzeWeek(weekOfProgram(program, week), catalogue, settings),
  ];
  final volumes = [for (final week in weeks) weekVolumeOf(week.tally)];
  return ProgramAnalysis._(
    program: program,
    weeks: weeks,
    volumes: volumes,
    programFindings: [
      ...progressionFindings(program),
      if (program.weeks.isNotEmpty) ...deloadFindings(volumes),
      if (tracksEffort(setting: settings.tracksEffort, own: program.effort))
        ...effortTargetFindings(program, [for (final w in weeks) w.tally]),
    ],
  );
}

/// One finding per check and subject over all weeks: the worst week's,
/// with the weeks it is off target in. A check on target in every week
/// stays one on-target finding.
List<Finding> _mergeWeeks(List<WeekAnalysis> weeks) {
  if (weeks.length == 1) return weeks.single.findings;
  final worst = <String, Finding>{};
  final worstWeek = <String, int>{};
  final offIn = <String, List<int>>{};
  for (final week in weeks) {
    final number = week.week.weekNumber ?? 1;
    for (final finding in week.findings) {
      final key = finding.key;
      if (finding.status != CheckStatus.onTarget) {
        (offIn[key] ??= []).add(number);
      }
      final kept = worst[key];
      if (kept == null || finding.status.index > kept.status.index) {
        worst[key] = finding;
        worstWeek[key] = number;
      }
    }
  }
  final offKinds = {
    for (final f in worst.values)
      if (f.status != CheckStatus.onTarget) f.kind,
  };
  return [
    for (final MapEntry(:key, value: finding) in worst.entries)
      if (finding.status != CheckStatus.onTarget)
        finding.inWeeks(offIn[key] ?? const [], week: worstWeek[key])
      else if (!offKinds.contains(finding.kind))
        finding,
  ];
}
