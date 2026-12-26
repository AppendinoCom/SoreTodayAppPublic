import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/library/exercise_rank.dart';
import 'package:soretoday/domain/library/movement.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';

import '../../support/shared_sheets.dart';

Exercise _exercise(
  String name, {
  String muscle = Muscle.chest,
  List<String> equipment = const ['barbell'],
  SetInputMode? input,
}) => Exercise(
  id: name,
  name: name,
  primaryMuscles: [muscle],
  equipment: equipment,
  inputMode: input,
  source: ExerciseSource.library,
);

void main() {
  final families = sharedFixture('movement-families')['families']! as Map;
  for (final MapEntry(key: family, value: names)
      in families.cast<String, List<Object?>>().entries) {
    test('the name alone says $family', () {
      for (final name in names.cast<String>()) {
        final exercise = Exercise(id: name, name: name);
        expect(movementOf(exercise).name, family, reason: name);
      }
    });
  }

  test('every family has a name to know it by', () {
    expect(families.keys, {
      for (final family in MovementFamily.values) family.name,
    });
  });

  test('a bare press is read by the muscle it trains', () {
    expect(
      movementOf(_exercise('Dumbbell Press', muscle: Muscle.frontDelts)),
      MovementFamily.overheadPress,
    );
    expect(
      movementOf(_exercise('Dumbbell Press')),
      MovementFamily.horizontalPress,
    );
  });

  test('big lifts are compound, single-joint work is not', () {
    expect(MovementFamily.squat.isCompound, isTrue);
    expect(MovementFamily.row.isCompound, isTrue);
    expect(MovementFamily.curl.isCompound, isFalse);
    expect(MovementFamily.other.isCompound, isFalse);
  });

  test('stretches, holds and cardio are not strength work', () {
    expect(isStrengthExercise(_exercise('Barbell Curl')), isTrue);
    expect(isStrengthExercise(_exercise('Chest Stretch')), isFalse);
    expect(
      isStrengthExercise(_exercise('Plank', input: SetInputMode.time)),
      isFalse,
    );
    expect(
      isStrengthExercise(
        _exercise('Treadmill', muscle: Muscle.cardio, equipment: const []),
      ),
      isFalse,
    );
  });

  test('a staple outranks an oddity of the same movement', () {
    expect(
      stapleScore(_exercise('Barbell Bench Press')),
      greaterThan(
        stapleScore(_exercise('Barbell Reverse Grip Decline Bench Press')),
      ),
    );
    expect(
      stapleScore(_exercise('Pull-Up', equipment: const ['pull-up-bar'])),
      greaterThan(
        stapleScore(_exercise('Muscle-Up', equipment: const ['pull-up-bar'])),
      ),
    );
  });
}
