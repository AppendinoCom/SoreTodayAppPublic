import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';

void main() {
  test('nothing stored gives the defaults', () {
    final prefs = AppPrefs.fromMap(const {});
    expect(prefs.weightUnit, WeightUnit.kg);
    expect(prefs.themeMode, AppThemeMode.system);
    expect(prefs.timerEnabled, isTrue);
    expect(prefs.timerStyle, TimerStyle.automatic);
    expect(prefs.timerBeep, TimerBeep.last10);
    expect(prefs.timerVibration, isTrue);
    expect(prefs.timerLowersAudio, isFalse);
    expect(prefs.allowExtraSets, isFalse);
    expect(prefs.showProgressTips, isTrue);
    expect(prefs.showPlatesCalculator, isTrue);
    expect(prefs.showSchedule, isTrue);
    expect(prefs.bodyWeightGoal, isNull);
    expect(prefs.workoutReminder, isFalse);
    expect(prefs.reminderMinutes, 18 * 60);
    expect(prefs.keepScreenAwake, isTrue);
    expect(prefs.plates.barWeight, 20);
    expect(prefs.plates.dumbbellHandleWeight, 2.5);
    expect(prefs.plates.otherBarWeight, 15);
    expect(prefs.plates.plates, [25, 20, 15, 10, 5, 2.5, 1.25]);
  });

  test('every setting has its own key and comes back as it was set', () {
    final prefs = const AppPrefs().withChanges({
      AppPrefs.keyWeightUnit: 'lb',
      AppPrefs.keyWeightStep: 'whole',
      AppPrefs.keyThemeMode: 'dark',
      AppPrefs.keyLanguage: 'sk',
      AppPrefs.keyTimerEnabled: false,
      AppPrefs.keyTimerStyle: 'mini',
      AppPrefs.keyTimerBeep: 'off',
      AppPrefs.keyTimerVibration: false,
      AppPrefs.keyTimerLowersAudio: true,
      AppPrefs.keyAllowExtraSets: true,
      AppPrefs.keyShowProgressTips: false,
      AppPrefs.keyShowPlatesCalculator: false,
      AppPrefs.keyShowSchedule: false,
      AppPrefs.keyActiveGym: 'home',
      AppPrefs.keyBodyWeightGoal: 78.5,
      AppPrefs.keyWorkoutReminder: true,
      AppPrefs.keyReminderMinutes: 7 * 60 + 30,
      AppPrefs.keyKeepScreenAwake: false,
      AppPrefs.keyDistanceUnit: 'km',
      AppPrefs.keyEffortScale: 'rpe',
      AppPrefs.keyTrackEffort: false,
      AppPrefs.keyGymForToday: {'day': '2026-12-08', 'travel': 'hotel'},
      AppPrefs.keyTodayMode: 'smart',
      AppPrefs.keyHeartZones: '120,140,155,170',
      AppPrefs.keyMaxHeartRate: 188,
      AppPrefs.keyBirthYear: 1990,
      AppPrefs.keyZoneAlerts: false,
      AppPrefs.keyHeartRateSource: 'strap',
      AppPrefs.keyHeartRatePrimary: 'watch',
      AppPrefs.keyPhaseHaptics: false,
      AppPrefs.keyPhaseCues: false,
      AppPrefs.keyStrapId: 'AA-BB',
      AppPrefs.keyStrapName: 'Polar H10',
    });
    expect(prefs.toMap().keys.toSet(), hasLength(57));
    final read = AppPrefs.fromMap(prefs.toMap());
    expect(read.weightUnit, WeightUnit.lb);
    expect(read.weightStep, SuggestedWeightStep.whole);
    expect(read.distanceUnit, DistanceUnit.km);
    expect(read.effortScale, EffortScale.rpe);
    expect(read.trackEffort, isFalse);
    expect(read.themeMode, AppThemeMode.dark);
    expect(read.language, AppLanguage.sk);
    expect(read.timerEnabled, isFalse);
    expect(read.timerStyle, TimerStyle.mini);
    expect(read.timerBeep, TimerBeep.off);
    expect(read.timerVibration, isFalse);
    expect(read.timerLowersAudio, isTrue);
    expect(read.allowExtraSets, isTrue);
    expect(read.showProgressTips, isFalse);
    expect(read.showPlatesCalculator, isFalse);
    expect(read.showSchedule, isFalse);
    expect(read.activeGymId, 'home');
    expect(read.bodyWeightGoal, 78.5);
    expect(read.workoutReminder, isTrue);
    expect(read.reminderMinutes, 7 * 60 + 30);
    expect(read.keepScreenAwake, isFalse);
    expect(read.gymForToday?.travel, GymPreset.hotel);
    expect(read.todayMode, 'smart');
    expect(read.heartZones, '120,140,155,170');
    expect(read.maxHeartRate, 188);
    expect(read.birthYear, 1990);
    expect(read.zoneAlerts, isFalse);
    expect(read.heartRateSource, HeartRateSource.strap);
    expect(read.heartRatePrimary, HeartRatePrimary.watch);
    expect(read.phaseHaptics, isFalse);
    expect(read.phaseCues, isFalse);
    expect(read.strapId, 'AA-BB');
    expect(read.strapName, 'Polar H10');

    // Training nowhere in particular forgets the gym.
    expect(
      prefs.withChanges({AppPrefs.keyActiveGym: null}).activeGymId,
      isNull,
    );
  });

  group('plates', () {
    test('a stored config without plates keeps the default set', () {
      final plates = PlatesConfig.fromJson(const {'bar': 15});
      expect(plates.barWeight, 15);
      expect(plates.plates, const PlatesConfig().plates);
      expect(
        PlatesConfig.fromJson(const {'plates': <Object?>[]}).plates,
        const PlatesConfig().plates,
      );
    });

    test('plates come back usable, each once, heaviest first', () {
      final plates = PlatesConfig.fromJson(const {
        'bar': -5,
        'dumbbell': 'heavy',
        'plates': [5, 20, null, 0, 5.0, 'ten', -2.5, 1.25],
      });
      expect(plates.barWeight, 20);
      expect(plates.dumbbellHandleWeight, 2.5);
      expect(plates.plates, [20, 5, 1.25]);
    });

    test('a plate is added in its place and never twice', () {
      const plates = PlatesConfig(plates: [20, 10, 5]);
      expect(plates.withPlate(15).plates, [20, 15, 10, 5]);
      expect(plates.withPlate(10).plates, [20, 10, 5]);
      expect(plates.hasPlate(10.0004), isTrue);
      expect(plates.hasPlate(2.5), isFalse);
    });

    test('a plate is taken away, but not the last one', () {
      const plates = PlatesConfig(plates: [20, 10]);
      expect(plates.withoutPlate(20).plates, [10]);
      expect(plates.withoutPlate(20).withoutPlate(10).plates, [10]);
      expect(plates.withoutPlate(7).plates, [20, 10]);
    });

    test('a bar typed in pounds is kept in kilograms and shown as typed', () {
      final plates = const PlatesConfig().copyWith(
        barWeight: WeightUnit.lb.toKg(45),
      );
      final read = PlatesConfig.fromJson(plates.toJson());
      expect(read.barWeight, closeTo(20.41, 0.01));
      expect(WeightUnit.lb.fromKg(read.barWeight), 45);
      expect(read.otherBarWeight, 15);
    });
  });

  test('survives a round trip and ignores values it does not know', () {
    final prefs = const AppPrefs().withChanges({
      AppPrefs.keyWeightUnit: 'lb',
      AppPrefs.keyTimerBeep: 'end',
      AppPrefs.keyThemeMode: 'sepia',
      AppPrefs.keyPlates: const PlatesConfig(plates: [20, 10]).toJson(),
    });
    final read = AppPrefs.fromMap(prefs.toMap());
    expect(read.weightUnit, WeightUnit.lb);
    expect(read.timerBeep, TimerBeep.end);
    expect(read.themeMode, AppThemeMode.system);
    expect(read.plates.plates, [20, 10]);
    expect(read.plates.barWeight, 20);
  });

  test('pounds are shown to one decimal and stored as kilograms', () {
    expect(WeightUnit.lb.fromKg(100), 220.5);
    expect(WeightUnit.lb.toKg(220.462), closeTo(100, 0.001));
    expect(WeightUnit.kg.fromKg(62.5), 62.5);
    expect(WeightUnit.kg.toKg(62.5), 62.5);
  });

  test('the distance unit follows the weight unit until one is picked', () {
    expect(const AppPrefs().distanceUnit, DistanceUnit.km);
    final pounds = const AppPrefs().withChanges({AppPrefs.keyWeightUnit: 'lb'});
    expect(pounds.distanceUnit, DistanceUnit.mi);
    expect(pounds.toMap()[AppPrefs.keyDistanceUnit], isNull);
    final picked = pounds.withChanges({AppPrefs.keyDistanceUnit: 'km'});
    expect(picked.distanceUnit, DistanceUnit.km);
    expect(const AppPrefs().effortScale, EffortScale.rir);
    // Effort is tracked until the lifter turns it off.
    expect(const AppPrefs().trackEffort, isTrue);
  });
}
