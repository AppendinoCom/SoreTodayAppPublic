import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/generator/goal_prescription.dart';
import 'package:soretoday/domain/generator/slot_edits.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

import 'smart_support.dart';

/// Edits of one exercise of a Smart workout, the API's rules as well
/// (`api/src/engine/generator/slots.ts`).
void main() {
  final banded = Slot.fromJson(const {
    'id': 's1',
    'exercise': 'band',
    'sets': [
      {'x': 3, 'reps': '8'},
    ],
    'input': 'choice',
    'choices': {
      'values': [
        {'label': 'Red'},
        {'label': 'Blue'},
      ],
    },
  });

  test('another number of sets keeps the list the load is picked from', () {
    final more = withWorkingCount(banded, 5);
    expect(more.sets, hasLength(5));
    expect(more.inputMode, SetInputMode.choice);
    expect(more.choices, isNotNull);
    expect(more.choices, banded.choices);
  });

  test('another exercise lets go of it', () {
    final other = withExerciseSets(
      banded,
      named('Chest Dip'),
      prescriptionFor(TrainingGoal.buildMuscle, ExperienceLevel.beginner),
      withRir: false,
      keepWarmups: false,
    );
    expect(other.id, 's1');
    expect(other.inputMode, SetInputMode.numeric);
    expect(other.choices, isNull);
  });
}
