import '../gym/gym_for_today.dart';
import 'app_focus.dart';
import 'app_language.dart';
import 'distance_unit.dart';
import 'effort_scale.dart';
import 'weight_step.dart';
import 'weight_unit.dart';
import 'wellness_prefs.dart';

export 'app_focus.dart';
export 'app_language.dart';
export 'distance_unit.dart';
export 'effort_scale.dart';
export 'weight_step.dart';
export 'wellness_prefs.dart';

enum AppThemeMode { system, light, dark }

/// How the rest timer shows: a card at the bottom, a small circle, or a
/// card that shrinks to the circle after a while.
enum TimerStyle { normal, mini, automatic }

/// When the rest timer beeps.
enum TimerBeep { off, end, last5, last10 }

/// The bars and plates a lifter has, in kilograms.
class PlatesConfig {
  const PlatesConfig({
    this.barWeight = 20,
    this.dumbbellHandleWeight = 2.5,
    this.otherBarWeight = 15,
    this.plates = const [25, 20, 15, 10, 5, 2.5, 1.25],
  });

  /// Reads a stored config. A weight that is missing or makes no sense
  /// keeps its default, and so does a plate list with nothing usable in it.
  factory PlatesConfig.fromJson(Map<String, Object?> json) {
    const defaults = PlatesConfig();
    final plates = json['plates'];
    return PlatesConfig(
      barWeight: _weight(json['bar']) ?? defaults.barWeight,
      dumbbellHandleWeight:
          _weight(json['dumbbell']) ?? defaults.dumbbellHandleWeight,
      otherBarWeight: _weight(json['otherBar']) ?? defaults.otherBarWeight,
      plates: plates is List<Object?> && tidyPlates(plates).isNotEmpty
          ? tidyPlates(plates)
          : defaults.plates,
    );
  }

  final num barWeight;

  /// The empty handle of one loadable dumbbell.
  final num dumbbellHandleWeight;

  /// A second bar the lifter loads, such as an EZ bar.
  final num otherBarWeight;

  /// One plate of each size the lifter has, heaviest first.
  final List<num> plates;

  PlatesConfig copyWith({
    num? barWeight,
    num? dumbbellHandleWeight,
    num? otherBarWeight,
    List<num>? plates,
  }) => PlatesConfig(
    barWeight: barWeight ?? this.barWeight,
    dumbbellHandleWeight: dumbbellHandleWeight ?? this.dumbbellHandleWeight,
    otherBarWeight: otherBarWeight ?? this.otherBarWeight,
    plates: plates ?? this.plates,
  );

  bool hasPlate(num kilograms) => plates.any((p) => _same(p, kilograms));

  /// With a plate of [kilograms] added in its place among the others.
  PlatesConfig withPlate(num kilograms) =>
      copyWith(plates: tidyPlates([...plates, kilograms]));

  /// Without the plate of [kilograms]; the last plate cannot be taken away.
  PlatesConfig withoutPlate(num kilograms) {
    final rest = [
      for (final plate in plates)
        if (!_same(plate, kilograms)) plate,
    ];
    return rest.isEmpty ? this : copyWith(plates: rest);
  }

  Map<String, Object?> toJson() => {
    'bar': barWeight,
    'dumbbell': dumbbellHandleWeight,
    'otherBar': otherBarWeight,
    'plates': plates,
  };

  /// The usable plates of [values]: real weights above zero, each size
  /// once, heaviest first.
  static List<num> tidyPlates(Iterable<Object?> values) {
    final plates = <num>[];
    for (final value in values) {
      if (value is! num || !value.isFinite || value <= 0) continue;
      if (!plates.any((plate) => _same(plate, value))) plates.add(value);
    }
    return plates..sort((a, b) => b.compareTo(a));
  }

  static num? _weight(Object? value) =>
      value is num && value.isFinite && value >= 0 ? value : null;

  /// Two weights a lifter could not tell apart (a gram).
  static bool _same(num a, num b) => (a - b).abs() < 0.001;
}

/// Where the heart rate comes from (docs/WATCH_APP.md §4): a strap paired
/// to the phone first, else the Apple Watch ([automatic]); one of them
/// only; or none.
enum HeartRateSource { automatic, watch, strap, none }

/// Which device [HeartRateSource.automatic] takes the heart rate from
/// first when both send it; the other stands in while it does not.
enum HeartRatePrimary { strap, watch }

/// Everything the lifter can set about how the app behaves. Each field is
/// stored under its own key, so a new setting never disturbs the others.
class AppPrefs {
  const AppPrefs({
    this.weightUnit = WeightUnit.kg,
    this.weightStep = SuggestedWeightStep.usual,
    this.themeMode = AppThemeMode.system,
    this.language,
    this.timerEnabled = true,
    this.timerStyle = TimerStyle.automatic,
    this.timerBeep = TimerBeep.last10,
    this.timerVibration = true,
    this.timerLowersAudio = false,
    this.allowExtraSets = false,
    this.showProgressTips = true,
    this.showPlatesCalculator = true,
    this.showSchedule = true,
    this.plates = const PlatesConfig(),
    this.activeGymId,
    this.bodyWeightGoal,
    this.workoutReminder = false,
    this.reminderMinutes = 18 * 60,
    this.keepScreenAwake = true,
    this.distanceUnitChoice,
    this.effortScale = EffortScale.rir,
    this.trackEffort = true,
    this.gymForToday,
    this.todayMode,
    this.heartZones,
    this.maxHeartRate,
    this.birthYear,
    this.zoneAlerts = true,
    this.heartRateSource = HeartRateSource.automatic,
    this.heartRatePrimary = HeartRatePrimary.strap,
    this.phaseHaptics = true,
    this.phaseCues = true,
    this.strapId,
    this.strapName,
    this.wellness = const WellnessPrefs(),
  });

  /// Reads stored settings; anything missing or unknown keeps its default.
  factory AppPrefs.fromMap(Map<String, Object?> map) {
    const defaults = AppPrefs();
    final plates = map[keyPlates];
    return AppPrefs(
      weightUnit:
          _named(WeightUnit.values, map[keyWeightUnit]) ?? defaults.weightUnit,
      weightStep:
          _named(SuggestedWeightStep.values, map[keyWeightStep]) ??
          defaults.weightStep,
      themeMode:
          _named(AppThemeMode.values, map[keyThemeMode]) ?? defaults.themeMode,
      language: AppLanguage.ofCode(map[keyLanguage]),
      timerEnabled: map[keyTimerEnabled] as bool? ?? defaults.timerEnabled,
      timerStyle:
          _named(TimerStyle.values, map[keyTimerStyle]) ?? defaults.timerStyle,
      timerBeep:
          _named(TimerBeep.values, map[keyTimerBeep]) ?? defaults.timerBeep,
      timerVibration:
          map[keyTimerVibration] as bool? ?? defaults.timerVibration,
      timerLowersAudio:
          map[keyTimerLowersAudio] as bool? ?? defaults.timerLowersAudio,
      allowExtraSets:
          map[keyAllowExtraSets] as bool? ?? defaults.allowExtraSets,
      showProgressTips:
          map[keyShowProgressTips] as bool? ?? defaults.showProgressTips,
      showPlatesCalculator:
          map[keyShowPlatesCalculator] as bool? ??
          defaults.showPlatesCalculator,
      showSchedule: map[keyShowSchedule] as bool? ?? defaults.showSchedule,
      plates: plates is Map<String, Object?>
          ? PlatesConfig.fromJson(plates)
          : defaults.plates,
      activeGymId: map[keyActiveGym] as String?,
      bodyWeightGoal: switch (map[keyBodyWeightGoal]) {
        final num goal when goal.isFinite && goal > 0 => goal.toDouble(),
        _ => null,
      },
      workoutReminder:
          map[keyWorkoutReminder] as bool? ?? defaults.workoutReminder,
      reminderMinutes: switch (map[keyReminderMinutes]) {
        final int minutes when minutes >= 0 && minutes < 24 * 60 => minutes,
        _ => defaults.reminderMinutes,
      },
      keepScreenAwake:
          map[keyKeepScreenAwake] as bool? ?? defaults.keepScreenAwake,
      distanceUnitChoice: _named(DistanceUnit.values, map[keyDistanceUnit]),
      effortScale:
          _named(EffortScale.values, map[keyEffortScale]) ??
          defaults.effortScale,
      trackEffort: map[keyTrackEffort] as bool? ?? defaults.trackEffort,
      gymForToday: GymForToday.fromJson(map[keyGymForToday]),
      todayMode: map[keyTodayMode] as String?,
      heartZones: map[keyHeartZones] as String?,
      maxHeartRate: switch (map[keyMaxHeartRate]) {
        final int bpm when bpm >= 100 && bpm <= 240 => bpm,
        _ => null,
      },
      birthYear: switch (map[keyBirthYear]) {
        final int year when year >= 1900 && year <= 2100 => year,
        _ => null,
      },
      zoneAlerts: map[keyZoneAlerts] as bool? ?? defaults.zoneAlerts,
      heartRateSource:
          _named(HeartRateSource.values, map[keyHeartRateSource]) ??
          defaults.heartRateSource,
      heartRatePrimary:
          _named(HeartRatePrimary.values, map[keyHeartRatePrimary]) ??
          defaults.heartRatePrimary,
      phaseHaptics: map[keyPhaseHaptics] as bool? ?? defaults.phaseHaptics,
      phaseCues: map[keyPhaseCues] as bool? ?? defaults.phaseCues,
      strapId: map[keyStrapId] as String?,
      strapName: map[keyStrapName] as String?,
      wellness: WellnessPrefs.fromMap(map),
    );
  }

  static const keyWeightUnit = 'weightUnit';
  static const keyWeightStep = 'suggestedWeightStep';
  static const keyThemeMode = 'themeMode';
  static const keyLanguage = 'language';
  static const keyTimerEnabled = 'timerEnabled';
  static const keyTimerStyle = 'timerStyle';
  static const keyTimerBeep = 'timerBeep';
  static const keyTimerVibration = 'timerVibration';
  static const keyTimerLowersAudio = 'timerLowersAudio';
  static const keyAllowExtraSets = 'allowExtraSets';
  static const keyShowProgressTips = 'showProgressTips';
  static const keyShowPlatesCalculator = 'showPlatesCalculator';
  static const keyShowSchedule = 'showSchedule';
  static const keyPlates = 'plates';
  static const keyActiveGym = 'activeGym';
  static const keyBodyWeightGoal = 'bodyWeightGoal';
  static const keyWorkoutReminder = 'workoutReminder';
  static const keyReminderMinutes = 'reminderMinutes';
  static const keyKeepScreenAwake = 'keepScreenAwake';
  static const keyDistanceUnit = 'distanceUnit';
  static const keyEffortScale = 'effortScale';
  static const keyTrackEffort = 'trackEffort';
  static const keyGymForToday = 'gymForToday';
  static const keyTodayMode = 'todayMode';
  static const keyHeartZones = 'heartZones';
  static const keyMaxHeartRate = 'maxHeartRate';
  static const keyBirthYear = 'birthYear';
  static const keyZoneAlerts = 'zoneAlerts';
  static const keyHeartRateSource = 'heartRateSource';
  static const keyHeartRatePrimary = 'heartRatePrimary';
  static const keyPhaseHaptics = 'phaseHaptics';
  static const keyPhaseCues = 'phaseCues';
  static const keyStrapId = 'strapId';
  static const keyStrapName = 'strapName';

  final WeightUnit weightUnit;

  /// How finely suggested weights go; see [SuggestedWeightStep].
  final SuggestedWeightStep weightStep;
  final AppThemeMode themeMode;

  /// The language the lifter picked; `null` follows the phone.
  final AppLanguage? language;

  final bool timerEnabled;
  final TimerStyle timerStyle;
  final TimerBeep timerBeep;
  final bool timerVibration;

  /// Lowers other apps' audio (music, a podcast) while a timer sound
  /// plays. Off, the sound simply plays over it.
  final bool timerLowersAudio;

  /// Lets the lifter add working sets beyond the plan during a workout.
  final bool allowExtraSets;
  final bool showProgressTips;
  final bool showPlatesCalculator;

  /// Shows the program's weekly schedule next to a week's days.
  final bool showSchedule;
  final PlatesConfig plates;

  /// The gym the lifter trains at now; `null` when they have none, and
  /// then no exercise is ruled out by its equipment.
  final String? activeGymId;

  /// The body weight the lifter works toward, in kilograms; `null` for none.
  final double? bodyWeightGoal;

  /// Reminds on days with a workout planned that has not been started.
  final bool workoutReminder;

  /// When the reminder goes off: minutes after midnight, local time.
  final int reminderMinutes;

  /// Keeps the screen on while a workout screen is open.
  final bool keepScreenAwake;

  /// The distance unit the lifter picked; `null` follows [weightUnit].
  final DistanceUnit? distanceUnitChoice;

  /// The unit distances are shown and typed in.
  DistanceUnit get distanceUnit =>
      distanceUnitChoice ?? DistanceUnit.defaultFor(weightUnit);

  /// Whether effort is read and typed as RIR or as RPE; stored as RIR.
  final EffortScale effortScale;

  /// Whether effort (RIR or RPE) is tracked at all: asked for on working
  /// sets, shown as a target and put into generated plans. A program or
  /// routine may decide otherwise for itself (`EffortTracking`). Turned
  /// off, effort already logged stays in the log, unshown.
  final bool trackEffort;

  /// Where the lifter trains on one day only; see [GymForToday].
  final GymForToday? gymForToday;

  /// The way of training Today showed last (program, routine, smart);
  /// `null` until the lifter picks one.
  final String? todayMode;

  /// The lifter's own zone boundaries (`HeartZones.parse`); `null` for
  /// automatic zones.
  final String? heartZones;

  /// The lifter's maximum heart rate; `null` to estimate it from [birthYear].
  final int? maxHeartRate;
  final int? birthYear;

  /// Whether the watch warns when out of a segment's target zone (W12·a).
  final bool zoneAlerts;

  /// Where the heart rate comes from during a workout (P3).
  final HeartRateSource heartRateSource;

  /// The device [HeartRateSource.automatic] prefers when both send.
  final HeartRatePrimary heartRatePrimary;

  /// Whether a cardio session's change of phase vibrates the phone and
  /// the watch.
  final bool phaseHaptics;

  /// Whether a change of phase shows on the screens (the countdown and
  /// the full-screen banner) and sounds through the timer's audio.
  final bool phaseCues;

  /// The Bluetooth strap paired to the phone, reconnected by itself.
  final String? strapId;
  final String? strapName;

  /// Sleep, Readiness and the sleep goal (`WellnessPrefs.key…`), and the
  /// app focus.
  final WellnessPrefs wellness;

  /// What the app is for: Workouts or Wellness (`AppFocus.key`).
  AppFocus get focus => wellness.focus;

  /// Whether Wellness is on in effect; see [WellnessPrefs.active].
  bool get wellnessActive => wellness.active;

  /// Every setting by its storage key; `null` means "not set".
  Map<String, Object?> toMap() => {
    keyWeightUnit: weightUnit.name,
    keyWeightStep: weightStep.name,
    keyThemeMode: themeMode.name,
    keyLanguage: language?.code,
    keyTimerEnabled: timerEnabled,
    keyTimerStyle: timerStyle.name,
    keyTimerBeep: timerBeep.name,
    keyTimerVibration: timerVibration,
    keyTimerLowersAudio: timerLowersAudio,
    keyAllowExtraSets: allowExtraSets,
    keyShowProgressTips: showProgressTips,
    keyShowPlatesCalculator: showPlatesCalculator,
    keyShowSchedule: showSchedule,
    keyPlates: plates.toJson(),
    keyActiveGym: activeGymId,
    keyBodyWeightGoal: bodyWeightGoal,
    keyWorkoutReminder: workoutReminder,
    keyReminderMinutes: reminderMinutes,
    keyKeepScreenAwake: keepScreenAwake,
    keyDistanceUnit: distanceUnitChoice?.name,
    keyEffortScale: effortScale.name,
    keyTrackEffort: trackEffort,
    keyGymForToday: gymForToday?.toJson(),
    keyTodayMode: todayMode,
    keyHeartZones: heartZones,
    keyMaxHeartRate: maxHeartRate,
    keyBirthYear: birthYear,
    keyZoneAlerts: zoneAlerts,
    keyHeartRateSource: heartRateSource.name,
    keyHeartRatePrimary: heartRatePrimary.name,
    keyPhaseHaptics: phaseHaptics,
    keyPhaseCues: phaseCues,
    keyStrapId: strapId,
    keyStrapName: strapName,
    ...wellness.toMap(),
  };

  /// A copy with the settings in [changes] (by storage key) replaced.
  AppPrefs withChanges(Map<String, Object?> changes) =>
      AppPrefs.fromMap({...toMap(), ...changes});

  static T? _named<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
