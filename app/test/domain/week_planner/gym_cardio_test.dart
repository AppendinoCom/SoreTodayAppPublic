import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_context.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/cardio_needs.dart';
import 'package:soretoday/domain/week_planner/week_planner.dart';

/// Monday 7 December 2026.
final monday = CalendarDay(2026, 12, 7);
final now = DateTime(2026, 12, 7, 8);

const gym = {
  CardioModality.outdoorRun,
  CardioModality.walk,
  CardioModality.treadmill,
  CardioModality.bike,
};

CardioContext contextOf(
  Set<CardioModality> available, {
  CardioPrefs prefs = const CardioPrefs(),
}) => CardioContext(now: now, available: available, prefs: prefs);

void main() {
  group('gymMachineFor', () {
    test('a run outside becomes a gym machine', () {
      final machine = gymMachineFor(
        CardioSessionType.easy,
        contextOf(gym),
        CardioModality.outdoorRun,
      );
      expect(machine, isNotNull);
      expect(machine!.isOutdoors, isFalse);
    });

    test('a machine already chosen stays as it is', () {
      expect(
        gymMachineFor(
          CardioSessionType.easy,
          contextOf(gym),
          CardioModality.bike,
        ),
        isNull,
      );
    });

    test('a lifter who prefers running outside keeps it', () {
      final prefs = const CardioPrefs(
        standalone: CardioShape(
          on: true,
          minutes: 30,
          activity: CardioModality.outdoorRun,
        ),
      );
      expect(
        gymMachineFor(
          CardioSessionType.easy,
          contextOf(gym, prefs: prefs),
          CardioModality.outdoorRun,
        ),
        isNull,
      );
    });

    test('a gym without cardio machines keeps the run outside', () {
      expect(
        gymMachineFor(
          CardioSessionType.easy,
          contextOf(const {CardioModality.outdoorRun, CardioModality.walk}),
          CardioModality.outdoorRun,
        ),
        isNull,
      );
    });
  });

  test('cardio on a lifting day is on the machine, alone it is outside', () {
    const profile = TrainingProfile(daysPerWeek: 3);
    final needs = [
      for (var i = 0; i < 6; i++)
        const CardioNeed(
          type: CardioSessionType.easy,
          minutes: 30,
          modality: CardioModality.outdoorRun,
          inGym: CardioModality.treadmill,
          zone: 2,
          reason: PlanReason.zone2Base,
        ),
    ];
    final week = planWeek(
      WeekPlannerInput(
        today: monday,
        profile: profile,
        strength: smartCandidates(profile, doneSessions: 0),
        cardio: needs,
        settings: const PlannerSettings(minRestDays: 0),
      ),
    );
    final liftingDays = {
      for (final s in week)
        if (s.kind == PlannedKind.strength) s.day,
    };
    final cardio = week.where((s) => s.kind == PlannedKind.cardio).toList();
    final onLiftingDays = cardio.where((s) => liftingDays.contains(s.day));
    final alone = cardio.where((s) => !liftingDays.contains(s.day));
    expect(onLiftingDays, isNotEmpty);
    expect(alone, isNotEmpty);
    for (final s in onLiftingDays) {
      expect(s.cardio!.modality, CardioModality.treadmill);
    }
    for (final s in alone) {
      expect(s.cardio!.modality, CardioModality.outdoorRun);
    }
  });
}
