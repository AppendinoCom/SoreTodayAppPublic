import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';

void main() {
  test('prefs read back as they were saved', () {
    const prefs = CardioPrefs(
      goal: CardioGoal.loseFat,
      focus: RunFocus.tenK,
      weeklyMinutes: 120,
      afterLifting: CardioShape(
        on: true,
        minutes: 12,
        activity: CardioModality.bike,
      ),
      standalone: CardioShape(
        on: true,
        minutes: 45,
        activity: CardioModality.outdoorRun,
      ),
      skipped: {CardioModality.swim},
    );
    // The goal is the training profile's, handed in, not stored here.
    expect(prefs.toJson().containsKey('goal'), isFalse);
    final back = CardioPrefs.fromJson(prefs.toJson(), goal: CardioGoal.loseFat);
    expect(back, prefs);
  });

  test('old clients still read about the same week', () {
    const prefs = CardioPrefs(
      afterLifting: CardioShape(on: true, minutes: 15),
      standalone: CardioShape(
        on: true,
        minutes: 30,
        activity: CardioModality.rowing,
      ),
    );
    final json = prefs.toJson();
    expect(
      (json['days'], json['minutes'], json['favourite']),
      (3, 30, 'rowing'),
    );
  });

  test('settings from before the target migrate on read', () {
    final old = CardioPrefs.fromJson({
      'focus': 'fiveK',
      'days': 4,
      'minutes': 30,
      'favourite': 'bike',
      'skip': ['swim'],
    }, goal: CardioGoal.loseFat);
    expect(old.weeklyMinutes, 120);
    expect(old.focus, RunFocus.fiveK);
    expect(
      old.standalone,
      const CardioShape(on: true, minutes: 30, activity: CardioModality.bike),
    );
    // Fat loss had a block after lifting in its Smart workout: still on.
    expect(old.afterLifting.on, isTrue);
    expect(old.afterLifting.activity, CardioModality.bike);
    expect(old.skipped, {CardioModality.swim});
  });

  test('a lifting-first goal migrates without a block after lifting', () {
    final old = CardioPrefs.fromJson({
      'days': 2,
      'minutes': 20,
    }, goal: CardioGoal.buildMuscle);
    expect(old.weeklyMinutes, 40);
    expect(old.afterLifting.on, isFalse);
    expect(old.standalone.minutes, 20);
  });

  test('odd stored values are clamped, nothing stored is the default', () {
    final odd = CardioPrefs.fromJson({'days': 40, 'minutes': 5});
    expect(odd.weeklyMinutes, 70);
    expect(odd.standalone.minutes, 20);
    expect(
      CardioPrefs.fromJson(null, goal: CardioGoal.getStronger),
      CardioPrefs.defaultFor(CardioGoal.getStronger),
    );
    final wild = CardioPrefs.fromJson({
      'weeklyMinutes': 9000,
      'afterLifting': {'on': true, 'minutes': 90},
    });
    expect(wild.weeklyMinutes, 600);
    expect(wild.afterLifting.minutes, 30);
  });

  test('both kinds off, or a target of 0, plans no cardio', () {
    const off = CardioPrefs(standalone: CardioShape(minutes: 30));
    expect(off.plansCardio, isFalse);
    expect(const CardioPrefs(weeklyMinutes: 0).plansCardio, isFalse);
    expect(const CardioPrefs().plansCardio, isTrue);
  });

  test('a preferred activity counts only where the lifter can do it', () {
    const prefs = CardioPrefs(
      standalone: CardioShape(
        on: true,
        minutes: 30,
        activity: CardioModality.rowing,
      ),
    );
    expect(
      prefs.preferredAmong(prefs.standalone, {CardioModality.rowing}),
      CardioModality.rowing,
    );
    expect(prefs.preferredAmong(prefs.standalone, {CardioModality.bike}), null);
    final skipped = prefs.copyWith(skipped: {CardioModality.rowing});
    expect(
      skipped.preferredAmong(skipped.standalone, {CardioModality.rowing}),
      null,
    );
  });
}
