import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/domain/model/program.dart';

import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workouts_nav.dart';

/// Integrated partials are done within the sets; a drop set comes on top.
final _program = Program.fromJson(const {
  'id': 'p2',
  'name': 'P2',
  'techniques': [
    {
      'id': 'integrated-partials',
      'name': 'Integrated Partials',
      'description': 'Alternate full reps with half reps.',
    },
    {'id': 'drop', 'name': 'Dropset'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Push',
      'slots': [
        {
          'id': 's1',
          'exercise': 'press',
          'technique': 'integrated-partials',
          'sets': [
            {'x': 2, 'reps': '8-10', 'technique': 'integrated-partials'},
          ],
        },
        {
          'id': 's2',
          'exercise': 'curl',
          'technique': 'drop',
          'sets': [
            {'reps': '8-10'},
          ],
          'extensions': [
            {'type': 'drop', 'weightChange': '-25%'},
          ],
        },
      ],
    },
  ],
});

void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  testWidgets('a technique without sets of its own is named on the day', (
    tester,
  ) async {
    await seedTraining(db);
    await ProgramRepository(db).save(_program);
    await ProgramRepository(db).switchTo('p2', at: DateTime(2026, 12));
    await pumpTrainingApp(tester, db);
    await goTo(tester, programDayRoute(1, 'd1'));

    expect(find.text('INTEGRATED PARTIALS'), findsOneWidget);
    expect(find.text('DROPSET'), findsOneWidget);
    expect(find.textContaining('−25%'), findsOneWidget);

    await tester.tap(find.text('INTEGRATED PARTIALS'));
    await tester.pumpAndSettle();
    expect(find.text('Alternate full reps with half reps.'), findsOneWidget);
    await closeApp(tester);
  });
}
