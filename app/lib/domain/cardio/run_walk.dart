import 'cardio_segment.dart';

/// One step of the beginner's way from walking to running: run this long,
/// walk that long, so many times.
typedef RunWalkStep = ({int run, int walk, int repeats});

/// The steps, a week or so each: from eight one-minute runs to 30 minutes
/// without a break. Each adds a little running time.
const runWalkSteps = <RunWalkStep>[
  (run: 60, walk: 120, repeats: 8),
  (run: 90, walk: 120, repeats: 7),
  (run: 120, walk: 120, repeats: 6),
  (run: 180, walk: 90, repeats: 6),
  (run: 300, walk: 90, repeats: 4),
  (run: 480, walk: 60, repeats: 3),
  (run: 720, walk: 60, repeats: 2),
  (run: 900, walk: 60, repeats: 2),
  (run: 1800, walk: 0, repeats: 1),
];

/// The last stage: running 30 minutes.
int get lastRunWalkStage => runWalkSteps.length - 1;

/// The segments of [stage] (clamped to the known ones): five minutes of
/// brisk walking, the runs with walks between, five minutes of walking.
List<CardioSegment> runWalkSegments(int stage) {
  final step = runWalkSteps[stage.clamp(0, lastRunWalkStage)];
  CardioSegment part(SegmentKind kind, int effort, int seconds) =>
      CardioSegment(
        seconds: seconds,
        target: CardioTarget(kind: kind, effort: effort),
      );
  return [
    part(SegmentKind.warmup, 3, 300),
    for (var i = 0; i < step.repeats; i++) ...[
      part(SegmentKind.work, 5, step.run),
      if (step.walk > 0 && i < step.repeats - 1)
        part(SegmentKind.recovery, 3, step.walk),
    ],
    part(SegmentKind.cooldown, 2, 300),
  ];
}
