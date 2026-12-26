import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';

void main() {
  test('every modality logs time and heart rate, never pace and speed', () {
    for (final m in CardioModality.values) {
      expect(m.metrics, contains(CardioMetric.duration), reason: m.name);
      expect(m.metrics, contains(CardioMetric.heartRate), reason: m.name);
      expect(
        m.metrics.contains(CardioMetric.pace) &&
            m.metrics.contains(CardioMetric.speed),
        isFalse,
        reason: m.name,
      );
    }
    expect(CardioModality.treadmill.metrics, contains(CardioMetric.incline));
    expect(CardioModality.rowing.metrics, contains(CardioMetric.strokeRate));
    expect(CardioModality.bike.metrics, contains(CardioMetric.speed));
    expect(
      CardioModality.jumpRope.metrics,
      isNot(contains(CardioMetric.distance)),
    );
  });

  test('ids are unique and read back', () {
    final ids = CardioModality.values.map((m) => m.id).toSet();
    expect(ids, hasLength(CardioModality.values.length));
    for (final m in CardioModality.values) {
      expect(CardioModality.ofId(m.id), m);
    }
    expect(CardioModality.ofId('nope'), isNull);
  });

  group('availableModalities', () {
    test('without a gym nothing is ruled out', () {
      expect(availableModalities(null), {
        for (final m in CardioModality.values)
          if (m != CardioModality.other) m,
      });
    });

    test('a home with a treadmill and a rower, plus outdoors', () {
      expect(availableModalities({'treadmill', 'rowing-machine', 'dumbbell'}), {
        CardioModality.outdoorRun,
        CardioModality.walk,
        CardioModality.treadmill,
        CardioModality.rowing,
        ..._outings,
      });
    });

    test('just running shoes leave running and walking', () {
      expect(availableModalities({}), {
        CardioModality.outdoorRun,
        CardioModality.walk,
        ..._outings,
      });
    });

    test('a spin bike and a recumbent bike are bikes', () {
      expect(availableModalities({'spin-bike'}), contains(CardioModality.bike));
      expect(
        availableModalities({GymItem.recumbentBike}),
        contains(CardioModality.bike),
      );
    });

    test('a gym saved with a coarse "cardio machine" has its machines', () {
      const old = Gym(id: 'old', name: 'Old', equipment: {'cardio-machine'});
      final at = modalitiesAt(old);
      expect(
        at,
        containsAll([CardioModality.treadmill, CardioModality.rowing]),
      );
      expect(at, isNot(contains(CardioModality.jumpRope)));
      expect(modalitiesAt(null), availableModalities(null));
    });

    test('every machine is an item of the equipment catalogue', () {
      for (final keys in cardioEquipmentKeys.values) {
        for (final key in keys) {
          expect(isCatalogueItem(key), isTrue, reason: key);
          expect(
            itemsOf(EquipmentCategory.cardio).map((item) => item.id),
            contains(key),
          );
        }
      }
    });

    test('the Home gym of the gym editor with a treadmill offers it', () {
      final home = Gym(
        id: 'home',
        name: 'Home',
        equipment: {...GymPreset.home.equipment, GymItem.treadmill},
      );
      expect(modalitiesAt(home), {
        CardioModality.outdoorRun,
        CardioModality.walk,
        CardioModality.treadmill,
        CardioModality.jumpRope,
        ..._outings,
      });
    });

    test('every machine has an equipment key; outdoors has none', () {
      for (final m in CardioModality.values) {
        final needsNone = m.isOutdoors || m == CardioModality.other;
        expect(equipmentKeyOf(m) == null, needsNone, reason: m.name);
      }
      expect(equipmentKeyOf(CardioModality.swim), GymItem.pool);
    });
  });

  group('catalogue', () {
    test('every modality has an exercise in the library', () {
      final library = withCardioEntries(
        ExerciseLibrary(
          version: 'v1',
          entries: const [
            LibraryEntry(id: '0685', name: 'Run'),
            LibraryEntry(id: '2612', name: 'Jump Rope'),
          ],
        ),
      );
      final ids = library.entries.map((e) => e.exerciseId).toSet();
      for (final m in CardioModality.values) {
        expect(ids, contains(cardioExerciseId(m)), reason: m.name);
      }
      expect(library.version, 'v1+cardio${cardioLibraryEntries.length}');
      expect(withCardioEntries(library), same(library));
    });

    test('the own entries are cardio logged by distance', () {
      for (final entry in cardioLibraryEntries) {
        expect(entry.inputMode, SetInputMode.distance);
        expect(entry.primaryMuscles, ['Cardio']);
      }
    });

    test('an exercise is known by its library entry, else by its name', () {
      Exercise exercise(String name, {String? libraryId, SetInputMode? mode}) =>
          Exercise(id: name, name: name, libraryId: libraryId, inputMode: mode);
      expect(
        modalityOfExercise(exercise('x', libraryId: 'cardio-rowing')),
        CardioModality.rowing,
      );
      expect(
        modalityOfExercise(exercise('Run', libraryId: '0685')),
        CardioModality.outdoorRun,
      );
      expect(
        modalityOfExercise(
          exercise('Concept rower', mode: SetInputMode.distance),
        ),
        CardioModality.rowing,
      );
      expect(
        modalityOfExercise(
          exercise('Morning jog', mode: SetInputMode.distance),
        ),
        CardioModality.outdoorRun,
      );
      expect(modalityOfExercise(exercise('Barbell Row')), isNull);
    });
  });
}

/// Swims, rides and hikes need no gym: they are always there.
const _outings = {
  CardioModality.swim,
  CardioModality.outdoorCycle,
  CardioModality.hike,
};
