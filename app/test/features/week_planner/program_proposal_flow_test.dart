import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/planned_session_providers.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/week_plan_providers.dart';
import 'package:soretoday/data/week_plan_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/program_proposals.dart';
import 'package:soretoday/features/program/program.dart';
import 'package:soretoday/features/week_planner/planner_providers.dart';
import 'package:soretoday/features/week_planner/proposal_providers.dart';

import '../../support/test_database.dart';

/// Monday 7 December 2026, 9:00.
final _now = DateTime(2026, 12, 7, 9);
final _monday = CalendarDay(2026, 12, 7);
final _tuesday = _monday.addDays(1);
final _wednesday = _monday.addDays(2);
final _thursday = _monday.addDays(3);

const _sets = [PlannedSet(), PlannedSet(), PlannedSet()];

/// Lower on Tuesday, Upper on Thursday.
const _program = Program(
  id: 'p',
  name: 'Two Days',
  days: [
    Routine(
      id: 'lo',
      name: 'Lower',
      slots: [
        Slot(id: 'lo.squat', exerciseId: 'squat', sets: _sets),
        Slot(id: 'lo.rdl', exerciseId: 'rdl', sets: _sets),
      ],
    ),
    Routine(
      id: 'up',
      name: 'Upper',
      slots: [
        Slot(id: 'up.press', exerciseId: 'press', sets: _sets),
        Slot(id: 'up.row', exerciseId: 'row', sets: _sets),
      ],
    ),
  ],
  weeks: [ProgramWeek(), ProgramWeek()],
  schedule: [
    ScheduleEntry(weekday: 2, dayId: 'lo'),
    ScheduleEntry(weekday: 4, dayId: 'up'),
  ],
);

PlannedSession _ride({
  ActivityImportance importance = ActivityImportance.key,
}) => PlannedSession.ofActivity(
  id: 'ride',
  day: _wednesday,
  minutes: 90,
  activity: ActivityPlan(type: ActivityType.ride, importance: importance),
);

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = testDatabase();
    await ExerciseRepository(db).saveAll(const [
      Exercise(id: 'squat', name: 'Back Squat', primaryMuscles: ['Quads']),
      Exercise(
        id: 'rdl',
        name: 'Romanian Deadlift',
        primaryMuscles: ['Hamstrings'],
      ),
      Exercise(id: 'press', name: 'Bench Press', primaryMuscles: ['Chest']),
      Exercise(id: 'row', name: 'Barbell Row', primaryMuscles: ['Lats']),
    ]);
    final programs = ProgramRepository(db);
    await programs.save(_program);
    await programs.activate('p', cycle: 1, at: _now);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => _now),
      ],
    );
    container.listen(programProposalsProvider, (_, _) {});
    container.listen(plannedWeekProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<List<ProgramProposal>> proposals() async {
    await container.read(runStateProvider.future);
    await container.read(weekStateProvider.future);
    await container.read(storedWeekProvider.future);
    await container.read(upcomingPlansProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return container.read(programProposalsProvider);
  }

  group('a key ride on Wednesday with legs on Tuesday in a program', () {
    test('a swap is proposed, accepted and undone', () async {
      await PlannedSessionRepository(db).save(_ride());
      final proposal = (await proposals()).single;
      expect(proposal.kind, ProposalKind.swap);
      expect(proposal.slot.day, _tuesday);
      expect(proposal.swapWith, _thursday);
      expect(proposal.other!.title, 'Upper');

      final undo = await container
          .read(proposalActionsProvider)
          .accept(proposal);
      final moves = await WeekPlanRepository(db).moves();
      expect(moves.single.from, _tuesday);
      expect(moves.single.to, _thursday);
      expect(await proposals(), isEmpty);
      final slots = container.read(programSlotsProvider);
      expect(
        {for (final s in slots) s.day: s.title},
        {_tuesday: 'Upper', _thursday: 'Lower'},
      );
      // The program's own schedule stays as it was.
      final run = await container.read(runStateProvider.future);
      expect(run!.run.program.schedule.map((e) => (e.weekday, e.dayId)), [
        (2, 'lo'),
        (4, 'up'),
      ]);

      await undo();
      expect(await WeekPlanRepository(db).moves(), isEmpty);
      expect((await proposals()).single.kind, ProposalKind.swap);
    });

    test('declined, it is remembered and not offered again', () async {
      await PlannedSessionRepository(db).save(_ride());
      await container
          .read(proposalActionsProvider)
          .decline((await proposals()).single);
      expect(await proposals(), isEmpty);
      final stored = (await PlannedSessionRepository(db).week(_monday)).single;
      expect(stored.activity!.answers, {
        'day:2026-12-08': ProposalAnswer.declined,
      });
      expect(await WeekPlanRepository(db).moves(), isEmpty);
    });

    test('a routine ride proposes nothing', () async {
      await PlannedSessionRepository(db)
          .save(_ride(importance: ActivityImportance.routine));
      expect(await proposals(), isEmpty);
    });
  });

  test('a weekly ride with one week skipped keeps its other weeks', () async {
    final actions = container.read(plannerActionsProvider);
    await actions.saveActivity(
      PlannedSession.ofActivity(
        id: 'ride',
        day: _wednesday,
        minutes: 90,
        activity: const ActivityPlan(
          type: ActivityType.ride,
          repeat: ActivityRepeat(),
        ),
      ),
    );
    final repository = PlannedSessionRepository(db);
    final thisWeek = (await repository.week(_monday)).single;
    expect(thisWeek.id, 'ride@2026-12-09');
    expect(thisWeek.generated, isTrue);

    final nextWeek = (await repository.week(_monday.addDays(7))).single;
    await actions.removeActivity(nextWeek);
    expect(
      (await repository.week(_monday.addDays(7))).single.isSkipped,
      isTrue,
    );
    expect((await repository.week(_monday)).single.isSkipped, isFalse);
    expect(
      (await repository.week(_monday.addDays(14))).single.isSkipped,
      isFalse,
    );

    await actions.removeActivity(
      (await repository.week(_monday.addDays(14))).single,
      everyWeek: true,
    );
    expect(await repository.week(_monday.addDays(14)), isEmpty);
    expect(await repository.week(_monday.addDays(21)), isEmpty);
    expect((await repository.week(_monday)).single.day, _wednesday);
  });
}
