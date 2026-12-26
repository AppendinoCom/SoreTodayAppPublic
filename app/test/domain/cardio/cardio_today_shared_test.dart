import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_suggestion.dart';
import 'package:soretoday/domain/cardio/planned_suggestion.dart';
import 'package:soretoday/domain/today/cardio_today.dart';
import 'package:soretoday/domain/today/today_training.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import 'cardio_fixtures.dart' as fixtures;
import 'shared_cases.dart';

/// The cases the API's cardio-today test reads too
/// (`fixtures/cardio-today.json`): the app is the reference.
void main() {
  final shared = sharedFile('cardio-today');
  final now = DateTime.parse(shared['now']! as String);

  for (final json in casesOf(shared, 'suggestions')) {
    test('suggests: ${json['name']}', () {
      expect(asJson(_shown(_suggested(shared, json, now))), json['expected']);
    });
  }

  test('suggests a session for every goal, focus, week and place', () {
    for (final json in casesOf(shared, 'sweep')) {
      expect(
        _line(_suggested(shared, json, now)!),
        json['expected'],
        reason: '$json',
      );
    }
  });

  for (final json in casesOf(shared, 'advice')) {
    test('advises: ${json['name']}', () {
      expect(asJson(_advice(json, now)), json['expected']);
    });
  }
}

CardioSuggestion? _suggested(Json shared, Json json, DateTime now) {
  final goal = CardioGoal.values.byName(json['goal']! as String);
  final prefs = CardioPrefs.fromJson({
    ...?json['prefs'] as Json?,
    'focus': ?json['focus'],
  }, goal: goal);
  final places = shared['places']! as Json;
  final histories = shared['histories']! as Json;
  final context = CardioContext(
    now: now,
    available: {
      for (final id in places[json['place']]! as List)
        CardioModality.ofId(id as String)!,
    },
    prefs: prefs,
    history: [
      for (final done in (histories[json['history']]! as List).cast<Json>())
        _done(done, now),
    ],
    legFreshness: (json['legs'] as num? ?? 1).toDouble(),
    legsNeededSoon: json['soon'] == true,
  );
  if (json['afterLifting'] == true) return suggestAfterLifting(context);
  if (json['planned'] case final Json planned) {
    return suggestPlannedCardio(
      context,
      type: CardioSessionType.values.byName(planned['type']! as String),
      modality: CardioModality.ofId(planned['modality']! as String)!,
      minutes: planned['minutes']! as int,
      easyOnly: json['easyOnly'] == true,
    );
  }
  return suggestCardio(
    context,
    on: CardioModality.ofId(json['on'] as String?),
    easyOnly: json['easyOnly'] == true,
    forReadiness: json['forReadiness'] == true,
  );
}

CardioActivity _done(Json json, DateTime now) => fixtures.activity(
  json['ago']! as int,
  from: now,
  modality: CardioModality.ofId(json['modality']! as String)!,
  minutes: json['minutes']! as int,
  meters: json['meters'] as num? ?? 0,
  hard: json['hard'] == true,
);

Json? _shown(CardioSuggestion? suggestion) => switch (suggestion) {
  null => null,
  CardioSuggestion(:final session, :final reason, :final paces) => {
    'type': session.type.name,
    'modality': session.modality.id,
    'reason': reason.name,
    'segments': [for (final s in session.segments) s.toJson()],
    'fiveK': paces?.fiveKPace.round(),
    'ownPaces': paces?.isOwn,
  },
};

/// `hiit rowing hardDue 14 1200`: the parts and the seconds of it all.
String _line(CardioSuggestion suggestion) {
  final CardioSuggestion(:session, :reason) = suggestion;
  final seconds = session.segments.fold(0, (sum, s) => sum + (s.seconds ?? 0));
  return '${session.type.name} ${session.modality.id} ${reason.name} '
      '${session.segments.length} $seconds';
}

Json _advice(Json json, DateTime now) {
  final day = json['day'] == null
      ? now
      : DateTime.parse('${json['day']} 19:00');
  final training = TodayTraining(
    day: CalendarDay.of(day),
    strengthWorkoutIds: [if (json['lifted'] == true) 'lift'],
    cardio: [
      for (final c in (json['cardio'] as List? ?? const []).cast<Json>())
        DoneCardio(
          workoutId: 'cardio',
          modality: CardioModality.ofId(c['modality']! as String)!,
          at: day,
          seconds: (c['minutes']! as int) * 60,
          isHard: c['hard'] == true,
          withLifting: c['withLifting'] == true,
        ),
    ],
    openWorkoutId: json['open'] == null ? null : 'open',
    openIsCardio: json['open'] == 'cardio',
  );
  final entry = cardioTodayEntry(
    training,
    plannedToday: json['plannedToday'] as int? ?? 0,
    upcoming: [
      for (final p in (json['upcoming'] as List? ?? const []).cast<Json>())
        PlannedSession(
          id: 'p-${p['day']}',
          day: CalendarDay.of(DateTime.parse(p['day']! as String)),
          kind: PlannedKind.values.byName(p['kind']! as String),
          workoutId: p['workoutId'] as String?,
        ),
    ],
    cardioLeft: json['cardioLeft'] as int? ?? 0,
    afterLiftingDue: json['afterLiftingDue'] == true,
    readiness: json['lighter'] == true
        ? ReadinessEase.lighter
        : ReadinessEase.none,
  );
  final easy = switch (entry) {
    CardioForLater(:final easyOnly, :final forReadiness) => (
      easyOnly,
      forReadiness,
    ),
    _ => (entry.advice.easyOnly, entry.advice.forReadiness),
  };
  return {
    'day': entry.day.day.toString(),
    'why': entry.advice.why.name,
    'continueId': entry.advice.continueId,
    'planned': entry.advice.planned?.id,
    'easyOnly': easy.$1,
    'forReadiness': easy.$2,
    // What each session of the day counts as.
    'cardio': [
      for (final c in training.cardio)
        {
          'tiring': c.isTiring,
          'covers': c.coversCardio,
          'session': c.isSession,
          'counts': c.countsAsCardio,
        },
    ],
  };
}
