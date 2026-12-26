import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/plates/bar_kind.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/tip.dart';
import 'package:soretoday/features/workout/tips/tip_text.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

SetTip _tip(
  TipReason reason, {
  double? weight = 82.5,
  int? repsMin = 6,
  int? repsMax = 8,
  num? rir,
  int? baseReps,
  double? factor,
}) => SetTip(
  type: SetType.working,
  index: 0,
  reason: reason,
  weight: weight,
  repsMin: repsMin,
  repsMax: repsMax,
  rir: rir,
  baseReps: baseReps,
  factor: factor,
);

/// A set planned at 72.5 to 75 % of a maximum of 102.5 kg.
const _percentTip = SetTip(
  type: SetType.working,
  index: 0,
  reason: TipReason.percent,
  weight: 72.5,
  percent: PercentTarget(72.5, 75),
  oneRepMax: 102.5,
);

void main() {
  group('tipTarget', () {
    test('a weight and a rep range', () {
      final tip = _tip(TipReason.historyIncrease);

      expect(tipTarget(_en, tip, WeightUnit.kg), '82.5 kg × 6-8');
    });

    test('one number where the range is one number', () {
      final tip = _tip(TipReason.aimHigher, repsMin: 10, repsMax: 10);

      expect(tipTarget(_en, tip, WeightUnit.kg), '82.5 kg × 10');
    });

    test('the weight alone for a set without a rep target', () {
      final tip = _tip(TipReason.derived, repsMin: null, repsMax: null);

      expect(tipTarget(_en, tip, WeightUnit.kg), '82.5 kg');
    });

    test('pounds for a lifter in pounds', () {
      final tip = _tip(TipReason.historyIncrease, weight: 47.627);

      expect(tipTarget(_en, tip, WeightUnit.lb), '105 lb × 6-8');
    });

    test('the RIR only when one is given: the tip line gives none for a '
        'warm-up or an exercise that does not track it', () {
      final tip = _tip(
        TipReason.derived,
        weight: 60,
        repsMin: null,
        repsMax: null,
        rir: 0,
      );

      expect(tipTarget(_en, tip, WeightUnit.kg), '60 kg');
      expect(tipTarget(_en, tip, WeightUnit.kg, rir: 0), '60 kg · RIR 0');
      expect(tipTarget(_en, tip, WeightUnit.kg, rir: 0.5), '60 kg · RIR 0.5');
    });
  });

  group('tipReason', () {
    test('every reason reads in a few words', () {
      // A rule's reason comes from its step: see rule_text_test.dart.
      for (final reason in TipReason.values) {
        if (reason == TipReason.rule) continue;
        final text = reason == TipReason.percent
            ? tipReason(_en, _percentTip)
            : tipReason(_en, _tip(reason, baseReps: 7, factor: 0.6));

        expect(text, isNotEmpty, reason: reason.name);
        expect(
          text.length,
          lessThanOrEqualTo(34),
          reason: '"$text" is long for one line under a set row',
        );
      }
    });

    test('a percentage says of what, in the lifter\'s unit', () {
      expect(tipReason(_en, _percentTip), '72.5–75% of your 102.5 kg max');
      expect(
        tipReason(_en, _percentTip, unit: WeightUnit.lb),
        startsWith('72.5–75% of your 22'),
      );
    });

    test('the numbers behind a reason are in its text', () {
      expect(
        tipReason(_en, _tip(TipReason.warmup, factor: 0.6)),
        '60% of working weight',
      );
      expect(
        tipReason(_en, _tip(TipReason.deload, factor: 0.8)),
        'deload, 80% of usual',
      );
      expect(
        tipReason(_en, _tip(TipReason.aimHigher, baseReps: 9)),
        'more than 9 reps',
      );
      expect(
        tipReason(_en, _tip(TipReason.aimHigher, baseReps: 1)),
        'more than 1 rep',
      );
      expect(
        tipReason(_en, _tip(TipReason.derived, factor: 0.75)),
        '75% of working set',
      );
    });

    test('a warm-up of before says whether it was moved', () {
      SetTip warmup(double weight) => SetTip(
        type: SetType.warmup,
        index: 3,
        reason: TipReason.warmupHistory,
        weight: weight,
        repsMin: 4,
        repsMax: 4,
        baseWeight: 52,
        baseReps: 4,
      );

      expect(tipReason(_en, warmup(52)), 'your warm-up last time');
      expect(tipReason(_en, warmup(55)), 'your warm-up, scaled to today');
    });

    test('a set extension at the working weight says so, not "100%"', () {
      final same = tipReason(_en, _tip(TipReason.derived, factor: 1));

      expect(same, isNot(contains('100')));
      expect(same, tipReason(_en, _tip(TipReason.derived, factor: null)));
    });
  });

  test('every bar has a name of its own', () {
    final names = {for (final bar in BarKind.values) barName(_en, bar)};

    expect(names, hasLength(BarKind.values.length));
    expect(names, everyElement(isNotEmpty));
  });
}
