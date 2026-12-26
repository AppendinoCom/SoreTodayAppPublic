import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/bands/band_load.dart';
import 'package:soretoday/domain/bands/band_role_of.dart';
import 'package:soretoday/domain/bands/band_scale.dart';
import 'package:soretoday/domain/choices/choice_progress.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plan/slot_summary.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';

const _bands = [
  GymBand(color: '#F9D648', minKg: 2, maxKg: 7),
  GymBand(color: '#D94141', name: 'Light', minKg: 7, maxKg: 16),
  GymBand(color: '#2B2B2B', minKg: 11, maxKg: 27),
];
const _gym = GymWeights(bands: _bands);

LoggedSet _set(String? label, int reps, {num? rir}) => LoggedSet(
  type: SetType.working,
  index: 0,
  loggedAt: DateTime.utc(2026, 12),
  weightText: label,
  reps: reps,
  rir: rir,
);

final _planned = PlannedSet.fromJson({'reps': '6-8'});

ExerciseSession _session(int day, List<LoggedSet> sets) => ExerciseSession(
  workoutId: 'w$day',
  at: DateTime.utc(2026, 12, day),
  sets: sets,
);

void main() {
  group('the ladder', () {
    test(
      'assistance: no band, then lightest to heaviest; lighter is harder',
      () {
        final ladder = resolveChoices(gymBandScale(BandRole.assistance), _gym);
        expect(ladder.values.map((v) => v.label).toList(), [
          noBandLabel,
          'Yellow',
          'Light',
          'Black',
        ]);
        expect(ladder.difficultyOf('Black'), 0);
        expect(ladder.difficultyOf('Light'), greaterThan(0));
        expect(ladder.difficultyOf(noBandLabel), 3);
        // Progress steps down the bands, then to no band.
        expect(ladder.harderThan('Black')?.label, 'Light');
        expect(ladder.harderThan('Yellow')?.label, noBandLabel);
        expect(ladder.harderThan(noBandLabel), isNull);
      },
    );

    test('resistance: heavier is harder, no "no band"', () {
      final ladder = resolveChoices(gymBandScale(BandRole.resistance), _gym);
      expect(ladder.values.map((v) => v.label), ['Yellow', 'Light', 'Black']);
      expect(ladder.harderThan('Yellow')?.label, 'Light');
      expect(ladder.easierThan('Yellow'), isNull);
    });

    test('a gym without listed bands gives plain colours', () {
      final ladder = resolveChoices(gymBandScale(BandRole.resistance), null);
      expect(ladder.values.first.label, 'Yellow');
      expect(ladder.values, hasLength(genericBands.length));
      expect(ladder.isGymBands, isTrue);
    });

    test('a band answers to its colour name too', () {
      final ladder = resolveChoices(gymBandScale(BandRole.resistance), _gym);
      expect(ladder.valueOf('Red')?.label, 'Light');
    });

    test('the stored list keeps role and target, not the gym', () {
      final stored = gymBandScale(BandRole.assistance, target: 'Red');
      final json = stored.toJson();
      expect(json['source'], 'gymBands');
      expect(json['band'], 'assistance');
      expect(json['target'], 'Red');
      final read = ChoiceScale.fromJson(json);
      expect(
        (read.isGymBands, read.bandRole, read.target),
        (true, BandRole.assistance, 'Red'),
      );
      // An own list writes none of it.
      expect(const ChoiceScale().toJson().containsKey('source'), isFalse);
    });
  });

  group('progression', () {
    final ladder = resolveChoices(gymBandScale(BandRole.assistance), _gym);

    test('top of the range with reps to spare: the next lighter band', () {
      final tip = choiceTipOf(
        ladder,
        planned: _planned,
        previous: _set('Black', 8, rir: 2),
      );
      expect(tip?.value.label, 'Light');
    });

    test('to failure or below the top: stay', () {
      expect(
        choiceTipOf(
          ladder,
          planned: _planned,
          previous: _set('Black', 8, rir: 0),
        ),
        isNull,
      );
      expect(
        choiceTipOf(ladder, planned: _planned, previous: _set('Black', 7)),
        isNull,
      );
    });

    test('resistance steps up to a heavier band', () {
      final up = resolveChoices(gymBandScale(BandRole.resistance), _gym);
      final tip = choiceTipOf(
        up,
        planned: _planned,
        previous: _set('Light', 8),
      );
      expect(tip?.value.label, 'Black');
    });
  });

  test('records of an assisted exercise: more assistance is no record', () {
    final ladder = resolveChoices(gymBandScale(BandRole.assistance), _gym);
    final records = choiceRecordsOf([
      _session(1, [_set('Light', 8)]),
      _session(5, [_set('Black', 12)]),
    ], ladder);
    expect(records.hardest?.label, 'Light');
    expect(records.hardest?.workoutId, 'w1');
  });

  test('an old colour list migrates: logged labels find the gym band', () {
    const own = ChoiceScale(
      direction: ScaleDirection.easier,
      values: [
        ChoiceValue('Gelb', color: '#F9D648'),
        ChoiceValue('Rot', color: '#D94141'),
        ChoiceValue('Schwarz', color: '#2B2B2B'),
      ],
    );
    final migrated = asGymBands(own);
    expect(migrated.bandRole, BandRole.assistance);
    // Old apps still read the same list.
    expect(migrated.values, own.values);
    final ladder = resolveChoices(migrated, _gym);
    expect(ladder.valueOf('Rot')?.label, 'Light');
    expect(ladder.difficultyOf('Schwarz'), 0);
    // A label of no colour on the gym keeps its logged text, off the ladder.
    expect(ladder.indexOf('Chalk'), isNull);
    final records = choiceRecordsOf([
      _session(1, [_set('Schwarz', 8)]),
      _session(3, [_set('Rot', 6), _set('Chalk', 9)]),
    ], ladder);
    expect(records.hardest?.label, 'Light');
  });

  group('estimated load', () {
    test('assistance: bodyweight less the middle of the band', () {
      expect(
        estimatedBandLoadKg(
          role: BandRole.assistance,
          label: 'Light',
          bands: _bands,
          bodyweightKg: 80,
        ),
        68.5,
      );
      expect(
        estimatedBandLoadKg(
          role: BandRole.assistance,
          label: noBandLabel,
          bands: _bands,
          bodyweightKg: 80,
        ),
        80,
      );
    });

    test('nothing made up when an input is missing', () {
      expect(
        estimatedBandLoadKg(
          role: BandRole.assistance,
          label: 'Light',
          bands: _bands,
        ),
        isNull,
      );
      expect(
        estimatedBandLoadKg(
          role: BandRole.assistance,
          label: 'Green',
          bands: const [GymBand(color: '#3E9B4F')],
          bodyweightKg: 80,
        ),
        isNull,
      );
      expect(
        estimatedBandLoadKg(
          role: BandRole.resistance,
          label: 'Black',
          bands: _bands,
        ),
        19,
      );
    });
  });

  group('band role', () {
    Exercise ex(String name, List<String> equipment) =>
        Exercise(id: name, name: name, equipment: equipment);

    test('from the catalogue: assisted helps, band alone is the load', () {
      expect(
        defaultBandRoleOf(ex('Band Assisted Pull-Up', ['band', 'pull-up-bar'])),
        BandRole.assistance,
      );
      expect(
        defaultBandRoleOf(ex('Band Reverse Fly', ['band'])),
        BandRole.resistance,
      );
      expect(
        defaultBandRoleOf(ex('Banded Squat', ['band', 'barbell'])),
        BandRole.addedToWeight,
      );
      expect(defaultBandRoleOf(ex('Pull-Up', ['pull-up-bar'])), isNull);
    });

    test('a plan logs band exercises on the gym ladder', () {
      final plan = Routine(
        id: 'r',
        name: 'Pull',
        slots: [
          const Slot(id: 's1', exerciseId: 'assisted'),
          const Slot(id: 's2', exerciseId: 'row'),
          Slot(
            id: 's3',
            exerciseId: 'own',
            inputMode: SetInputMode.choice,
            choices: gymBandScale(BandRole.resistance, target: 'Black'),
          ),
        ],
      );
      final banded = withGymBands(
        plan,
        roleOf: (id) => id == 'assisted' ? BandRole.assistance : null,
        weights: _gym,
      );
      expect(banded.slots[0].inputMode, SetInputMode.choice);
      expect(banded.slots[0].choiceScale.values.first.label, noBandLabel);
      expect(banded.slots[1].inputMode, SetInputMode.numeric);
      expect(banded.slots[2].choiceScale.values.map((v) => v.label), [
        'Yellow',
        'Light',
        'Black',
      ]);
      expect(banded.slots[2].choiceScale.target, 'Black');
    });
  });

  test('a slot states its target band in its summary', () {
    final slot = Slot(
      id: 's',
      exerciseId: 'assisted',
      inputMode: SetInputMode.choice,
      choices: gymBandScale(BandRole.assistance, target: 'Red'),
      sets: [_planned, _planned, _planned],
    );
    final summary = SlotSummary.of(slot);
    expect(summary.repLabels, ['6-8']);
    expect((summary.workingCount, summary.band), (3, 'Red'));
  });
}
