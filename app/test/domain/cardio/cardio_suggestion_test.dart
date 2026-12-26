import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_suggestion.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';

import 'cardio_fixtures.dart';

final _home = availableModalities({'treadmill', 'rowing-machine'});
final _shoes = availableModalities({});

CardioSuggestion _suggest({
  Set<CardioModality>? available,
  CardioPrefs prefs = const CardioPrefs(),
  List<dynamic>? history,
  double legs = 1,
}) => suggestCardio(
  CardioContext(
    now: monday,
    available: available ?? _home,
    prefs: prefs,
    history: (history ?? settledIn).cast(),
    legFreshness: legs,
  ),
);

void main() {
  test('a first week of cardio starts easy, never with HIIT', () {
    for (final goal in CardioGoal.values) {
      final s = _suggest(
        prefs: CardioPrefs(goal: goal),
        history: const [],
      );
      expect(s.reason, SuggestionReason.easyDue, reason: goal.name);
      expect(s.session.type.isHard, isFalse, reason: goal.name);
    }
  });

  test('more after a hard session today is easy only', () {
    final s = suggestCardio(
      CardioContext(
        now: monday,
        available: _home,
        prefs: const CardioPrefs(),
        history: settledIn.cast(),
        legFreshness: 1,
      ),
      easyOnly: true,
    );
    expect(s.reason, SuggestionReason.easyAfterToday);
    expect(s.session.type.isHard, isFalse);
    expect(s.session.minutes, lessThan(const CardioPrefs().minutes));
  });

  test('a fresh week with fresh legs starts with the hard session', () {
    final s = _suggest();
    expect(s.reason, SuggestionReason.hardDue);
    expect(s.session.type, CardioSessionType.intervals);
    expect(s.session.segments.first.kind, SegmentKind.warmup);
  });

  test('yesterday\'s leg day: easy, on the machine that spares the legs', () {
    final s = _suggest(legs: 0.45);
    expect(s.reason, SuggestionReason.legsTired);
    expect(s.session.type, CardioSessionType.easy);
    expect(s.session.modality, CardioModality.rowing);
    final home = _suggest(
      legs: 0.45,
      available: {CardioModality.treadmill, CardioModality.rowing},
    );
    expect(home.session.modality, CardioModality.rowing);
    expect(home.session.segments.any((x) => x.target.effort >= 7), isFalse);
  });

  test('spent legs get a recovery walk', () {
    final s = _suggest(legs: 0.2);
    expect(s.session.type, CardioSessionType.recoveryWalk);
  });

  test('no two hard days in a row', () {
    final s = _suggest(history: [activity(1, hard: true, meters: 6000)]);
    expect(s.session.type.isHard, isFalse);
    expect(s.reason, SuggestionReason.afterHardDay);
  });

  test('after the hard one, easy sessions of the standalone length', () {
    final thursday = monday.add(const Duration(days: 3));
    final context = CardioContext(
      now: thursday,
      available: _shoes,
      history: [
        ...settledIn,
        activity(2, from: thursday, hard: true, meters: 7000),
      ],
    );
    final easy = suggestCardio(context);
    expect(easy.reason, SuggestionReason.easyDue);
    expect(easy.session.type, CardioSessionType.easy);
    expect(easy.session.minutes, 30);
  });

  test('a done week suggests something light and optional', () {
    final sunday = monday.add(const Duration(days: 6));
    const prefs = CardioPrefs(weeklyMinutes: 60);
    final history = [
      ...settledIn,
      activity(4, from: sunday, hard: true, meters: 6000),
      activity(2, from: sunday, minutes: 30, meters: 5000),
    ];
    final s = suggestCardio(
      CardioContext(
        now: sunday,
        available: _shoes,
        prefs: prefs,
        history: history,
      ),
    );
    expect(s.isOptional, isTrue);
    expect(s.session.type, CardioSessionType.easy);
    expect(s.session.minutes, lessThan(30));
  });

  test('running shoes only: everything is a run or a walk', () {
    for (final legs in [1.0, 0.5, 0.2]) {
      final s = _suggest(available: _shoes, legs: legs);
      expect(s.session.modality.isOutdoors, isTrue);
    }
  });

  test('a runner on a race plan runs; paces come from own results', () {
    final s = _suggest(
      prefs: const CardioPrefs(focus: RunFocus.fiveK),
      history: [activity(10, meters: 5000, minutes: 25)],
    );
    expect(s.session.modality, CardioModality.outdoorRun);
    expect(s.paces!.isOwn, isTrue);
    expect(
      s.session.segments.where((x) => x.kind == SegmentKind.work).first.meters,
      400,
    );
  });

  test('hard sessions take turns: intervals, then tempo', () {
    final after = _suggest(
      prefs: const CardioPrefs(focus: RunFocus.tenK),
      history: [activity(9, hard: true, meters: 8000)],
    );
    expect(after.session.type, CardioSessionType.tempo);
  });

  test('fat loss without anywhere to run: HIIT on a machine', () {
    final s = _suggest(
      available: {CardioModality.airBike, CardioModality.walk},
      prefs: const CardioPrefs(goal: CardioGoal.loseFat),
    );
    expect(s.session.type, CardioSessionType.hiit);
    expect(s.session.modality, CardioModality.airBike);
  });

  test('a beginner gets the run/walk step, then walks the day after', () {
    const prefs = CardioPrefs(focus: RunFocus.beginner);
    final first = _suggest(available: _shoes, prefs: prefs);
    expect(first.session.type, CardioSessionType.runWalk);
    expect(first.reason, SuggestionReason.runWalkStep);
    final after = _suggest(
      available: _shoes,
      prefs: prefs,
      history: [activity(1, minutes: 32)],
    );
    expect(after.session.type, CardioSessionType.recoveryWalk);
    final later = _suggest(
      available: _shoes,
      prefs: prefs,
      history: [
        activity(6, minutes: 32),
        activity(4, minutes: 32),
        activity(2, minutes: 32),
      ],
    );
    final runs = later.session.segments.where(
      (x) => x.kind == SegmentKind.work,
    );
    expect(runs.first.seconds, 90);
  });

  test('keep-fit spreads the work over what is there, not yesterday\'s', () {
    final s = _suggest(
      history: [activity(1, modality: CardioModality.treadmill, minutes: 30)],
    );
    expect(s.session.modality, isNot(CardioModality.treadmill));
  });

  test('the favourite wins when it suits', () {
    final s = _suggest(
      prefs: const CardioPrefs(
        standalone: CardioShape(
          on: true,
          minutes: 30,
          activity: CardioModality.rowing,
        ),
      ),
    );
    expect(s.session.modality, CardioModality.rowing);
  });

  test('the same context gives the same session', () {
    final a = _suggest(history: [activity(3, meters: 5000)]);
    final b = _suggest(history: [activity(3, meters: 5000)]);
    expect(a.session.segments.length, b.session.segments.length);
    expect(a.session.modality, b.session.modality);
    expect(a.session.type, b.session.type);
  });

  test('a chosen modality is kept', () {
    final s = suggestCardio(
      CardioContext(now: monday, available: _home),
      on: CardioModality.rowing,
    );
    expect(s.session.modality, CardioModality.rowing);
    expect(s.paces, isNull);
  });
}
