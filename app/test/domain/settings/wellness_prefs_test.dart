import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

void main() {
  test('defaults: scores, Readiness on Today and adjusting on; 8 h', () {
    const prefs = AppPrefs();
    expect(prefs.wellness.scores, isTrue);
    expect(prefs.wellness.readinessOnToday, isTrue);
    expect(prefs.wellness.readinessAdjusts, isTrue);
    expect(prefs.wellness.sleepGoalMinutes, 480);
  });

  test('stored under their own keys and read back', () {
    final prefs = AppPrefs.fromMap(const {
      WellnessPrefs.keyScores: false,
      WellnessPrefs.keyReadinessOnToday: false,
      WellnessPrefs.keyReadinessAdjusts: false,
      WellnessPrefs.keySleepGoalMinutes: 450,
    });
    final map = prefs.toMap();
    expect(map['wellnessScores'], isFalse);
    expect(map['readinessOnToday'], isFalse);
    expect(map['readinessAdjusts'], isFalse);
    expect(map['sleepGoalMinutes'], 450);
    final read = AppPrefs.fromMap(map).wellness;
    expect(read.scores, isFalse);
    expect(read.readinessOnToday, isFalse);
    expect(read.readinessAdjusts, isFalse);
    expect(read.sleepGoalMinutes, 450);
  });

  test(
    'Wellness itself is off until turned on; the cards of slice 2 are on',
    () {
      const prefs = WellnessPrefs();
      expect(prefs.enabled, isFalse);
      expect(prefs.sorenessOnToday, isTrue);
      expect(prefs.trainingLoadShown, isTrue);
      expect(prefs.muscleRecoveryShown, isTrue);
      expect(prefs.biomarkersShown, isTrue);
      expect(prefs.sleepShown, isTrue);
      expect(prefs.energyShown, isTrue);
      expect(prefs.biologicalAgeShown, isTrue);
    },
  );

  test('the switch and the card switches are stored and read back', () {
    final map = const AppPrefs().withChanges(const {
      'wellnessEnabled': true,
      'sorenessOnToday': false,
      'trainingLoadShown': false,
      'muscleRecoveryShown': false,
      'biomarkersShown': false,
      'sleepShown': false,
      'energyShown': false,
      'biologicalAgeShown': false,
    }).toMap();
    final read = AppPrefs.fromMap(map).wellness;
    expect(read.enabled, isTrue);
    expect(read.sorenessOnToday, isFalse);
    expect(read.trainingLoadShown, isFalse);
    expect(read.muscleRecoveryShown, isFalse);
    expect(read.biomarkersShown, isFalse);
    expect(read.sleepShown, isFalse);
    expect(read.energyShown, isFalse);
    expect(read.biologicalAgeShown, isFalse);
  });

  test('a sleep goal out of range or of the wrong type keeps 8 h', () {
    for (final stored in <Object?>[300, 720, '480', 7.5, null]) {
      final prefs = AppPrefs.fromMap({
        WellnessPrefs.keySleepGoalMinutes: stored,
      });
      expect(prefs.wellness.sleepGoalMinutes, 480, reason: '$stored');
    }
  });

  test('one change leaves the others alone', () {
    final prefs = const AppPrefs().withChanges({
      WellnessPrefs.keyScores: false,
    });
    expect(prefs.wellness.scores, isFalse);
    expect(prefs.wellness.readinessOnToday, isTrue);
    expect(prefs.timerEnabled, isTrue);
  });
}
