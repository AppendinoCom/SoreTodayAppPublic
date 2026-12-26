import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/guided_intent.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/cardio/start_choice.dart';

void main() {
  const run = CardioModality.outdoorRun;

  test('choices survive JSON', () {
    const choice = StartChoice(
      way: StartWay.guided,
      goal: SessionGoal.time(1200),
      intent: GuidedIntent.fatBurn,
      minutes: 15,
    );
    final stored = const LastStartChoices().withChoice(run, choice).toJson();
    expect(LastStartChoices.fromJson(stored).of(run), choice);
  });

  test('without a choice the last goal opens the goal way', () {
    const choices = LastStartChoices();
    expect(choices.of(run), const StartChoice());
    expect(
      choices.of(run, earlierGoal: const SessionGoal.distance(5000)),
      const StartChoice(way: StartWay.goal, goal: SessionGoal.distance(5000)),
    );
    expect(
      choices.of(run, earlierGoal: const SessionGoal.open()),
      const StartChoice(),
    );
  });

  test('unreadable entries are dropped', () {
    final choices = LastStartChoices.fromJson({
      'run': {'way': 'sprint'},
      'nope': {'way': 'guided'},
      'bike': {'way': 'guided', 'intent': 'tempo', 'minutes': -3},
    });
    expect(choices.choices.keys, [CardioModality.bike]);
    expect(choices.of(CardioModality.bike).minutes, isNull);
  });

  test('a built session survives JSON as its blocks', () {
    final choice = StartChoice(
      way: StartWay.guided,
      template: CardioTemplate.fatBurn,
      blocks: [newStepBlock(SegmentKind.steady), newIntervalBlock()],
    );
    final stored = const LastStartChoices().withChoice(run, choice).toJson();
    final back = LastStartChoices.fromJson(stored).of(run);
    expect(back, choice);
    expect(back.blocks!.last, isA<IntervalBlock>());
  });

  test('a guided pick from before blocks opens on its template', () {
    const choice = StartChoice(
      way: StartWay.guided,
      intent: GuidedIntent.tempo,
      minutes: 30,
    );
    expect(choice.lastTemplate, CardioTemplate.tempo);
    expect(choice.blocks, isNull);
  });
}
