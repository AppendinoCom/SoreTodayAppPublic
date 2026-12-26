import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_analysis.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

import '../../support/bundled_plans.dart';

/// The sanity check of the standards: the programs and templates that
/// come with the app are sound, so graded for the goal they were written
/// for they must not come out mostly red. If they do, the standards are
/// wrong, not the programs. [_byDesign] names the few that miss a standard
/// on purpose.
void main() {
  final plans = BundledPlans.load();
  const muscle = AnalysisSettings(sessionMinutes: 75);
  final programs = [...plans.programs, ...plans.templatePrograms];

  test('there is something to check', () {
    // The owner's programs come on top, and not in a public release.
    expect(plans.programs.length, greaterThanOrEqualTo(3));
    expect(plans.templatePrograms, hasLength(3));
  });

  for (final program in programs) {
    group(program.name, () {
      final analysis = analyzeProgram(program, plans.exercises, muscle);
      final summary = analysis.summary;

      test('every week is analysed', () {
        expect(
          analysis.weeks,
          hasLength(program.weeks.isEmpty ? 1 : program.weeks.length),
        );
        expect(analysis.volumes.every((v) => v.sets > 0), isTrue);
      });

      test('is not mostly red for building muscle', () {
        final checks = summary.statuses.length;
        expect(checks, greaterThanOrEqualTo(10));
        expect(
          summary.count(CheckStatus.onTarget),
          greaterThanOrEqualTo(checks ~/ 2),
        );
        final red = {
          for (final MapEntry(:key, :value) in summary.statuses.entries)
            if (value == CheckStatus.holdingBack) key,
        };
        // Exactly what is meant to be red, so nothing hides behind it.
        expect(red, _byDesign[program.name] ?? hasLength(lessThanOrEqualTo(1)));
      });

      test('a deload week has less work or an easier effort', () {
        final normal = [
          for (final v in analysis.volumes)
            if (!v.kind.isEasy) v,
        ];
        for (final deload in analysis.volumes) {
          if (deload.kind != WeekKind.deload) continue;
          final mean =
              normal.fold(0.0, (sum, v) => sum + v.sets) / normal.length;
          final easier =
              (deload.averageRir ?? 0) > (normal.first.averageRir ?? 0);
          expect(deload.sets < mean || easier, isTrue);
        }
      });

      test('classifies at least three in four strength exercises', () {
        final week = analysis.weeks[analysis.typicalWeekIndex].tally;
        final work = {
          for (final slot in week.slots)
            if (slot.isMuscleWork) slot.exerciseId,
        };
        expect(
          week.unclassified.length,
          lessThanOrEqualTo((work.length / 4).ceil()),
        );
      });
    });
  }

  test('graded for strength, the main lifts come first', () {
    for (final program in programs) {
      final summary = analyzeProgram(
        program,
        plans.exercises,
        const AnalysisSettings(goal: TrainingGoal.getStronger),
      ).summary;
      expect(summary.statuses.containsKey(CheckKind.keyLift), isTrue);
      final meant = _byDesign[program.name] ?? const {};
      final worst = summary.issues
          .where((finding) => !meant.contains(finding.kind))
          .firstOrNull;
      if (worst != null && worst.status == CheckStatus.holdingBack) {
        expect(
          worst.kind,
          anyOf(CheckKind.keyLift, CheckKind.repRangeMix),
          reason: program.name,
        );
      }
    }
  });

  test('every template routine reads as a session', () {
    for (final template in plans.templates.routines) {
      final a = analyzeWeek(
        sessionOf(template.preview('en')),
        plans.exercises,
        muscle,
      );
      expect(a.summary.statuses.keys, isNot(contains(CheckKind.muscleVolume)));
      expect(a.summary.count(CheckStatus.holdingBack), 0, reason: template.id);
    }
  });
}

/// The checks a program is red in for building muscle because its author
/// wants it so.
const _byDesign = {
  // Glutes first: three lower days a week, all built around them.
  "Women's Optimization Program": {
    CheckKind.muscleVolume,
    CheckKind.sessionMuscleSets,
  },
  // One lift. The upper body comes from what the lifter trains next to it.
  'Squat Specialization': {CheckKind.muscleVolume, CheckKind.movementPatterns},
  // One muscle group each: the other muscles and their movements come from
  // what the lifter trains next to it.
  'Chest Hypertrophy': _nextToOtherTraining,
  'Shoulder Hypertrophy: Men’s Edition': _nextToOtherTraining,
  'Shoulder Hypertrophy: Women’s Edition': _nextToOtherTraining,
  'Arm Hypertrophy': _nextToOtherTraining,
  'Neck and Trap Hypertrophy': _nextToOtherTraining,
};

const _nextToOtherTraining = {
  CheckKind.muscleVolume,
  CheckKind.movementPatterns,
};
