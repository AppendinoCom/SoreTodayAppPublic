import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_entry.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_paces.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_suggestion.dart';
import 'package:soretoday/domain/cardio/modality_choice.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';
import 'package:soretoday/domain/cardio/weekly_mix.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/stats/periods.dart';

import 'cardio_fixtures.dart';

final _everywhere = availableModalities(null);

CardioSuggestion _suggest({
  CardioModality? favourite,
  List<CardioActivity>? history,
  double legs = 1,
}) => suggestCardio(
  CardioContext(
    now: monday,
    available: _everywhere,
    prefs: CardioPrefs(
      standalone: CardioShape(on: true, minutes: 30, activity: favourite),
    ),
    history: history ?? settledIn,
    legFreshness: legs,
  ),
);

void main() {
  group('choosing', () {
    test('without a favourite no session goes to the water or the hills', () {
      for (final type in CardioSessionType.values) {
        for (final legs in [1.0, 0.5]) {
          final m = chooseModality(
            type,
            CardioContext(
              now: monday,
              available: _everywhere,
              legFreshness: legs,
            ),
          );
          expect(m.isOuting, isFalse, reason: '$type $legs');
        }
      }
    });

    test('another activity suits no session at all', () {
      for (final type in CardioSessionType.values) {
        expect(suitedTo(type), isNot(contains(CardioModality.other)));
      }
    });

    test('a hike is easy or long, never hard', () {
      for (final type in CardioSessionType.values) {
        final suits = suitedTo(type).contains(CardioModality.hike);
        expect(
          suits,
          type == CardioSessionType.easy || type == CardioSessionType.long,
          reason: type.name,
        );
      }
    });

    test('tired legs and a favourite swim: a swim', () {
      final s = _suggest(favourite: CardioModality.swim, legs: 0.45);
      expect(s.session.modality, CardioModality.swim);
      expect(s.session.type.isHard, isFalse);
    });
  });

  group('a picked modality', () {
    test('a swim picked on a HIIT day swims 100 m repeats instead', () {
      final s = suggestCardio(
        CardioContext(
          now: monday,
          available: _everywhere,
          prefs: const CardioPrefs(goal: CardioGoal.buildMuscle),
          history: settledIn,
        ),
        on: CardioModality.swim,
      );
      expect(s.session.modality, CardioModality.swim);
      expect(s.session.type, CardioSessionType.intervals);
    });

    test('a hike picked on a hard day is an easy hike', () {
      expect(
        typeFor(CardioModality.hike, CardioSessionType.hiit),
        CardioSessionType.easy,
      );
      expect(
        typeFor(CardioModality.rowing, CardioSessionType.hiit),
        CardioSessionType.hiit,
      );
    });
  });

  group('swim sessions', () {
    test('the hard session of the week is 100 m repeats by distance', () {
      final s = _suggest(favourite: CardioModality.swim);
      expect(s.reason, SuggestionReason.hardDue);
      expect(s.session.modality, CardioModality.swim);
      expect(s.session.type, CardioSessionType.intervals);
      final work = s.session.segments.where((x) => x.kind == SegmentKind.work);
      expect(work.length, inInclusiveRange(3, 16));
      expect(work.every((x) => x.meters == 100 && x.seconds == null), isTrue);
      expect(work.first.target.hasPace, isTrue);
      expect(s.paces, isNotNull);
    });

    test('an easy swim is one steady stretch at an easy pace', () {
      final session = buildSession(
        CardioSessionType.easy,
        CardioModality.swim,
        minutes: 30,
        paces: pacesForTest(),
      );
      expect(session.segments.last.kind, SegmentKind.steady);
      expect(session.segments.last.target.hasPace, isTrue);
      expect(session.minutes, 30);
    });

    test('a tempo swim is 400 m blocks', () {
      final session = buildSession(
        CardioSessionType.tempo,
        CardioModality.swim,
        minutes: 40,
        paces: pacesForTest(),
      );
      final work = session.segments.where((x) => x.kind == SegmentKind.work);
      expect(work.every((x) => x.meters == 400), isTrue);
    });
  });

  test('a favourite hike gets an easy and a long session by time', () {
    const prefs = CardioPrefs(
      weeklyMinutes: 120,
      standalone: CardioShape(
        on: true,
        minutes: 30,
        activity: CardioModality.hike,
      ),
    );
    final history = [
      // The hard sessions of the week are done.
      activity(2, hard: true, from: addWeeks(weekStartOf(monday), 1)),
    ];
    final context = CardioContext(
      now: monday,
      available: _everywhere,
      prefs: prefs,
      history: history,
    );
    final easy = chooseModality(CardioSessionType.easy, context);
    final long = chooseModality(CardioSessionType.long, context);
    expect(easy, CardioModality.hike);
    expect(long, CardioModality.hike);
    final session = buildSession(CardioSessionType.long, long, minutes: 90);
    expect(session.segments.every((x) => x.seconds != null), isTrue);
    expect(session.segments.any((x) => x.target.hasPace), isFalse);
  });

  group('a logged session', () {
    CardioActivity logged(CardioEntry entry, {String name = 'Session'}) {
      final workout = cardioEntryWorkout(
        entry,
        id: 'w1',
        name: name,
        exerciseId: 'ex',
      );
      return cardioActivities(
        [workout],
        {
          'ex': Exercise(
            id: 'ex',
            name: 'Other Activity',
            libraryId: 'cardio-other',
            inputMode: SetInputMode.distance,
          ),
          'swim': Exercise(
            id: 'swim',
            name: 'Swimming',
            libraryId: 'cardio-swim',
            inputMode: SetInputMode.distance,
          ),
        },
      ).single;
    }

    test('another activity counts its time, no distance', () {
      final a = logged(
        CardioEntry(
          modality: CardioModality.other,
          start: daysAgo(1),
          seconds: 3600,
          metrics: const CardioMetrics(effort: 5),
        ),
        name: 'Tennis',
      );
      expect(a.modality, CardioModality.other);
      expect(a.meters, 0);
      expect(a.isHard, isFalse);
      expect(minutesInWeek([a], weekStartOf(a.at)), 60);
    });

    test('a hard one (effort 7 and up) counts as a hard session', () {
      final a = logged(
        CardioEntry(
          modality: CardioModality.other,
          start: daysAgo(1),
          seconds: 5400,
          metrics: const CardioMetrics(effort: 8),
        ),
      );
      expect(a.isHard, isTrue);
    });

    test('a swim takes its distance from the pool and the lengths', () {
      final entry = CardioEntry(
        modality: CardioModality.swim,
        start: _start,
        seconds: 1800,
        metrics: const CardioMetrics(poolLength: 25, laps: 48),
      );
      expect(entry.loggedMeters, 1200);
      final typed = CardioEntry(
        modality: CardioModality.swim,
        start: _start,
        seconds: 1800,
        meters: 1500,
        metrics: entry.metrics,
      );
      expect(typed.loggedMeters, 1500);
    });

    test('the workout is finished and named', () {
      final workout = cardioEntryWorkout(
        CardioEntry(
          modality: CardioModality.hike,
          start: _start,
          seconds: 7200,
          meters: 12000,
        ),
        id: 'w',
        name: 'Hike',
        exerciseId: 'ex',
      );
      expect(workout.completedAt, _start.add(const Duration(hours: 2)));
      expect(workout.name, 'Hike');
      final set = workout.exercises.single.sets.single;
      expect(set.meters, 12000);
      expect(workout.exercises.single.slotId, workout.plan!.slots.single.id);
    });
  });
}

final _start = DateTime(2026, 12, 6, 9);

CardioPaces? pacesForTest() =>
    pacesFor(CardioModality.swim, const [], now: monday);
