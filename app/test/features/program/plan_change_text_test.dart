import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/plan/update/program_changes.dart';
import 'package:soretoday/features/common/effort_text.dart';
import 'package:soretoday/features/program/plan_text.dart';
import 'package:soretoday/features/program/updates/plan_change_text.dart';
import 'package:soretoday/l10n/generated/app_localizations_en.dart';

String _say(
  PlanChangeField field, {
  List<Object?> from = const [],
  List<Object?> to = const [],
  List<int> weeks = const [1],
  int weekCount = 12,
  EffortScale scale = EffortScale.rir,
}) => planChangeText(
  AppLocalizationsEn(),
  PlanChange(
    field: field,
    dayName: 'Upper',
    slotId: 'd1.a',
    exercise: 'Bench',
    weeks: weeks,
    from: from,
    to: to,
  ),
  weekCount: weekCount,
  scale: scale,
);

void main() {
  test('weeks in a row are a range', () {
    expect(weekRanges([1, 2, 3, 5]), '1–3, 5');
    expect(weekRanges([4]), '4');
  });

  test('effort is told set by set, on the lifter\'s scale', () {
    expect(
      _say(PlanChangeField.effort, from: [0, 0], to: [1, 0], weeks: [8, 9]),
      'Weeks 8–9 · RIR 0, 0 → 1, 0',
    );
    expect(
      _say(
        PlanChangeField.effort,
        from: [0, 0],
        to: [1, null],
        scale: EffortScale.rpe,
      ),
      'Week 1 · RPE 10, 10 → 9, –',
    );
  });

  test('a load in per cent is told as the plan has it', () {
    expect(
      _say(
        PlanChangeField.percent,
        from: ['75', '75'],
        to: ['77.5', '80'],
        weeks: [2],
      ),
      'Week 2 · % of 1RM 75 → 77.5, 80',
    );
  });

  test('reps that are the same for every set are told once', () {
    expect(
      _say(
        PlanChangeField.reps,
        from: ['8-10', '8-10'],
        to: ['6-8', '8-10'],
        weeks: [for (var week = 1; week <= 12; week++) week],
      ),
      'Every week · Reps 8-10 → 6-8, 8-10',
    );
  });

  test('one more set is told also where all have the same reps', () {
    expect(
      _say(PlanChangeField.reps, from: ['5', '5'], to: ['5', '5', '5']),
      'Week 1 · Reps 5, 5 → 5, 5, 5',
    );
    expect(
      _say(PlanChangeField.percent, to: ['80', '80']),
      'Week 1 · % of 1RM – → 80',
    );
  });

  test('a program of one week names none', () {
    expect(_say(PlanChangeField.added, weekCount: 1), 'Added');
    expect(
      _say(PlanChangeField.exercise, to: ['Dip'], weekCount: 1),
      'Replaced by Dip',
    );
  });
}
