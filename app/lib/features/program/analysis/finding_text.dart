import '../../../domain/analysis/plan_analysis.dart';
import '../../common/sentence_case.dart';
import 'analysis_text.dart';

/// A finding in words: what was found, why it matters and what would
/// help.
class FindingText {
  const FindingText({required this.title, required this.body, this.fix});

  final String title;
  final String body;

  /// What would help; `null` for a finding on target.
  final String? fix;
}

extension FindingWords on AnalysisWords {
  FindingText describe(Finding f) => FindingText(
    title: _title(f),
    body: f.status == CheckStatus.onTarget ? l10n.anOnTargetBody : _body(f),
    fix: switch (f.fix) {
      final fix? => fixText(f, fix),
      null => null,
    },
  );

  String _title(Finding f) {
    if (f.status == CheckStatus.onTarget) return checkName(f.kind);
    final muscle = f.muscle == null ? '' : this.muscle(f.muscle!);
    final day = f.dayId == null ? '' : this.day(f, f.dayId!);
    return switch (f.kind) {
      CheckKind.muscleVolume => l10n.anVolumeTitle(
        muscle,
        setsBeside(f.value, f.target),
      ),
      CheckKind.muscleFrequency => l10n.anFrequencyTitle(muscle, days(f.value)),
      CheckKind.sessionMuscleSets => l10n.anSessionMuscleTitle(
        muscle,
        setsBeside(f.value, f.target),
        day,
      ),
      CheckKind.backToBack => _backToBackTitle(
        muscle,
        day,
        this.day(f, f.otherDayId ?? ''),
      ),
      CheckKind.movementPatterns => l10n.anPatternTitle(
        f.pattern == null ? '' : l10n.inSentence(pattern(f.pattern!)),
      ),
      CheckKind.pushPullBalance => l10n.anPushPullTitle(
        sets(f.value),
        sets(f.secondValue ?? 0),
      ),
      CheckKind.quadHingeBalance => l10n.anQuadHingeTitle(
        sets(f.value),
        sets(f.secondValue ?? 0),
      ),
      CheckKind.repRangeMix => switch (f.deviation) {
        Deviation.high => l10n.anRepsHeavyTitle(percent(f.value)),
        Deviation.missing => l10n.anRepsNoHeavyTitle,
        _ => l10n.anRepsFewHeavyTitle(percent(f.value)),
      },
      CheckKind.keyLift => _keyLiftTitle(f),
      CheckKind.sessionWorkload => l10n.anWorkloadTitle(
        day,
        setsBeside(f.value, f.target),
      ),
      CheckKind.sessionTime => l10n.anTimeTitle(day, minutes(f.value)),
      CheckKind.progression => l10n.anProgressionTitle,
      CheckKind.deload =>
        f.deviation == Deviation.missing
            ? l10n.anDeloadMissingTitle(number(f.value))
            : l10n.anDeloadHeavyTitle('${f.weeks.firstOrNull ?? ''}'),
      CheckKind.effortTargets => l10n.anEffortTitle,
    };
  }

  /// The same day can come twice in a row.
  String _backToBackTitle(String muscle, String day, String next) => day == next
      ? l10n.anBackToBackSameTitle(muscle, day)
      : l10n.anBackToBackTitle(muscle, day, next);

  String _spaceDays(String day, String next, String muscle) => day == next
      ? l10n.anFixSpaceSameDay(day, muscle)
      : l10n.anFixSpaceDays(day, next, muscle);

  String _keyLiftTitle(Finding f) {
    final name = f.lift == null ? '' : lift(f.lift!);
    if (f.deviation == Deviation.missing) {
      return l10n.anKeyLiftMissingTitle(l10n.inSentence(name));
    }
    return l10n.anKeyLiftTitle(
      name,
      setsBeside(f.value, f.target),
      days(f.secondValue ?? 0),
    );
  }

  String _body(Finding f) {
    final target = f.target;
    final standard = check.settings.standard;
    return switch (f.kind) {
      CheckKind.muscleVolume => switch (f.deviation) {
        Deviation.missing => l10n.anVolumeMissing,
        Deviation.high => l10n.anVolumeHigh(_min(target), _max(target)),
        _ => l10n.anVolumeLow(_min(target), _max(target)),
      },
      CheckKind.muscleFrequency => l10n.anFrequencyBody(days(target?.min ?? 2)),
      CheckKind.sessionMuscleSets => l10n.anSessionMuscleBody(
        sets(target?.max ?? 0),
      ),
      CheckKind.backToBack => l10n.anBackToBackBody(
        sets(f.value),
        sets(f.secondValue ?? 0),
      ),
      CheckKind.movementPatterns => l10n.anPatternBody,
      CheckKind.pushPullBalance => l10n.anPushPullBody,
      CheckKind.quadHingeBalance => l10n.anQuadHingeBody,
      CheckKind.repRangeMix =>
        f.deviation == Deviation.high
            ? l10n.anRepsHeavyBody
            : l10n.anRepsStrengthBody,
      CheckKind.keyLift =>
        f.deviation == Deviation.missing
            ? l10n.anKeyLiftMissingBody
            : l10n.anKeyLiftBody(
                sets(standard.keyLiftSets),
                days(standard.keyLiftDays.toDouble()),
              ),
      CheckKind.sessionWorkload => l10n.anWorkloadBody(sets(target?.max ?? 0)),
      CheckKind.sessionTime => l10n.anTimeBody(minutes(target?.max ?? 0)),
      CheckKind.progression => l10n.anProgressionBody,
      CheckKind.deload =>
        f.deviation == Deviation.missing
            ? l10n.anDeloadMissingBody
            : l10n.anDeloadHeavyBody(percent(f.value)),
      CheckKind.effortTargets => l10n.anEffortBody,
    };
  }

  String _min(Band? band) => number(band?.min ?? 0);
  String _max(Band? band) => number(band?.max ?? 0);

  /// What [fix] asks for, in words.
  String fixText(Finding f, FixHint fix) => switch (fix) {
    AddMuscleSets(:final muscle, sets: final n) => l10n.anFixAddSets(
      sets(n.toDouble()),
      this.muscle(muscle),
    ),
    RemoveMuscleSets(:final muscle, sets: final n) => l10n.anFixRemoveSets(
      sets(n.toDouble()),
      this.muscle(muscle),
    ),
    SpreadMuscle(:final muscle, days: final n) => l10n.anFixSpread(
      this.muscle(muscle),
      days(n.toDouble()),
    ),
    MoveSetsToAnotherDay(:final muscle, :final dayId, sets: final n) =>
      l10n.anFixMoveSets(
        sets(n.toDouble()),
        this.muscle(muscle),
        day(f, dayId),
      ),
    SpaceDaysApart(:final muscle, :final firstDayId, :final nextDayId) =>
      _spaceDays(day(f, firstDayId), day(f, nextDayId), this.muscle(muscle)),
    AddPattern(:final pattern) => switch (pattern) {
      MovementPattern.squat => l10n.anFixPatternSquat,
      MovementPattern.hinge => l10n.anFixPatternHinge,
      MovementPattern.horizontalPush => l10n.anFixPatternHorizontalPush,
      MovementPattern.verticalPush => l10n.anFixPatternVerticalPush,
      MovementPattern.horizontalPull => l10n.anFixPatternHorizontalPull,
      MovementPattern.verticalPull => l10n.anFixPatternVerticalPull,
    },
    AddBalanceSets(:final side, sets: final n) => switch (side) {
      BalanceSide.push => l10n.anFixMorePush(sets(n.toDouble())),
      BalanceSide.pull => l10n.anFixMorePull(sets(n.toDouble())),
      BalanceSide.quad => l10n.anFixMoreKnee(sets(n.toDouble())),
      BalanceSide.hinge => l10n.anFixMoreHip(sets(n.toDouble())),
    },
    AddRepBand(:final band) => switch (band) {
      RepBand.heavy => l10n.anFixHeavyReps,
      RepBand.moderate => l10n.anFixModerateReps,
      RepBand.light => l10n.anFixLightReps,
    },
    TrimSets(:final dayId, sets: final n) => l10n.anFixTrimSets(
      sets(n.toDouble()),
      day(f, dayId),
    ),
    TrimMinutes(:final dayId, minutes: final n) => l10n.anFixTrimMinutes(
      minutes(n),
      day(f, dayId),
    ),
    AddKeyLift(:final lift) => switch (lift) {
      KeyLift.squat => l10n.anFixLiftSquat,
      KeyLift.benchPress => l10n.anFixLiftBench,
      KeyLift.deadlift => l10n.anFixLiftDeadlift,
      KeyLift.overheadPress => l10n.anFixLiftOverhead,
    },
    AddKeyLiftSets(:final exerciseId, sets: final n) => l10n.anFixLiftSets(
      sets(n.toDouble()),
      check.exerciseName(exerciseId),
    ),
    AddKeyLiftDays(:final exerciseId, days: final n) => l10n.anFixLiftDays(
      check.exerciseName(exerciseId),
      days(n.toDouble()),
    ),
    AddProgression() => l10n.anFixProgression,
    AddDeloadWeek(:final everyWeeks) => l10n.anFixDeload('$everyWeeks'),
    LightenDeload(:final weekNumber) => l10n.anFixLightenDeload('$weekNumber'),
    SetEffortTargets() => l10n.anFixEffort,
  };
}
