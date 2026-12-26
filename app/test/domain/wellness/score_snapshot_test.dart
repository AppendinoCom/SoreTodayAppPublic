import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/readiness_day.dart';
import 'package:soretoday/domain/wellness/score_snapshot.dart';
import 'package:soretoday/domain/wellness/sleep_day.dart';
import 'package:soretoday/domain/wellness/sleep_rules.dart';

import '../../support/snapshot_lifter.dart';

const _fixture = '../fixtures/wellness-snapshot.json';

/// The moments of Energy, which depend on where the test runs.
const _moments = ['wokeAt', 'bedtime'];

Map<String, Object?> _withoutMoments(Map<String, Object?> snapshot) => {
  ...snapshot,
  if (snapshot['energy'] case final Map<String, Object?> energy)
    'energy': {
      for (final MapEntry(:key, :value) in energy.entries)
        if (!_moments.contains(key)) key: value,
    },
};

void main() {
  test('a day with nothing at all carries the zeros and what is missing, '
      'never a score', () {
    final snapshot = scoreSnapshotOf(
      SnapshotInputs(
        history: ReadinessHistory(
          sleep: SleepInputs(
            days: const {},
            checkIns: const {},
            loadPoints: (_) => 0,
            goal: 480,
          ),
          loads: const {},
        ),
      ),
      snapshotDay,
    );
    expect(snapshot['algorithm'], wellnessAlgorithm);
    for (final score in ['sleep', 'readiness', 'readinessBand', 'energy']) {
      expect(snapshot.containsKey(score), isFalse, reason: score);
    }
    expect((snapshot['strain']! as Map)['value'], 0);
    expect((snapshot['load']! as Map)['status'], 'calibrating');
    expect((snapshot['age']! as Map).containsKey('estimate'), isFalse);
  });

  test('the numbers of a whole day are the ones of the shared case, which '
      'the API and the web read too', () {
    final snapshot = scoreSnapshotOf(
      snapshotLifter(today: snapshotPlanned),
      snapshotDay,
    );
    final file = File(_fixture);
    if (Platform.environment.containsKey('WRITE_SHARED_CASES')) {
      const pretty = JsonEncoder.withIndent('  ');
      file.writeAsStringSync('${pretty.convert(snapshot)}\n');
    }
    final shared = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    // Through JSON, as the document is stored: 5.0 and 5 are one number.
    final stored = jsonDecode(jsonEncode(snapshot)) as Map<String, Object?>;
    expect(_withoutMoments(stored), _withoutMoments(shared));
  });

  test('the scores are the ones the screens show', () {
    final inputs = snapshotLifter();
    final snapshot = scoreSnapshotOf(inputs, snapshotDay);
    final readiness = inputs.history.on(snapshotDay)!;
    final sleep = inputs.history.sleepOn(snapshotDay);
    expect(snapshot['readiness'], readiness.score);
    expect(snapshot['readinessBand'], readiness.band.name);
    expect(snapshot['bodySignalsOff'], readiness.bodySignalsOff);
    expect(snapshot['sleep'], sleep.score);
    expect(snapshot['sleepNeeded'], sleep.needed.minutes);
    // Rounded for show, the parts give the shown score.
    final parts = (snapshot['readinessDetails']! as Map)['parts'] as List;
    final weights = [for (final part in parts) (part as Map)['weight'] as num];
    expect(weights.reduce((a, b) => a + b), closeTo(100, 0.01));
  });

  test('says which check-in it counts', () {
    final snapshot = scoreSnapshotOf(snapshotLifter(), snapshotDay);
    expect(snapshot['checkInAt'], '2026-12-14T06:30:00.000Z');
    final without = scoreSnapshotOf(
      snapshotLifter(checkIns: const []),
      snapshotDay,
    );
    expect(without.containsKey('checkInAt'), isFalse);
  });

  test('the bank says each of its nights, newest first, and how much it '
      'counts', () {
    final nights = snapshotNights();
    final snapshot = scoreSnapshotOf(
      snapshotLifter(
        days: [
          for (final night in nights)
            if (night.day != snapshotDay.addDays(-2)) night,
        ],
      ),
      snapshotDay,
    );
    final sleep = snapshot['sleepDetails']! as Map;
    final bank = [
      for (final night in sleep['bankNights'] as List)
        night as Map<String, Object?>,
    ];
    expect([for (final night in bank) night['weight']], SleepRules.bankWeights);
    // 402 minutes of 480 last night; two nights back nothing was recorded.
    expect(bank.first['minutes'], -78);
    expect(bank[2].containsKey('minutes'), isFalse);
    final sum = bank.fold<double>(
      0,
      (sum, night) =>
          sum +
          (night['minutes'] as num? ?? 0) *
              (night['weight']! as num).toDouble(),
    );
    expect(sleep['bank'], sum.round());
  });

  test('the automatic heart-rate zones are said of today only, and left out '
      'when nothing is known of the heart', () {
    final inputs = snapshotLifter(today: snapshotPlanned);
    expect(scoreSnapshotOf(inputs, snapshotDay)['heartZones'], {
      'lowers': [131, 144, 157, 170],
      'from': 'reserve',
    });
    final yesterday = scoreSnapshotOf(inputs, snapshotDay.addDays(-1));
    expect(yesterday.containsKey('heartZones'), isFalse);
    final unknown = scoreSnapshotOf(
      snapshotLifter(today: snapshotPlanned, knowsZones: false),
      snapshotDay,
    );
    expect(unknown.containsKey('heartZones'), isFalse);
  });

  test('Energy and the plan are said of today only', () {
    final inputs = snapshotLifter(today: snapshotPlanned);
    final today = scoreSnapshotOf(inputs, snapshotDay);
    final yesterday = scoreSnapshotOf(inputs, snapshotDay.addDays(-1));
    expect(today.containsKey('energy'), isTrue);
    expect((today['strain']! as Map)['planned'], 72);
    expect(yesterday.containsKey('energy'), isFalse);
    expect((yesterday['strain']! as Map).containsKey('planned'), isFalse);
  });

  test('the course of Energy only goes down, a point at a time or more', () {
    final snapshot = scoreSnapshotOf(
      snapshotLifter(today: snapshotPlanned),
      snapshotDay,
    );
    final course = [
      for (final step in (snapshot['energy']! as Map)['course'] as List)
        step as Map<String, Object?>,
    ];
    expect(course.first['after'], 0);
    for (var i = 1; i < course.length; i++) {
      expect(
        course[i]['after']! as int,
        greaterThan(course[i - 1]['after']! as int),
      );
      expect(
        course[i]['value']! as int,
        lessThan(course[i - 1]['value']! as int),
      );
    }
  });

  group('the stored snapshot', () {
    test('is from older formulas only with a lower version', () {
      expect(isOutdatedSnapshot({'algorithm': wellnessAlgorithm - 1}), isTrue);
      expect(isOutdatedSnapshot({'algorithm': wellnessAlgorithm}), isFalse);
      expect(isOutdatedSnapshot({'algorithm': wellnessAlgorithm + 1}), isFalse);
      expect(isOutdatedSnapshot(null), isTrue);
    });

    test('is the same whatever the order of its keys and its moment', () {
      const scores = <String, Object?>{'algorithm': 3, 'sleep': 70};
      expect(
        sameSnapshot(const <String, Object?>{
          'sleep': 70,
          'at': '2026-12-14T06:00:00.000Z',
          'algorithm': 3,
        }, scores),
        isTrue,
      );
      expect(
        sameSnapshot(const <String, Object?>{
          'sleep': 71,
          'algorithm': 3,
        }, scores),
        isFalse,
      );
      expect(sameSnapshot(null, scores), isFalse);
    });
  });

  group('what changed', () {
    final everything = snapshotDay.addDays(-181);
    CalendarDay? changed(SnapshotInputs before, SnapshotInputs after) =>
        firstChangedDay(before, after, everything: everything);

    test('is nothing for the same nights, answers and workouts', () {
      expect(changed(snapshotLifter(), snapshotLifter()), isNull);
    });

    test('is the earliest day that differs', () {
      final answers = snapshotCheckIns();
      final edited = [
        for (final answer in answers)
          if (answer.day == snapshotDay.addDays(-3))
            CheckIn(
              day: answer.day,
              soreness: 5,
              rested: answer.rested,
              stress: answer.stress,
              answeredAt: answer.answeredAt,
            )
          else
            answer,
      ];
      expect(
        changed(snapshotLifter(), snapshotLifter(checkIns: edited)),
        snapshotDay.addDays(-3),
      );
      final fewer = snapshotWorkouts()
          .where((w) => w.id != 'workout-6' && w.id != 'workout-2')
          .toList();
      expect(
        changed(snapshotLifter(), snapshotLifter(workouts: fewer)),
        snapshotDay.addDays(-6),
      );
    });

    test('is today for a changed plan and every day for a changed goal', () {
      expect(
        changed(snapshotLifter(), snapshotLifter(today: snapshotPlanned)),
        snapshotDay,
      );
      expect(changed(snapshotLifter(), snapshotLifter(goal: 450)), everything);
    });

    test('is today for other heart-rate zones', () {
      expect(
        changed(
          snapshotLifter(today: snapshotPlanned),
          snapshotLifter(today: snapshotPlanned, zones: [132, 145, 158, 171]),
        ),
        snapshotDay,
      );
    });
  });
}
