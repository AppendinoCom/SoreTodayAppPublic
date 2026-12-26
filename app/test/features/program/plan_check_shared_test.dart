import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/analysis/plan_analysis.dart';
import 'package:soretoday/domain/library/movement.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/week_plan/week_plan.dart';
import 'package:soretoday/features/program/analysis/analysis_subject.dart';
import 'package:soretoday/features/program/analysis/analysis_text.dart';
import 'package:soretoday/features/program/analysis/finding_text.dart';
import 'package:soretoday/l10n/generated/app_localizations_en.dart';

import '../../support/shared_answers.dart';

/// Plans with everything the check finds in them, in its words
/// (`fixtures/plan-check.json`), which the API's check is held to as well:
/// the app is the reference.
typedef Json = Map<String, Object?>;

Json _json(Object? value) => (value! as Map).cast<String, Object?>();
List<Json> _list(Json from, String key) => [
  for (final entry in from[key]! as List) _json(entry),
];

final Json _fixture = _json(
  jsonDecode(File('../fixtures/plan-check.json').readAsStringSync()),
);

final _exercises = {
  for (final json in _list(_fixture, 'exercises'))
    json['id']! as String: Exercise.fromJson(json),
};

final _routines = {
  for (final json in _list(_fixture, 'routines')) json['id']! as String: json,
};

Routine _routine(String id) => Routine.fromJson(_routines[id]!);

AnalysisSettings _settings(Json json) => AnalysisSettings(
  goal: TrainingGoal.values.byName(json['goal']! as String),
  level: ExperienceLevel.values.byName(json['level']! as String),
  sessionMinutes: json['sessionMinutes'] as int?,
  tracksEffort: json['tracksEffort'] as bool? ?? true,
);

AnalysisSubject _subject(Json json) {
  if (json['program'] case final Object program) {
    final document = _json(program);
    final days = (document['days']! as List).cast<String>();
    return ProgramSubject(
      Program.fromJson({
        ...document,
        'days': [for (final id in days) _routines[id]],
      }),
    );
  }
  if (json['week'] case final Object week) {
    final plan = WeekPlan.fromJson(_json(week));
    return WeekPlanSubject(plan, {
      for (final id in plan.routineByWeekday.values) id: _routine(id),
    });
  }
  return RoutineSubject(_routine(json['routine']! as String));
}

/// Rounded, as the two languages add the shares up in their own order.
num? _number(num? value) {
  if (value == null) return null;
  final rounded = (value * 1000).round() / 1000;
  return rounded == rounded.roundToDouble() ? rounded.toInt() : rounded;
}

List<num?>? _band(Band? band) =>
    band == null ? null : [_number(band.min), _number(band.max)];

Json _withoutNulls(Json json) => {
  for (final MapEntry(:key, :value) in json.entries) key: ?value,
};

Json _finding(Finding f, AnalysisWords words) {
  final text = words.describe(f);
  return _withoutNulls({
    'check': f.kind.name,
    'status': f.status.name,
    'deviation': f.deviation.name,
    'title': text.title,
    'body': text.body,
    'fix': text.fix,
    'weeks': words.weeksOf(f),
    'muscle': f.muscle,
    'day': f.dayId,
    'otherDay': f.otherDayId,
    'value': _number(f.value),
    'secondValue': _number(f.secondValue),
    'target': _band(f.target),
    'week': f.week,
    'causes': f.causes.isEmpty
        ? null
        : [for (final c in f.causes) '${c.slotId} ${_number(c.sets)}'],
  });
}

Json _week(WeekAnalysis week) {
  final tally = week.tally;
  final mix = repMixOf(tally.slots);
  List<num?> balance(BalanceSide? Function(MovementFamily) of, BalanceSide a) {
    final (first, second) = balanceSets(tally, of, a);
    return [_number(first), _number(second)];
  }

  return {
    'muscles': {
      for (final MapEntry(:key, :value) in tally.weeklyMuscleSets.entries)
        key: _number(value),
    },
    'patterns': {
      for (final MapEntry(:key, :value) in patternSets(tally).entries)
        key.name: _number(value),
    },
    'pushPull': balance(pushPullSideOf, BalanceSide.push),
    'quadHinge': balance(quadHingeSideOf, BalanceSide.quad),
    'reps': [mix.heavy, mix.moderate, mix.light],
    'days': [
      for (final day in tally.days)
        '${day.day.id} ${day.day.position}: ${_number(day.workSets)} sets, '
            '${day.minutes} min',
    ],
    'notClassified': [for (final slot in tally.unclassified) slot.exerciseId],
  };
}

/// What the check says about the plan of a case.
Json planCheckOf(Json json) {
  final check = checkPlan(
    _subject(json),
    _exercises,
    _settings(_json(json['settings'])),
  );
  final words = AnalysisWords(AppLocalizationsEn(), check);
  final volumes = check.program?.volumes ?? const <WeekVolume>[];
  return {
    'counts': words.counts(check.summary),
    'findings': [
      for (final finding in check.summary.issues) _finding(finding, words),
    ],
    'onTarget': [for (final kind in check.summary.onTarget) kind.name],
    'weeks': [
      for (final (index, volume) in volumes.indexed)
        '${volume.weekNumber} ${volume.kind.name}: ${_number(volume.sets)} '
            'sets, ${worstOf(check.weeks[index].summary.statuses.values).name}',
    ],
    'shown': _week(check.weeks[check.typicalWeek]),
  };
}

/// What a goal and a level ask of a plan.
Json planStandardOf(Json json) {
  final standard = standardFor(
    TrainingGoal.values.byName(json['goal']! as String),
    ExperienceLevel.values.byName(json['level']! as String),
  );
  return {
    'goal': json['goal'],
    'level': json['level'],
    'bigMuscle': _band(standard.weeklySets),
    'smallMuscle': _band(standard.weeklyBandOf(minorMuscles.first)),
    'holdsBackBelow': standard.holdsBackBelow,
    'daysPerMuscle': standard.minDaysPerMuscle,
    'muscleInSession': standard.sessionMuscleCap,
    'setsInSession': standard.sessionWorkSets,
    'mainLifts': standard.gradesKeyLifts
        ? [standard.keyLiftSets, standard.keyLiftDays]
        : null,
    'heavyShare': [standard.minHeavyShare, standard.maxHeavyShare],
  };
}

void main() {
  for (final json in _list(_fixture, 'standards')) {
    test('what ${json['goal']}, ${json['level']} asks of a plan', () {
      expect(planStandardOf(json), json);
    });
  }

  group('the check of a plan:', () {
    testSharedCases('plan-check', _fixture, planCheckOf);
  });
}
