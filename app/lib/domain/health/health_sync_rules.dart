import '../cardio/cardio_modality.dart';
import '../model/workout.dart';
import '../week_plan/calendar_day.dart';
import 'health_store.dart';

/// Words in an exercise's name that say which cardio it is, checked in
/// this order.
const _cardioWords = <(HealthWorkoutType, List<String>)>[
  (HealthWorkoutType.rowing, ['row', 'erg']),
  (HealthWorkoutType.cycling, ['bike', 'cycl', 'spin']),
  (HealthWorkoutType.elliptical, ['elliptical', 'cross trainer']),
  (HealthWorkoutType.stairs, ['stair', 'step mill', 'stepmill']),
  (HealthWorkoutType.swimming, ['swim']),
  (HealthWorkoutType.hiking, ['hike', 'hiking']),
  (HealthWorkoutType.walking, ['walk', 'incline']),
  (HealthWorkoutType.running, ['run', 'jog', 'sprint', 'treadmill']),
];

/// Words in the name of another activity that say which sport it is.
const _sportWords = <(HealthWorkoutType, List<String>)>[
  (HealthWorkoutType.soccer, ['football', 'soccer', 'futsal']),
  (HealthWorkoutType.tennis, ['tennis']),
  (HealthWorkoutType.yoga, ['yoga']),
  (HealthWorkoutType.skiing, ['ski', 'snowboard']),
];

/// The sport another activity called [name] is filed as: by words in
/// its name (`Sunday football`), else [HealthWorkoutType.other].
HealthWorkoutType sportTypeOfName(String? name) {
  final lower = name?.toLowerCase() ?? '';
  for (final (type, words) in _sportWords) {
    if (words.any(lower.contains)) return type;
  }
  return HealthWorkoutType.other;
}

/// How a session of [modality] is filed in the health store. A ski erg and
/// a jump rope have no kind of their own there; another activity is filed
/// by its [name] (`sportTypeOfName`).
HealthWorkoutType healthTypeOfModality(
  CardioModality modality, {
  String? name,
}) => switch (modality) {
  CardioModality.outdoorRun ||
  CardioModality.treadmill => HealthWorkoutType.running,
  CardioModality.walk => HealthWorkoutType.walking,
  CardioModality.rowing => HealthWorkoutType.rowing,
  CardioModality.bike => HealthWorkoutType.cycling,
  CardioModality.airBike => HealthWorkoutType.hiit,
  CardioModality.elliptical => HealthWorkoutType.elliptical,
  CardioModality.stairClimber => HealthWorkoutType.stairs,
  CardioModality.skiErg ||
  CardioModality.jumpRope => HealthWorkoutType.mixedCardio,
  CardioModality.swim => HealthWorkoutType.swimming,
  CardioModality.outdoorCycle => HealthWorkoutType.cycling,
  CardioModality.hike => HealthWorkoutType.hiking,
  CardioModality.other => sportTypeOfName(name),
};

/// The kind of cardio an exercise of [name] is; `null` for none known.
HealthWorkoutType? cardioTypeOfName(String name) {
  final lower = name.toLowerCase();
  for (final (type, words) in _cardioWords) {
    if (words.any(lower.contains)) return type;
  }
  return null;
}

/// How [workout] is filed in the health store. Any lifting makes it a
/// strength workout; a workout of cardio only takes the kind of its cardio
/// ([cardioIds] are the exercises done as cardio, [names] the exercises'
/// names), mixed cardio when the kinds differ or are unknown. An exercise
/// whose cardio [modalities] are known is filed by its modality, not by
/// words in its name; another activity by the workout's name.
HealthWorkoutType healthTypeOf(
  Workout workout, {
  required Set<String> cardioIds,
  required Map<String, String> names,
  Map<String, CardioModality> modalities = const {},
}) {
  final done = [
    for (final exercise in workout.exercises)
      if (!exercise.isSkipped && exercise.sets.isNotEmpty) exercise,
  ];
  if (done.isEmpty) return HealthWorkoutType.strength;
  if (done.any((exercise) => !cardioIds.contains(exercise.exerciseId))) {
    return HealthWorkoutType.strength;
  }
  final kinds = {
    for (final exercise in done)
      if (modalities[exercise.exerciseId] case final modality?)
        healthTypeOfModality(modality, name: workout.name)
      else
        cardioTypeOfName(names[exercise.exerciseId] ?? exercise.exerciseId),
  };
  return kinds.length == 1 && kinds.first != null
      ? kinds.first!
      : HealthWorkoutType.mixedCardio;
}

/// The mean resting heart rate of each day.
Map<CalendarDay, double> restingHeartRateByDay(
  Iterable<RestingHeartRate> samples,
) {
  final sums = <CalendarDay, (double, int)>{};
  for (final sample in samples) {
    final day = CalendarDay.of(sample.at);
    final (sum, count) = sums[day] ?? (0.0, 0);
    sums[day] = (sum + sample.beatsPerMinute, count + 1);
  }
  return {
    for (final MapEntry(:key, :value) in sums.entries) key: value.$1 / value.$2,
  };
}

/// The sleep of each night, filed under the day it ended. Overlapping
/// spans (a watch and a phone, or stages inside a session) count once.
Map<CalendarDay, Duration> sleepByNight(Iterable<SleepSpan> spans) {
  final ordered = [
    for (final span in spans)
      if (span.end.isAfter(span.start)) span,
  ]..sort((a, b) => a.start.compareTo(b.start));
  final merged = <SleepSpan>[];
  for (final span in ordered) {
    final last = merged.lastOrNull;
    if (last != null && !span.start.isAfter(last.end)) {
      if (span.end.isAfter(last.end)) {
        merged[merged.length - 1] = SleepSpan(last.start, span.end);
      }
    } else {
      merged.add(span);
    }
  }
  final nights = <CalendarDay, Duration>{};
  for (final span in merged) {
    final day = _nightOf(span.end);
    nights[day] =
        (nights[day] ?? Duration.zero) + span.end.difference(span.start);
  }
  return nights;
}

/// Sleep that ends after 18:00 counts toward the next morning.
CalendarDay _nightOf(DateTime end) {
  final day = CalendarDay.of(end);
  return end.toLocal().hour >= 18 ? day.addDays(1) : day;
}
