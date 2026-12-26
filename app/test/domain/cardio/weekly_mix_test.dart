import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';
import 'package:soretoday/domain/cardio/weekly_mix.dart';

import 'cardio_fixtures.dart';

/// 90 minutes a week, standalone sessions of 30 only.
const standaloneOnly = CardioPrefs(weeklyMinutes: 90);

void main() {
  test('the week is the lifter\'s target, a first week all easy', () {
    final mix = weeklyMix(standaloneOnly, const [], monday);
    expect(mix.minutes, 90);
    expect((mix.easy, mix.hard), (3, 0));
    expect(mix.isEasyStart, isTrue);
    expect(mix.weekIndex, 0);
  });

  test('with cardio in the last two weeks a week has its hard session', () {
    final mix = weeklyMix(standaloneOnly, settledIn, monday);
    expect(mix.minutes, 90);
    expect((mix.easy, mix.hard), (2, 1));
    expect(mix.isEasyStart, isFalse);
  });

  test('the first week back after two weeks without starts easy', () {
    final mix = weeklyMix(standaloneOnly, [
      activity(17, hard: true),
      activity(22),
    ], monday);
    expect(mix.isEasyStart, isTrue);
    expect(mix.hard, 0);
  });

  test('the target does not grow with last week', () {
    final lastWeek = [activity(7, minutes: 200)];
    expect(weeklyMix(standaloneOnly, lastWeek, monday).minutes, 90);
  });

  test('blocks after lifting take their share before the sessions', () {
    const prefs = CardioPrefs(
      afterLifting: CardioShape(on: true, minutes: 15),
      standalone: CardioShape(on: true, minutes: 30),
    );
    final mix = weeklyMix(prefs, settledIn, monday, liftingDays: 4);
    expect(mix.afterLiftingMinutes, 60);
    expect(mix.sessions, 1);
    expect(mix.sessionMinutes, 30);
  });

  test('only blocks after lifting: no sessions of their own', () {
    const prefs = CardioPrefs(
      afterLifting: CardioShape(on: true, minutes: 15),
      standalone: CardioShape(minutes: 30),
    );
    final mix = weeklyMix(prefs, settledIn, monday);
    expect((mix.sessions, mix.minutes), (0, 90));
  });

  test('both kinds off or a target of 0: no cardio planned', () {
    const off = CardioPrefs(standalone: CardioShape(minutes: 30));
    expect(off.plansCardio, isFalse);
    expect(weeklyMix(off, settledIn, monday).minutes, 0);
    const zero = CardioPrefs(weeklyMinutes: 0);
    expect(weeklyMix(zero, settledIn, monday).sessions, 0);
    expect(
      weekProgress(const [], weeklyMix(zero, [], monday), monday).isDone,
      isTrue,
    );
  });

  test('race focus: two hard sessions out of four', () {
    final mix = weeklyMix(
      const CardioPrefs(focus: RunFocus.tenK, weeklyMinutes: 120),
      settledIn,
      monday,
    );
    expect((mix.easy, mix.hard), (2, 2));
  });

  test('lifting first: one hard session at most', () {
    final mix = weeklyMix(
      const CardioPrefs(goal: CardioGoal.getStronger, weeklyMinutes: 180),
      settledIn,
      monday,
    );
    expect(mix.hard, 1);
  });

  test('a beginner has no hard sessions', () {
    final mix = weeklyMix(
      const CardioPrefs(focus: RunFocus.beginner),
      const [],
      monday,
    );
    expect((mix.hard, mix.easy), (0, 3));
  });

  test('progress counts minutes, blocks included, of this week only', () {
    final mix = weeklyMix(standaloneOnly, settledIn, monday);
    final thursday = monday.add(const Duration(days: 3));
    final history = [
      activity(1, from: thursday, hard: true, meters: 6000),
      activity(2, from: thursday, minutes: 12, meters: 2000),
      activity(3, from: thursday, minutes: 20, meters: 3000),
      activity(8, from: thursday, minutes: 20),
    ];
    final progress = weekProgress(history, mix, thursday);
    expect((progress.hardDone, progress.easyDone), (1, 2));
    expect(progress.metersDone, 11000);
    expect(progress.minutesDone, 62);
    expect(progress.minutesLeft, 28);
    expect(progress.isDone, isFalse);
  });

  test('the week is done once its minutes reach the target', () {
    final mix = weeklyMix(standaloneOnly, settledIn, monday);
    final thursday = monday.add(const Duration(days: 3));
    final progress = weekProgress(
      [activity(1, from: thursday, minutes: 95)],
      mix,
      thursday,
    );
    expect(progress.isDone, isTrue);
  });

  test('modalities count alike in the streak', () {
    final history = [activity(6, modality: CardioModality.rowing)];
    expect(cardioWeekStreak(history, monday), 1);
  });
}
