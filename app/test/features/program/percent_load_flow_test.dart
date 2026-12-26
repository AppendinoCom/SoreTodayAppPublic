import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/common/formatting.dart';
import 'package:soretoday/features/program/editor/percent_fields.dart';
import 'package:soretoday/features/workout/set_fields.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workouts_nav.dart';

/// The log of [seedTraining] has a bench press of 85 × 6, a maximum of
/// 102 kg, and a squat of 100 × 5, one of 116.7 kg. It has no row.
final _program = Program.fromJson(const {
  'id': 'p2',
  'name': 'P2',
  'days': [
    {
      'id': 'd1',
      'name': 'Strength',
      'slots': [
        {
          'id': 's1',
          'exercise': 'press',
          'warmups': [
            {'reps': '5', 'percent': '50'},
          ],
          'sets': [
            {'x': 3, 'reps': '5', 'percent': '75', 'rir': 2, 'rest': 180},
          ],
        },
        {
          'id': 's2',
          'exercise': 'squat',
          'sets': [
            {'x': 2, 'reps': '3', 'percent': '70-80'},
          ],
        },
        {
          'id': 's3',
          'exercise': 'dip',
          'sets': [
            {'reps': '8', 'percent': '60'},
          ],
          'percentOf': 'press',
        },
        {
          'id': 's4',
          'exercise': 'row',
          'sets': [
            {'reps': '8', 'percent': '65'},
          ],
        },
      ],
    },
  ],
});

void main() {
  late AppDatabase db;
  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await ExerciseRepository(db).saveAll(const [
      Exercise(id: 'row', name: 'Barbell Row', primaryMuscles: ['Back']),
    ]);
    await ProgramRepository(db).save(_program);
    await ProgramRepository(db).switchTo('p2', at: DateTime(2026, 12));
  });
  tearDown(() => db.close());

  Future<Slot> stored(String slotId) async {
    final run = (await ProgramRepository(db).activeRun())!;
    return run.day(1, 'd1').slots.singleWhere((slot) => slot.id == slotId);
  }

  testWidgets('the day says the percentage and what it comes to', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));

    expect(find.text(unbroken('1 × 5 · 50% · 50 kg')), findsOneWidget);
    expect(
      find.text(unbroken('3 × 5 · 75% · 75 kg · RIR 2 · rest 3 min')),
      findsOneWidget,
    );
    expect(find.text(unbroken('2 × 3 · 70–80% · 80–92.5 kg')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Barbell Row'), 200);
    expect(
      find.text(unbroken('1 × 8 · 60% of Bench Press · 60 kg')),
      findsOneWidget,
    );
    // Never logged: the percentage alone.
    expect(find.text(unbroken('1 × 8 · 65% 1RM')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a lifter who tracks no effort still sees it', (tester) async {
    await SettingsRepository(db).put('trackEffort', false);
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));
    expect(
      find.text(unbroken('3 × 5 · 75% · 75 kg · rest 3 min')),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('the workout goes by it, not by last time', (tester) async {
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));
    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();

    expect(find.text(unbroken('3 × 5 · 75% · 75 kg · RIR 2')), findsOneWidget);
    // The warm-up to do next says where its weight comes from.
    expect(find.text('50 kg × 5'), findsOneWidget);
    expect(find.text('50% of your 102 kg max'), findsOneWidget);
    // The rows after it say their percentage.
    expect(find.text(unbroken('75% · 75 kg')), findsNWidgets(3));
    await closeApp(tester);
  });

  testWidgets('a tick on an empty row logs what the plan asks for', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));
    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();
    // The warm-up first, then the first working set.
    for (final (index, weight) in [50, 75].indexed) {
      await tester.tap(find.byType(SetCheckButton).at(index));
      await tester.pumpAndSettle();
      final workouts = WorkoutRepository(db);
      final id = await workouts.latestOpenWorkoutId(since: DateTime(2020));
      final sets = (await workouts.find(id!))!.exercises.single.sets;
      expect((sets[index].weight, sets[index].reps), (weight, 5));
    }
    await closeApp(tester);
  });

  testWidgets('with the tips off the rows still say it', (tester) async {
    await SettingsRepository(db).put(AppPrefs.keyShowProgressTips, false);
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));
    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();
    expect(find.textContaining('of your'), findsNothing);
    expect(find.text(unbroken('50% · 50 kg')), findsOneWidget);
    expect(find.text(unbroken('75% · 75 kg')), findsNWidgets(3));
    await closeApp(tester);
  });

  testWidgets('the editor changes it and whose maximum it is of', (
    tester,
  ) async {
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));
    await tester.tap(find.byTooltip('Edit day').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();

    expect(find.text('≈ 102 kg from your last 4 months'), findsOneWidget);
    expect(find.text('75 kg'), findsNWidgets(3));
    final fields = find.byType(PercentField);
    // The warm-up, then three working sets.
    expect(fields, findsNWidgets(4));

    // On the way to a range the set keeps what it had last.
    await tester.enterText(fields.at(1), '80-');
    await tester.pumpAndSettle();
    expect(find.text('80-'), findsOneWidget);
    await tester.enterText(fields.at(1), '80-85');
    await tester.pumpAndSettle();
    expect(find.text('80–85 kg'), findsOneWidget);
    await tester.enterText(fields.at(2), '');
    await tester.pumpAndSettle();

    await tester.tap(find.text('1RM of'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Another exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back Squat').last);
    await tester.pumpAndSettle();
    expect(find.text('≈ 116.67 kg from your last 4 months'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final slot = await stored('s1');
    expect(
      [for (final set in slot.sets) set.percent?.label],
      ['50', '80-85', null, '75'],
    );
    expect(slot.percentOf, 'squat');
    await closeApp(tester);
  });

  testWidgets('an exercise without one gets it on request', (tester) async {
    final plain = _program.toJson();
    final days = (plain['days']! as List).cast<Map<String, Object?>>();
    days.single['slots'] = [
      {
        'id': 's1',
        'exercise': 'press',
        'sets': [
          {'reps': '5'},
        ],
      },
    ];
    await ProgramRepository(db).save(Program.fromJson(plain));
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));
    await tester.tap(find.byTooltip('Edit day').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bench Press'));
    await tester.pumpAndSettle();
    expect(find.byType(PercentField), findsNothing);
    await tester.tap(find.text('Load in % of 1RM'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(PercentField), '72,5');
    await tester.pumpAndSettle();
    expect(find.text('72.5 kg'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await stored('s1')).sets.single.percent?.label, '72.5');
    await closeApp(tester);
  });

  testWidgets('a superset keeps it next to the reps of each round', (
    tester,
  ) async {
    final plan = _program.toJson();
    final days = (plan['days']! as List).cast<Map<String, Object?>>();
    days.single['slots'] = [
      {
        'id': 's1',
        'exercise': 'press',
        'superset': 'A',
        'sets': [
          {'reps': '5', 'percent': '75'},
        ],
      },
      {
        'id': 's2',
        'exercise': 'curl',
        'superset': 'A',
        'sets': [
          {'reps': '10'},
        ],
      },
    ];
    await ProgramRepository(db).save(Program.fromJson(plan));
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));
    await tester.tap(find.byTooltip('Edit day').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Superset'));
    await tester.pumpAndSettle();
    expect(find.text('75 kg'), findsOneWidget);
    // The curl is planned without one.
    await tester.enterText(find.byType(PercentField), '80');
    await tester.pumpAndSettle();
    expect(find.text('80 kg'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await stored('s1')).sets.single.percent?.label, '80');
    expect((await stored('s2')).sets.single.percent, isNull);
    await closeApp(tester);
  });
}
