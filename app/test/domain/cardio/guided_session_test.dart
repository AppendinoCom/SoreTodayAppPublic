import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';

const _run = CardioModality.outdoorRun;

List<int> _minutes(CardioSession s) => [
  for (final x in s.segments) x.seconds! ~/ 60,
];

List<SegmentKind> _kinds(CardioSession s) => [
  for (final x in s.segments) x.kind,
];

void main() {
  test('fat burn for 15 minutes is 3 warm-up, 10 in zone 2, 2 cool-down', () {
    final s = buildGuidedSession(GuidedIntent.fatBurn, _run, minutes: 15);
    expect(_minutes(s), [3, 10, 2]);
    expect(_kinds(s), [
      SegmentKind.warmup,
      SegmentKind.steady,
      SegmentKind.cooldown,
    ]);
    expect(s.segments[1].target.zoneSpan, (from: 2, to: 2));
    expect(s.segments.first.target.zoneSpan, (from: 1, to: 2));
    expect(s.type, CardioSessionType.easy);
    expect(
      s.segments.every((x) => x.target.guide == GuidedIntent.fatBurn),
      isTrue,
    );
  });

  test('after lifting there is no warm-up: the lead is zone 2', () {
    final s = buildGuidedSession(
      GuidedIntent.fatBurn,
      _run,
      minutes: 15,
      afterLifting: true,
    );
    expect(_kinds(s), isNot(contains(SegmentKind.warmup)));
    expect(_minutes(s).fold(0, (a, b) => a + b), 15);
    expect(_kinds(s).last, SegmentKind.cooldown);
    expect(s.segments.first.target.zoneSpan, (from: 2, to: 2));
  });

  test('at 10 minutes or less the warm-up is 2 minutes', () {
    for (final m in [5, 8, 10]) {
      final s = buildGuidedSession(GuidedIntent.endurance, _run, minutes: m);
      expect(s.segments.first.seconds, 120, reason: '$m min');
    }
    final ten = buildGuidedSession(GuidedIntent.tempo, _run, minutes: 10);
    expect(_minutes(ten), [2, 7, 1]);
  });

  test('ends grow with the duration and stop at 10 + 5', () {
    expect(guidedEnds(30), (warmUp: 5, coolDown: 3));
    expect(guidedEnds(60), (warmUp: 8, coolDown: 4));
    expect(guidedEnds(120), (warmUp: 10, coolDown: 5));
  });

  test('intervals are offered only above 10 minutes', () {
    expect(guidedIntentsFor(10), isNot(contains(GuidedIntent.intervals)));
    expect(guidedIntentsFor(11), contains(GuidedIntent.intervals));
    expect(
      () => buildGuidedSession(GuidedIntent.intervals, _run, minutes: 10),
      throwsArgumentError,
    );
  });

  test(
    'intervals for 15 minutes: 5 one-minute repeats, spare minute warms up',
    () {
      final s = buildGuidedSession(GuidedIntent.intervals, _run, minutes: 15);
      expect(s.workCount, 5);
      expect(s.segments.first.seconds, 4 * 60);
      final work = s.segments.firstWhere((x) => x.kind == SegmentKind.work);
      expect(work.seconds, 60);
      expect(work.target.zoneSpan, (from: 4, to: 5));
      final rest = s.segments.firstWhere((x) => x.kind == SegmentKind.recovery);
      expect(rest.target.zoneSpan, (from: 1, to: 2));
    },
  );

  test('intervals for 30 minutes are 2 and 2 minutes, 4 and 3 above', () {
    final thirty = buildGuidedSession(
      GuidedIntent.intervals,
      _run,
      minutes: 30,
    );
    expect(thirty.workCount, 6);
    final long = buildGuidedSession(GuidedIntent.intervals, _run, minutes: 120);
    expect(long.workCount, 6);
    expect(
      long.segments.firstWhere((x) => x.kind == SegmentKind.work).seconds,
      240,
    );
    // The time the repeats do not use is an easy zone 2 part first.
    expect(long.segments[1].kind, SegmentKind.steady);
    expect(long.segments[1].target.zoneSpan, (from: 2, to: 2));
  });

  test('a long tempo is blocks of 10 minutes, at most 4', () {
    final s = buildGuidedSession(GuidedIntent.tempo, _run, minutes: 30);
    expect(_minutes(s), [5, 10, 2, 10, 3]);
    final long = buildGuidedSession(GuidedIntent.tempo, _run, minutes: 90);
    expect(long.workCount, 4);
  });

  test('every duration from 5 to 120 minutes gives a valid session', () {
    for (var m = guidedMinMinutes; m <= guidedMaxMinutes; m++) {
      for (final intent in guidedIntentsFor(m)) {
        final s = buildGuidedSession(intent, _run, minutes: m);
        final why = '${intent.name} $m min';
        final total = s.segments.fold<int>(0, (a, x) => a + x.seconds!);
        expect(total, m * 60, reason: why);
        expect(s.segments.every((x) => x.seconds! >= 60), isTrue, reason: why);
        expect(
          s.segments.every((x) => x.seconds! % 60 == 0),
          isTrue,
          reason: why,
        );
        expect(s.segments.first.kind, SegmentKind.warmup, reason: why);
        expect(s.segments.last.kind, SegmentKind.cooldown, reason: why);
        expect(
          s.segments.where((x) => x.kind == SegmentKind.warmup).length,
          1,
          reason: why,
        );
        for (final x in s.segments) {
          final span = x.target.zoneSpan;
          expect(span.from, inInclusiveRange(1, 5), reason: why);
          expect(span.to, inInclusiveRange(span.from, 5), reason: why);
          expect(x.target.guide, intent, reason: why);
        }
        if (intent == GuidedIntent.intervals) {
          expect(s.workCount, greaterThanOrEqualTo(2), reason: why);
        }
        final main = s.segments.where(
          (x) => x.kind == SegmentKind.steady || x.kind == SegmentKind.work,
        );
        expect(main, isNotEmpty, reason: why);
      }
    }
  });

  test('a guided target survives JSON', () {
    final target = buildGuidedSession(
      GuidedIntent.endurance,
      _run,
      minutes: 30,
    ).segments[1].target;
    expect(CardioTarget.fromJson(target.toJson()), target);
    expect(target.toJson()['guide'], 'endurance');
    expect(target.toJson()['zoneTo'], 3);
  });

  test('a target without zoneTo spans its one zone', () {
    const target = CardioTarget(kind: SegmentKind.steady, effort: 6);
    expect(target.zoneSpan, (from: 3, to: 3));
    expect(target.toJson().containsKey('zoneTo'), isFalse);
  });

  test('effortOfZone is the inverse of zoneOfEffort', () {
    for (var zone = 1; zone <= 5; zone++) {
      expect(zoneOfEffort(effortOfZone(zone)), zone);
    }
  });
}
