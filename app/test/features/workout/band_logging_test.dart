import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/domain/gym/equipment_items.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/choice_field.dart';

import 'workout_harness.dart';

/// A band-assisted pull-up planned by weight and reps, as a program
/// written before bands had a model would have it.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'Bands',
  'exercises': [
    {
      'id': 'assisted',
      'name': 'Band Assisted Pull-Up',
      'equipment': ['band', 'pull-up-bar'],
    },
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Pull',
      'slots': [
        {
          'id': 's.assisted',
          'exercise': 'assisted',
          'sets': [
            {'reps': '6-8'},
          ],
        },
      ],
    },
  ],
  'weeks': [<String, Object?>{}],
});

const _gym = Gym(
  id: 'home',
  name: 'Home',
  equipment: {GymItem.pullUpBar, GymItem.pullUpBands},
  weights: GymWeights(
    bands: [
      GymBand(color: '#D94141', name: 'Light', minKg: 7, maxKg: 16),
      GymBand(color: '#2B2B2B', minKg: 11, maxKg: 27),
    ],
  ),
);

void main() {
  const prefs = {
    AppPrefs.keyTimerEnabled: false,
    AppPrefs.keyActiveGym: 'home',
  };

  testWidgets("an assisted pull-up picks one of the gym's bands", (
    tester,
  ) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: prefs, seed: (_) => GymRepository(h.db).save(_gym));

    final field = find.descendant(
      of: h.row('working-0'),
      matching: find.byType(ChoiceField),
    );
    expect(field, findsOneWidget);
    await h.tap(field);
    // Lightest to heaviest, no band first.
    final labels = [
      for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
        ((tile.title! as Text).data),
    ];
    expect(labels, ['No band', 'Light', 'Black']);
    await h.tap(find.text('Light').last);
    await tester.enterText(h.fieldOf('working-0', 0), '7');
    await h.tap(h.tickOf('working-0'));

    final set = (await h.done('assisted')).sets.single;
    expect((set.weightText, set.reps, set.weight), ('Light', 7, null));
  });
}
