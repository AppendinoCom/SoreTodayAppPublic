import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_paces.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/run_walk.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';

const _run = CardioModality.outdoorRun;
const _paces = CardioPaces(300, isOwn: true); // 25:00 5 km

List<SegmentKind> _kinds(CardioSession s) => [
  for (final x in s.segments) x.kind,
];

void main() {
  test('an easy session: a short warm-up and zone 2 at easy pace', () {
    final s = buildSession(
      CardioSessionType.easy,
      _run,
      minutes: 30,
      paces: _paces,
    );
    expect(_kinds(s), [SegmentKind.warmup, SegmentKind.steady]);
    expect(s.estimatedSeconds(), 1800);
    final main = s.segments.last.target;
    expect(main.zone, 2);
    expect(main.paceFrom, closeTo(366, 1));
    expect(main.paceTo, closeTo(414, 1));
  });

  test('5 km intervals: 400 m repeats at interval pace with jogs', () {
    final s = buildSession(
      CardioSessionType.intervals,
      _run,
      minutes: 40,
      paces: _paces,
      focus: RunFocus.fiveK,
    );
    expect(s.segments.first.kind, SegmentKind.warmup);
    expect(s.segments.last.kind, SegmentKind.cooldown);
    final work = s.segments.where((x) => x.kind == SegmentKind.work).toList();
    expect(work.length, inInclusiveRange(4, 10));
    expect(work.every((x) => x.meters == 400 && x.seconds == null), isTrue);
    expect(work.first.target.paceTo, 300);
    expect(work.first.target.effort, 8);
    // Repeats alternate with recoveries and never end on one.
    final main = s.segments.sublist(1, s.segments.length - 1);
    for (var i = 0; i < main.length; i++) {
      expect(main[i].kind, i.isEven ? SegmentKind.work : SegmentKind.recovery);
    }
  });

  test('10 km intervals use kilometre repeats', () {
    final s = buildSession(
      CardioSessionType.intervals,
      _run,
      minutes: 50,
      paces: _paces,
      focus: RunFocus.tenK,
    );
    final work = s.segments.where((x) => x.kind == SegmentKind.work);
    expect(work.every((x) => x.meters == 1000), isTrue);
    expect(work.length, inInclusiveRange(3, 6));
  });

  test('without paces intervals go by time: 1 min hard, 1 min easy', () {
    final s = buildSession(
      CardioSessionType.intervals,
      CardioModality.rowing,
      minutes: 30,
    );
    final work = s.segments.where((x) => x.kind == SegmentKind.work).toList();
    expect(work.every((x) => x.seconds == 60 && !x.target.hasPace), isTrue);
    expect(s.workCount, inInclusiveRange(4, 10));
  });

  test('a long tempo is split in two blocks', () {
    final short = buildSession(
      CardioSessionType.tempo,
      _run,
      minutes: 30,
      paces: _paces,
    );
    expect(short.workCount, 1);
    final long = buildSession(
      CardioSessionType.tempo,
      _run,
      minutes: 50,
      paces: _paces,
    );
    expect(long.workCount, 2);
    expect(
      long.segments.firstWhere((x) => x.kind == SegmentKind.work).target.effort,
      7,
    );
  });

  test('treadmill hills set an incline', () {
    final s = buildSession(
      CardioSessionType.hills,
      CardioModality.treadmill,
      minutes: 30,
    );
    expect(
      s.segments.where((x) => x.kind == SegmentKind.work).first.target.incline,
      6,
    );
  });

  test('machine HIIT: 20 s all out, 40 s easy', () {
    final s = buildSession(
      CardioSessionType.hiit,
      CardioModality.airBike,
      minutes: 20,
    );
    final work = s.segments.where((x) => x.kind == SegmentKind.work);
    expect(work.every((x) => x.seconds == 20 && x.target.effort == 9), isTrue);
    expect(work.length, inInclusiveRange(6, 12));
  });

  test('a machine without a pace never gets pace targets', () {
    final s = buildSession(
      CardioSessionType.easy,
      CardioModality.airBike,
      minutes: 30,
      paces: _paces,
    );
    expect(s.segments.any((x) => x.target.hasPace), isFalse);
  });

  test('a recovery walk is one easy part', () {
    final s = buildSession(
      CardioSessionType.recoveryWalk,
      CardioModality.walk,
      minutes: 20,
    );
    expect(s.segments.single.target.effort, 2);
  });

  test('run/walk stages grow from 1-minute runs to 30 minutes', () {
    final first = runWalkSegments(0);
    expect(first.first.kind, SegmentKind.warmup);
    expect(first.where((x) => x.kind == SegmentKind.work).length, 8);
    expect(first.where((x) => x.kind == SegmentKind.work).first.seconds, 60);
    final last = runWalkSegments(99);
    expect(last.where((x) => x.kind == SegmentKind.work).single.seconds, 1800);
    var previous = 0;
    for (final step in runWalkSteps) {
      final running = step.run * step.repeats;
      expect(running, greaterThanOrEqualTo(previous));
      previous = running;
    }
  });

  test('segment targets survive JSON', () {
    const target = CardioTarget(
      kind: SegmentKind.work,
      effort: 8,
      paceFrom: 280,
      paceTo: 300,
      incline: 2,
    );
    expect(CardioTarget.fromJson(target.toJson()), target);
    expect(zoneOfEffort(2), 1);
    expect(zoneOfEffort(4), 2);
    expect(zoneOfEffort(6), 3);
    expect(zoneOfEffort(8), 4);
    expect(zoneOfEffort(10), 5);
  });
}
