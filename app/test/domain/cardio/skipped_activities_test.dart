import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/activity_choice.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_conditioning.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_finisher.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_suggestion.dart';
import 'package:soretoday/domain/cardio/modality_choice.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/profile/training_profile.dart';

import 'cardio_fixtures.dart';

/// A lifter who does not run outside (the owner: "I hate outdoor
/// running"): nothing suggests or plans it, and it can still be started.
void main() {
  const run = CardioModality.outdoorRun;
  const noRun = CardioPrefs(skipped: {run}, focus: RunFocus.fiveK);
  // A gym with no cardio machines: outside is all there is.
  final park = availableModalities({});

  test('the activities a lifter skips are stored and read back', () {
    const prefs = CardioPrefs(
      skipped: {CardioModality.outdoorRun, CardioModality.hike},
    );
    final json = prefs.toJson();
    expect(json['skip'], ['run', 'hike']);
    final back = CardioPrefs.fromJson(json);
    expect(back.skipped, prefs.skipped);
    expect(back.does(run), isFalse);
    expect(back.does(CardioModality.walk), isTrue);
    expect(const CardioPrefs().toJson().containsKey('skip'), isFalse);
    expect(
      CardioPrefs.fromJson({
        'skip': ['run', 'time-travel', 7],
      }).skipped,
      {run},
    );
  });

  test('a skipped activity is never chosen, even with a running focus', () {
    for (final type in CardioSessionType.values) {
      final context = CardioContext(now: monday, available: park, prefs: noRun);
      expect(chooseModality(type, context), isNot(run), reason: type.name);
    }
  });

  test('with nothing else suitable the fallback is not a run either', () {
    final context = CardioContext(
      now: monday,
      available: const {run},
      prefs: noRun,
    );
    expect(chooseModality(CardioSessionType.hiit, context), isNot(run));
  });

  test('Suggested for today never proposes a skipped activity', () {
    for (final legs in [1.0, 0.5, 0.2]) {
      final s = suggestCardio(
        CardioContext(
          now: monday,
          available: park,
          prefs: noRun,
          legFreshness: legs,
        ),
      );
      expect(s.session.modality, isNot(run), reason: '$legs');
    }
  });

  test('a run picked by hand is still suggested as a run', () {
    final s = suggestCardio(
      CardioContext(now: monday, available: park, prefs: noRun),
      on: run,
    );
    expect(s.session.modality, run);
  });

  test('the finisher of a Smart workout skips it', () {
    for (final goal in TrainingGoal.values) {
      final session = cardioFinisher(
        available: park,
        goal: goal,
        skipped: const {run},
      );
      expect(session.modality, isNot(run), reason: goal.name);
    }
  });

  test('the Smart workout conditioning block skips it', () {
    const planner = CardioConditioning(skipped: {run});
    const outdoors = Gym(id: 'p', name: 'Park');
    for (final goal in TrainingGoal.values) {
      final block = planner.plan(
        ConditioningRequest(
          profile: TrainingProfile(goal: goal),
          sessionMinutes: 75,
          gym: outdoors,
          choice: CardioBlockChoice.finisher,
        ),
      );
      if (block == null) continue;
      expect(block.exerciseId, isNot(cardioExerciseId(run)), reason: goal.name);
    }
  });

  test('the start tiles put a skipped activity last, behind More', () {
    final options = activityOptions(null, skipped: const {run});
    expect(options.last, const ActivityOption(run, ActivityGroup.skipped));
    expect(options.where((o) => o.group == ActivityGroup.skipped).length, 1);
    final usual = activityOptions(null);
    expect(usual.any((o) => o.group == ActivityGroup.skipped), isFalse);
  });
}
