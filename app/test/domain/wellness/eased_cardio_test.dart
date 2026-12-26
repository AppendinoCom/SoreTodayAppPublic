import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/after_lifting.dart';
import 'package:soretoday/domain/cardio/cardio_equipment.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/cardio_suggestion.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/cardio/run_walk.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/wellness/eased_cardio.dart';
import 'package:soretoday/domain/wellness/readiness_apply.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../cardio/cardio_fixtures.dart';

CardioSegment _part(SegmentKind kind, int minutes, int effort) => CardioSegment(
  seconds: minutes * 60,
  target: CardioTarget(kind: kind, effort: effort),
);

int _minutes(List<CardioSegment> segments) =>
    segments.fold(0, (sum, s) => sum + s.estimatedSeconds()) ~/ 60;

/// The six rows of READINESS_PLAN.md §11.5.
void main() {
  test('tempo, lighter: 8 + 21 at effort 5 + 4 = 33 min', () {
    final eased = easedCardio([
      _part(SegmentKind.warmup, 8, 3),
      _part(SegmentKind.work, 28, 7),
      _part(SegmentKind.cooldown, 4, 2),
    ])!;
    expect(eased.map((s) => s.seconds! ~/ 60), [8, 21, 4]);
    expect(eased[1].kind, SegmentKind.steady);
    expect(eased[1].target.effort, 5);
    expect(eased[1].target.zone, 2);
    expect(eased.first.target.effort, 3, reason: 'warm-up kept');
    expect(_minutes(eased), 33);
  });

  test('intervals, lighter: 5 + 19 steady at effort 5 = 24 min', () {
    final eased = easedCardio([
      _part(SegmentKind.warmup, 5, 3),
      for (var i = 0; i < 5; i++) ...[
        _part(SegmentKind.work, 3, 9),
        _part(SegmentKind.recovery, 2, 3),
      ],
    ])!;
    expect(eased, hasLength(2));
    expect(eased.map((s) => s.seconds! ~/ 60), [5, 19]);
    expect(eased.last.kind, SegmentKind.steady);
    expect(eased.last.target.effort, 5);
    expect(_minutes(eased), 24);
  });

  test('short easy, lighter: 18 min zone 2 becomes 15 (the floor)', () {
    final eased = easedCardio([_part(SegmentKind.steady, 18, 4)])!;
    expect(eased.single.seconds, 15 * 60);
    expect(eased.single.target.effort, 4, reason: 'effort unchanged');
  });

  test('already short: 12 min zone 2 stays as planned', () {
    expect(easedCardio([_part(SegmentKind.steady, 12, 4)]), isNull);
  });

  test('suggested long or hard run, lighter: easy, for Readiness', () {
    final s = suggestCardio(
      CardioContext(
        now: monday,
        available: availableModalities({'treadmill'}),
        prefs: const CardioPrefs(
          standalone: CardioShape(on: true, minutes: 45),
        ),
        history: settledIn.cast(),
        legFreshness: 1,
      ),
      easyOnly: true,
      forReadiness: true,
    );
    expect(s.reason, SuggestionReason.easyForReadiness);
    expect(s.session.type, CardioSessionType.easy);
    expect(s.session.minutes, 30, reason: 'max(15, 66 % of 45)');
  });

  test('hold: planned cardio as planned', () {
    final day = cardioRoutine(
      const CardioSession(
        type: CardioSessionType.tempo,
        modality: CardioModality.treadmill,
        segments: [
          CardioSegment(
            seconds: 2400,
            target: CardioTarget(kind: SegmentKind.work, effort: 7),
          ),
        ],
      ),
      id: 'r',
      name: 'Tempo run',
      exerciseId: 'running',
    );
    final applied = applyReadiness(
      level: ReadinessEase.hold,
      day: day,
      free: true,
    );
    expect(applied.plan, isNull);
    expect(applied.patches, isNull);
    expect(applied.mark.cardio, isEmpty);
  });

  group('left alone', () {
    test('a recovery walk', () {
      expect(easedCardio([_part(SegmentKind.steady, 30, 2)]), isNull);
    });

    test('a run/walk step', () {
      expect(easedCardio(runWalkSegments(3)), isNull);
    });

    test('a guided session the lifter picked', () {
      final picked = buildGuidedSession(
        GuidedIntent.tempo,
        CardioModality.treadmill,
        minutes: 40,
      );
      expect(isGuidedPick(picked.segments), isTrue);
      expect(easedCardio(picked.segments), isNull);
    });

    test('a session started freely', () {
      const free = CardioSegment(
        seconds: 1800,
        target: CardioTarget(
          kind: SegmentKind.steady,
          effort: 7,
          goal: SessionGoal.time(1800),
        ),
      );
      expect(easedCardio([free]), isNull);
    });
  });

  test('a block after lifting is planned cardio: shortened, still guided', () {
    final block = afterLiftingSession(CardioModality.bike, 30);
    final eased = easedCardio(block.segments)!;
    expect(_minutes(eased), lessThan(30));
    expect(eased.every((s) => s.target.zone <= 2), isTrue);
    expect(eased.first.target.guide, GuidedIntent.fatBurn);
  });

  test('a pace for a harder effort goes; an easy part keeps its own', () {
    const tempo = CardioSegment(
      seconds: 1800,
      target: CardioTarget(
        kind: SegmentKind.work,
        effort: 7,
        paceFrom: 280,
        paceTo: 300,
      ),
    );
    expect(easedCardio([tempo])!.single.target.hasPace, isFalse);
    const easy = CardioSegment(
      seconds: 2400,
      target: CardioTarget(
        kind: SegmentKind.steady,
        effort: 4,
        paceFrom: 360,
        paceTo: 390,
      ),
    );
    expect(easedCardio([easy])!.single.target.hasPace, isTrue);
  });

  group('easedCardioSets', () {
    test('a structured session as sets: warm-up first, eased main part', () {
      final sets = easedCardioSets([
        const PlannedSet(
          type: SetType.warmup,
          seconds: 480,
          cardio: CardioTarget(kind: SegmentKind.warmup, effort: 3),
        ),
        const PlannedSet(
          seconds: 1680,
          cardio: CardioTarget(kind: SegmentKind.work, effort: 7),
        ),
      ])!;
      expect(sets.map((s) => s.type), [SetType.warmup, SetType.working]);
      expect(sets.last.seconds, 21 * 60);
      expect(sets.last.cardio!.effort, 5);
    });

    test('sets without a target: time only, by the same share', () {
      final sets = easedCardioSets([
        const PlannedSet(seconds: 2400, meters: 6000),
      ])!;
      expect(sets.single.seconds, 30 * 60);
      expect(sets.single.meters, 4500);
      expect(sets.single.cardio, isNull);
    });

    test('a short set without a target stays', () {
      expect(easedCardioSets([const PlannedSet(seconds: 600)]), isNull);
    });
  });
}
