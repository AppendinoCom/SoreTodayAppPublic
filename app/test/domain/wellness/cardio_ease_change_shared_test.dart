import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/wellness/readiness_cardio_apply.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../../support/shared_answers.dart';
import '../../support/shared_sheets.dart';

/// The cases the API reads too (`fixtures/cardio-ease-change.json`).
void main() {
  final shared = sharedFixture('cardio-ease-change');
  testSharedCases('cardio-ease-change', shared, (json) {
    final change = cardioEaseChangeOf(
      WorkoutReadiness.fromJson({'level': 'lighter', 'cardio': json['cardio']}),
      [
        for (final slot in json['slots']! as List<Object?>)
          Slot.fromJson(slot! as Map<String, Object?>),
      ],
    );
    if (change == null) return null;
    final intervals = change.intervals;
    return {
      'intervals': intervals == null
          ? null
          : {
              'rounds': intervals.rounds,
              'seconds': intervals.work.seconds ?? 0,
            },
      'secondsBefore': change.mainBefore,
      'secondsAfter': change.mainAfter,
      'zone': change.zone,
    };
  });
}
