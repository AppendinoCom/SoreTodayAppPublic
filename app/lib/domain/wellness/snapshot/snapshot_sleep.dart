import '../sleep_day.dart';
import '../sleep_rules.dart';
import 'snapshot_inputs.dart';

/// What the Sleep page says of [sleep]: the night's parts with their
/// points, what it was measured against, the bank and tonight's need.
/// Clock times are minutes after midnight where the phone was.
Map<String, Object?> sleepDetails(SleepDay sleep) {
  final night = sleep.night;
  return {
    if (night != null) ...{
      'logged': ?(night is LoggedNight ? true : null),
      'asleep': night.asleepMinutes,
      'needed': brief(sleep.needed.exact),
      'band': ?sleep.band?.name,
      'bedtime': night.bedtimeMinute,
      'wake': night.wakeMinute,
      'usualBedtime': ?sleep.usualBedtime,
      ..._parts(sleep, night),
    },
    'bank': sleep.bank.balance.round(),
    'bankNights': _bankNights(sleep.bank),
    'tonight': _needed(sleep.tonight),
  };
}

/// The nights the bank is made of, newest first: the minutes over the goal
/// or below it, absent without data, and how much the night counts.
List<Map<String, Object?>> _bankNights(SleepBank bank) => [
  for (final (i, night) in bank.nights.indexed)
    {'minutes': ?night?.round(), 'weight': SleepRules.bankWeights[i]},
];

Map<String, Object?> _parts(SleepDay sleep, SleepNight night) {
  if (sleep.measured case final score?) {
    return {
      'parts': [
        for (final part in score.parts)
          _part(part.part.name, part.points, part.weight),
      ],
      if (score.missing.isNotEmpty)
        'missing': [
          for (final MapEntry(key: part, value: why) in score.missing.entries)
            {'part': part.name, 'why': why.name},
        ],
      'deepTarget': brief(sleep.deepTarget),
      'remTarget': brief(sleep.remTarget),
    };
  }
  if (sleep.logged case final score?) {
    return {
      'parts': [
        _part(
          'timeAsleep',
          100 * score.time,
          100 * SleepRules.loggedTimeWeight,
        ),
        _part(
          'quality',
          100 * score.quality,
          100 * SleepRules.loggedQualityWeight,
        ),
        _part(
          'bedtime',
          100 * score.bedtime,
          100 * SleepRules.loggedBedtimeWeight,
        ),
      ],
    };
  }
  return const {};
}

Map<String, Object?> _part(String part, double points, double weight) => {
  'part': part,
  'points': brief(points),
  'weight': brief(weight),
};

/// Sleep needed and the three things it is made of, minutes.
Map<String, Object?> _needed(SleepNeeded needed) => {
  'needed': needed.minutes,
  'goal': needed.goal,
  'training': brief(needed.strainExtra),
  'trainingPoints': brief(needed.loadPoints),
  'payback': brief(needed.debtExtra),
  'debt': brief(needed.debt),
};
