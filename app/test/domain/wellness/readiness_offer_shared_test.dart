import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/wellness/baseline.dart';
import 'package:soretoday/domain/wellness/readiness.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/readiness_offer.dart';
import 'package:soretoday/domain/wellness/readiness_plan.dart';

import '../../support/shared_answers.dart';
import '../../support/shared_sheets.dart';
import 'readiness_plan_fixtures.dart';

/// Every morning the cases name, with the band of the day before.
final _days = <String, (Readiness?, ReadinessBand?)>{
  'none': (null, null),
  'high': (highDay, null),
  'moderate': (moderateDay, null),
  'hold': (holdDay, null),
  'low': (lowDay, null),
  'secondLow': (lowDay, ReadinessBand.low),
  'signalsOff': (withWarnings(moderateDay), null),
  'sureLow': (fromWatch(hrvMs: 30, bpm: 62), null),
  'sureHold': (fromWatch(hrvMs: 44, bpm: 58), null),
  'learningLow': (
    fromWatch(hrvMs: 30, bpm: 62, state: BaselineState.learning),
    null,
  ),
};

/// The cases the API reads too (`fixtures/readiness-offer.json`). What a
/// morning asks of the plan goes to the server with the day's snapshot, so
/// the file says it of every day it names (`days`).
void main() {
  final shared = sharedFixture('readiness-offer');

  group('the days', () {
    testSharedCases('readiness-offer', shared, (json) {
      final (readiness, yesterday) = _days[json['name']]!;
      final plan = readinessPlanOf(
        readiness: readiness,
        yesterday: yesterday,
        liftingPlanned: true,
        cardioPlanned: false,
        settings: const ReadinessPlanSettings(adjusts: true),
      );
      return {
        'level': plan.level.name,
        'restFirst': plan.restFirst,
        'confidence': plan.confidence.name,
      };
    }, key: 'days');
  });

  group('what today asks', () {
    testSharedCases('readiness-offer', shared, (json) {
      final (readiness, yesterday) = _days[json['day']]!;
      final planned = json['planned']! as Map<String, Object?>;
      final answer = json['answer'] as Map<String, Object?>?;
      final today = todaysOffer(
        readiness: readiness,
        yesterday: yesterday,
        liftingPlanned: planned['lifting']! as bool,
        cardioPlanned: planned['cardio']! as bool,
        settings: ReadinessPlanSettings(adjusts: json['adjusts']! as bool),
        started: json['started']! as bool,
        answer: answer == null
            ? null
            : ReadinessAnswer(
                level: ReadinessLevel.values.byName(answer['level']! as String),
                choice: ReadinessChoice.lighter,
                restFirst: answer['restFirst']! as bool,
              ),
      );
      return {
        'offer': today.offer?.kind.name,
        'choices': [
          for (final choice
              in today.offer?.choices ?? const <ReadinessChoice>[])
            choice.name,
        ],
        'stands': today.stands,
        'canChange': today.canChange,
      };
    });
  });

  group('on its own', () {
    testSharedCases('readiness-offer', shared, (json) {
      final (readiness, yesterday) = _days[json['day']]!;
      final workout = json['workout']! as Map<String, Object?>;
      return choiceOnItsOwn(
        readiness: readiness,
        yesterday: yesterday,
        settings: ReadinessPlanSettings(
          adjusts: json['adjusts']! as bool,
          applyOnItsOwn: json['onItsOwn']! as bool,
        ),
        lifting: workout['lifting']! as bool,
        cardio: workout['cardio']! as bool,
      )?.name;
    }, key: 'onItsOwn');
  });
}
