import 'dart:math' as math;

import '../cardio/cardio_block.dart';
import '../cardio/cardio_plan.dart';
import '../cardio/cardio_segment.dart';
import '../cardio/guided_session.dart';
import '../model/planned_set.dart';
import 'readiness_plan_rules.dart';

/// Planned cardio on a `lighter` day (docs/wellness/READINESS_PLAN.md
/// §11.5): every work segment's effort capped at
/// [ReadinessPlanRules.lowCardioEffortCap] (zone 2), intervals one steady
/// part of the same main time, the main part shortened to
/// [ReadinessPlanRules.lowCardioShare] in whole minutes, the session at
/// least [ReadinessPlanRules.lowCardioMinMinutes] (or as planned when
/// shorter); warm-up and cool-down stay.
///
/// `null` when the session is left as planned: a recovery walk (nothing
/// above zone 1), a run/walk step, a guided session the lifter picked or
/// one started freely (explicit choices, §11.5: the guided picker only
/// preselects), or nothing to ease.
List<CardioSegment>? easedCardio(List<CardioSegment> segments) {
  if (segments.isEmpty || _leftAlone(segments)) return null;
  var start = 0, end = segments.length;
  while (start < end && segments[start].kind == SegmentKind.warmup) {
    start++;
  }
  while (end > start && segments[end - 1].kind == SegmentKind.cooldown) {
    end--;
  }
  if (start == end) return null;
  final main = segments.sublist(start, end);
  final ends = [
    ...segments.sublist(0, start),
    ...segments.sublist(end),
  ].fold(0, (sum, s) => sum + s.estimatedSeconds());
  final mainSeconds = main.fold(0, (sum, s) => sum + s.estimatedSeconds());
  final seconds = easedMainSeconds(main: mainSeconds, ends: ends);
  final effort = math.min(
    ReadinessPlanRules.lowCardioEffortCap,
    main.map((s) => s.target.effort).reduce(math.max),
  );
  // Already easy all through: only the time changes, the targets stay.
  final easy = main.every(
    (s) => s.kind == SegmentKind.steady && s.target.effort == effort,
  );
  if (easy && seconds == mainSeconds) return null;
  final first = main.first.target;
  // Repeats eased to one steady part are no longer intervals, nor are the
  // warm-up and cool-down around them.
  final guide = easy || first.guide == null
      ? first.guide
      : GuidedIntent.fatBurn;
  CardioSegment guided(CardioSegment s) => s.target.guide == null
      ? s
      : s.copyWith(target: s.target.copyWith(guide: guide));
  final part = CardioSegment(
    seconds: seconds,
    target: CardioTarget(
      kind: SegmentKind.steady,
      effort: effort,
      // A pace, incline or zone span for a harder effort no longer fits.
      paceFrom: easy ? first.paceFrom : null,
      paceTo: easy ? first.paceTo : null,
      incline: easy ? first.incline : null,
      zoneTo: easy ? first.zoneTo : null,
      guide: guide,
    ),
  );
  return [
    ...segments.sublist(0, start).map(guided),
    part,
    ...segments.sublist(end).map(guided),
  ];
}

/// What easing changed in a session, for the line that says so: the
/// [intervals] that became one steady part (`null` when the main part had
/// no repeats), the main part's seconds [mainBefore] and [mainAfter], and
/// the [zone] it is held at now.
typedef CardioEaseChange = ({
  IntervalBlock? intervals,
  int mainBefore,
  int mainAfter,
  int zone,
});

/// What [after] (from [easedCardio]) changed in [before]; `null` when they
/// are the same session.
CardioEaseChange? cardioEaseChange(
  List<CardioSegment> before,
  List<CardioSegment> after,
) {
  if (_same(before, after)) return null;
  final was = _mainOf(before), now = _mainOf(after);
  if (now.isEmpty) return null;
  final blocks = blocksOfSegments(now);
  final repeats = blocksOfSegments(was).whereType<IntervalBlock>();
  return (
    intervals: blocks.any((b) => b is IntervalBlock) || repeats.isEmpty
        ? null
        : repeats.first,
    mainBefore: _seconds(was),
    mainAfter: _seconds(now),
    zone: now.map((s) => s.target.zone).reduce(math.max),
  );
}

bool _same(List<CardioSegment> a, List<CardioSegment> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((same) => same);

List<CardioSegment> _mainOf(List<CardioSegment> segments) => [
  for (final s in segments)
    if (s.kind != SegmentKind.warmup && s.kind != SegmentKind.cooldown) s,
];

int _seconds(List<CardioSegment> segments) =>
    segments.fold(0, (sum, s) => sum + s.estimatedSeconds());

/// The main part's seconds on a `lighter` day: [main] at
/// [ReadinessPlanRules.lowCardioShare] in whole minutes, but the session
/// ([ends], the warm-up and cool-down, plus the main part) at least
/// [ReadinessPlanRules.lowCardioMinMinutes]; never longer than planned.
int easedMainSeconds({required int main, int ends = 0}) {
  final share = (main * ReadinessPlanRules.lowCardioShare / 60).round() * 60;
  final floor = ReadinessPlanRules.lowCardioMinMinutes * 60 - ends;
  return math.min(main, math.max(share, floor));
}

bool _leftAlone(List<CardioSegment> segments) =>
    isRunWalkPlan(segments) ||
    segments.every((s) => s.target.zone <= 1) ||
    segments.any((s) => s.target.goal != null) ||
    isGuidedPick(segments);

/// Whether [segments] are a guided session the lifter picked: guided, and
/// with a warm-up. The block after lifting is built as a guided zone 2
/// session too (`afterLiftingSession`) but without a warm-up, and it is
/// planned cardio, eased like the rest.
bool isGuidedPick(List<CardioSegment> segments) =>
    segments.any((s) => s.target.guide != null) &&
    segments.first.kind == SegmentKind.warmup;

/// The planned sets of a cardio slot eased as [easedCardio] says; `null`
/// when they stay as planned. Sets that are not a structured session
/// (`segmentsOf` reads none) are eased as one: a single set with a target
/// as a one-segment session, sets without a target in time only, by the
/// same share and floor, since their effort is not known.
List<PlannedSet>? easedCardioSets(List<PlannedSet> sets) {
  final segments =
      segmentsOf(sets) ??
      (sets.length == 1 && sets.single.cardio != null
          ? [
              CardioSegment(
                seconds: sets.single.seconds,
                meters: sets.single.meters,
                target: sets.single.cardio!,
              ),
            ]
          : null);
  if (segments != null) {
    final eased = easedCardio(segments);
    if (eased == null) return null;
    return [
      for (final segment in eased)
        PlannedSet(
          type: segment.kind == SegmentKind.warmup
              ? SetType.warmup
              : SetType.working,
          seconds: segment.seconds,
          meters: segment.meters,
          cardio: segment.target,
        ),
    ];
  }
  return _shortened(sets);
}

/// Sets without targets: the working sets' time cut by the same share and
/// floor, each set in proportion; distance-only sets stay.
List<PlannedSet>? _shortened(List<PlannedSet> sets) {
  if (sets.any((s) => s.cardio != null)) return null;
  final work = sets.where((s) => s.type != SetType.warmup && s.seconds != null);
  final main = work.fold(0, (sum, s) => sum + s.seconds!);
  final ends = sets
      .where((s) => s.type == SetType.warmup)
      .fold(0, (sum, s) => sum + (s.seconds ?? 0));
  if (main <= 0) return null;
  final eased = easedMainSeconds(main: main, ends: ends);
  if (eased == main) return null;
  return [
    for (final set in sets)
      set.type == SetType.warmup || set.seconds == null
          ? set
          : PlannedSet.fromJson({
              ...set.toJson(),
              'seconds': (set.seconds! * eased / main).round(),
              'meters': ?(set.meters == null
                  ? null
                  : (set.meters! * eased / main / 10).round() * 10),
            }),
  ];
}

/// What the guided picker opens on for a session started on a `lighter`
/// day (§11.5): *Fat burn* (zone 2) and [ReadinessPlanRules.lowCardioShare]
/// of the [last] picked minutes, on the picker's 5-minute steps. It only
/// preselects: every intent stays selectable.
({GuidedIntent intent, int minutes}) guidedPreselection(int last) {
  final eased = (last * ReadinessPlanRules.lowCardioShare / 5).round() * 5;
  return (
    intent: GuidedIntent.fatBurn,
    minutes: eased.clamp(guidedMinMinutes, guidedMaxMinutes),
  );
}
