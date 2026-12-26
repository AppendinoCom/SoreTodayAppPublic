import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/slot_change.dart';
import 'package:soretoday/domain/plan/update/pinned_defaults.dart';

import 'update_fixture.dart';

void main() {
  final plan = twoDayPlan();
  Map<String, Exercise> known([List<Exercise> others = const []]) => {
    for (final exercise in [...updateExercises, ...others])
      exercise.id: exercise,
  };

  test('nothing is written where the app says the same', () {
    expect(withPinnedDefaults(plan, known()).toJson(), plan.toJson());
    expect(withPinnedDefaults(plan, const {}).toJson(), plan.toJson());
  });

  test('a slot says the note and the substitutions the app has otherwise', () {
    final pinned = withPinnedDefaults(
      plan,
      known(const [
        Exercise(id: 'squat', name: 'Squat', note: 'Another program\'s.'),
        Exercise(id: 'press', name: 'Bench Press'),
        Exercise(id: 'row', name: 'Row', note: 'Only there.'),
      ]),
    );
    expect(slotIn(pinned, 2, 'd2', 'd2.squat').note, 'Brace.');
    expect(slotIn(pinned, 1, 'd1', 'd1.press').substitutionIds, ['dip']);
    // The program has no note here: an empty one covers the other's.
    expect(slotIn(pinned, 1, 'd1', 'd1.row').note, '');
  });

  test('a week with another exercise says that one\'s', () {
    final json = plan.toJson();
    final weeks = (json['weeks']! as List).cast<Map<String, Object?>>();
    weeks[2]['patches'] = {
      'd2.squat': {'exercise': 'row'},
    };
    final pinned = withPinnedDefaults(
      Program.fromJson(json),
      known(const [Exercise(id: 'squat', name: 'Squat', note: 'Other.')]),
    );
    expect(slotIn(pinned, 1, 'd2', 'd2.squat').note, 'Brace.');
    expect(slotIn(pinned, 3, 'd2', 'd2.squat').note, isNull);
  });

  test('a swap does not get the note of the exercise it replaced', () {
    final pinned = withPinnedDefaults(
      plan,
      known(const [Exercise(id: 'squat', name: 'Squat', note: 'Other.')]),
    );
    const swap = SlotChange(
      slotId: 'd2.squat',
      cycle: 1,
      weekNumber: 2,
      dayId: 'd2',
      patch: {'exercise': 'dip'},
    );
    const effort = SlotChange(
      slotId: 'd2.squat',
      cycle: 1,
      weekNumber: 1,
      dayId: 'd2',
      patch: {'restNote': '3 min'},
    );
    final changes = withoutPinsOfSwapped(
      [swap, effort],
      before: plan,
      after: pinned,
    );
    expect(changes.first.patch, {'exercise': 'dip', 'note': null});
    expect(changes.last.patch, effort.patch);
  });
}
