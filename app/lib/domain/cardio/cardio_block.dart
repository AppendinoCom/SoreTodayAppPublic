import 'cardio_segment.dart';
import 'segment_groups.dart';

/// The fewest and most rounds of an interval set.
const minRounds = 2;
const maxRounds = 50;

/// One block of a session as the lifter builds it: a single part
/// ([StepBlock]: warm-up, steady, cool-down) or a set of repeats
/// ([IntervalBlock]: work and rest, so many rounds). The clock runs the
/// flat segments the blocks make ([segmentsOfBlocks]); a session is
/// stored as those segments, the parts of an interval set marked with
/// the set's number ([CardioTarget.block]) so it reads back as one.
sealed class CardioBlock {
  const CardioBlock();

  /// Its planned seconds, a distance at [fallbackPace] (seconds per km).
  int estimatedSeconds({double fallbackPace = 360});

  /// The segments it runs as; [number] marks an interval set's parts.
  List<CardioSegment> segments(int number);
}

/// A single part: a warm-up, a steady part or a cool-down.
class StepBlock extends CardioBlock {
  const StepBlock(this.segment);

  final CardioSegment segment;

  SegmentKind get kind => segment.kind;

  @override
  int estimatedSeconds({double fallbackPace = 360}) =>
      segment.estimatedSeconds(fallbackPace: fallbackPace);

  @override
  List<CardioSegment> segments(int number) => [
    segment.copyWith(target: segment.target.copyWith(clearBlock: true)),
  ];

  @override
  bool operator ==(Object other) =>
      other is StepBlock && other.segment == segment;

  @override
  int get hashCode => segment.hashCode;
}

/// [rounds] of [work], each followed by [rest]; the last one only when
/// [restAfterLast].
class IntervalBlock extends CardioBlock {
  const IntervalBlock({
    required this.work,
    required this.rest,
    required this.rounds,
    this.restAfterLast = false,
  });

  /// A hard part (kind [SegmentKind.work]).
  final CardioSegment work;

  /// The easy part after it (kind [SegmentKind.recovery]).
  final CardioSegment rest;
  final int rounds;
  final bool restAfterLast;

  int get _rests => restAfterLast ? rounds : rounds - 1;

  @override
  int estimatedSeconds({double fallbackPace = 360}) =>
      rounds * work.estimatedSeconds(fallbackPace: fallbackPace) +
      _rests * rest.estimatedSeconds(fallbackPace: fallbackPace);

  @override
  List<CardioSegment> segments(int number) {
    final w = work.copyWith(
      target: work.target.copyWith(kind: SegmentKind.work, block: number),
    );
    final r = rest.copyWith(
      target: rest.target.copyWith(kind: SegmentKind.recovery, block: number),
    );
    return [
      for (var i = 0; i < rounds; i++) ...[w, if (i < _rests) r],
    ];
  }

  IntervalBlock copyWith({
    CardioSegment? work,
    CardioSegment? rest,
    int? rounds,
    bool? restAfterLast,
  }) => IntervalBlock(
    work: work ?? this.work,
    rest: rest ?? this.rest,
    rounds: (rounds ?? this.rounds).clamp(minRounds, maxRounds),
    restAfterLast: restAfterLast ?? this.restAfterLast,
  );

  @override
  bool operator ==(Object other) =>
      other is IntervalBlock &&
      other.work == work &&
      other.rest == rest &&
      other.rounds == rounds &&
      other.restAfterLast == restAfterLast;

  @override
  int get hashCode => Object.hash(work, rest, rounds, restAfterLast);
}

/// The flat segments [blocks] run as, in order; interval sets numbered
/// from 1.
List<CardioSegment> segmentsOfBlocks(List<CardioBlock> blocks) {
  var number = 0;
  return [
    for (final block in blocks)
      ...block.segments(block is IntervalBlock ? ++number : 0),
  ];
}

/// The planned seconds of [blocks].
int blocksSeconds(List<CardioBlock> blocks) =>
    blocks.fold(0, (sum, block) => sum + block.estimatedSeconds());

/// [segments] read back as blocks. Parts marked with one interval set's
/// number are that set; a session stored before there were blocks has
/// its repeats of a hard part and its recovery read as interval sets
/// ([groupSegments]); everything else is a single part each.
List<CardioBlock> blocksOfSegments(List<CardioSegment> segments) {
  if (segments.any((s) => s.target.block != null)) return _marked(segments);
  final blocks = <CardioBlock>[];
  var i = 0;
  for (final group in groupSegments(segments)) {
    if (!group.isRepeat) {
      blocks.addAll(group.parts.map(StepBlock.new));
      i += group.parts.length;
      continue;
    }
    final [work, rest] = group.parts;
    final full = i + group.count * 2;
    final endsOnRest = full <= segments.length && segments[full - 1] == rest;
    blocks.add(
      IntervalBlock(
        work: work,
        rest: rest,
        rounds: group.count,
        restAfterLast: endsOnRest,
      ),
    );
    i = endsOnRest ? full : full - 1;
  }
  return blocks;
}

List<CardioBlock> _marked(List<CardioSegment> segments) {
  final blocks = <CardioBlock>[];
  var i = 0;
  while (i < segments.length) {
    final number = segments[i].target.block;
    if (number == null) {
      blocks.add(StepBlock(segments[i]));
      i++;
      continue;
    }
    var end = i;
    while (end < segments.length && segments[end].target.block == number) {
      end++;
    }
    blocks.add(_intervalOf(segments.sublist(i, end)));
    i = end;
  }
  return blocks;
}

/// The interval set of one set's [parts]: its first work and rest part,
/// as many rounds as work parts, a rest after the last when it ends on
/// one. A set stored without a rest takes its work's length for one.
IntervalBlock _intervalOf(List<CardioSegment> parts) {
  CardioSegment plain(CardioSegment s) =>
      s.copyWith(target: s.target.copyWith(clearBlock: true));
  final work = parts.firstWhere(
    (s) => s.kind != SegmentKind.recovery,
    orElse: () => parts.first,
  );
  final rest = parts.where((s) => s.kind == SegmentKind.recovery).firstOrNull;
  final rounds = parts.where((s) => s.kind != SegmentKind.recovery).length;
  return IntervalBlock(
    work: plain(work),
    rest: plain(
      rest ??
          CardioSegment(
            seconds: work.seconds ?? 60,
            target: work.target.copyWith(kind: SegmentKind.recovery),
          ),
    ),
    rounds: rounds.clamp(1, maxRounds),
    restAfterLast: parts.last.kind == SegmentKind.recovery,
  );
}

bool _isWarmup(CardioBlock b) => b is StepBlock && b.kind == SegmentKind.warmup;
bool _isCooldown(CardioBlock b) =>
    b is StepBlock && b.kind == SegmentKind.cooldown;

/// [blocks] with warm-ups first and cool-downs last, the rest in their
/// order: a plan lists its warm-up sets before the others, and a session
/// ends on its cool-down.
List<CardioBlock> withEndsInPlace(List<CardioBlock> blocks) => [
  ...blocks.where(_isWarmup),
  ...blocks.where((b) => !_isWarmup(b) && !_isCooldown(b)),
  ...blocks.where(_isCooldown),
];

/// [blocks] with [block] added: a warm-up at the start, anything else
/// before the cool-down.
List<CardioBlock> withBlockAdded(List<CardioBlock> blocks, CardioBlock block) {
  if (_isWarmup(block)) return [block, ...blocks];
  final at = blocks.indexWhere(_isCooldown);
  if (_isCooldown(block) || at < 0) return [...blocks, block];
  return [...blocks.take(at), block, ...blocks.skip(at)];
}

/// [blocks] with the one at [from] moved to [to] (the index it lands on
/// once taken out), the ends kept in place.
List<CardioBlock> withBlockMoved(List<CardioBlock> blocks, int from, int to) {
  final moved = [...blocks];
  final block = moved.removeAt(from);
  moved.insert(to.clamp(0, moved.length), block);
  return withEndsInPlace(moved);
}

/// Which round of an interval set the segment at [index] of [segments] is
/// in, `(round: 3, rounds: 8)`; `null` outside an interval set. A rest
/// belongs to the round it follows.
({int round, int rounds})? roundOf(List<CardioSegment> segments, int index) {
  if (index < 0 || index >= segments.length) return null;
  var start = 0;
  for (final block in blocksOfSegments(segments)) {
    final count = block.segments(1).length;
    if (index < start + count) {
      return block is IntervalBlock
          ? (round: (index - start) ~/ 2 + 1, rounds: block.rounds)
          : null;
    }
    start += count;
  }
  return null;
}

/// Which block of [segments] the segment at [index] is in,
/// `(block: 2, blocks: 4)`; `null` past the end.
({int block, int blocks})? blockOf(List<CardioSegment> segments, int index) {
  if (index < 0 || index >= segments.length) return null;
  final blocks = blocksOfSegments(segments);
  var start = 0;
  for (final (i, block) in blocks.indexed) {
    start += block.segments(1).length;
    if (index < start) return (block: i + 1, blocks: blocks.length);
  }
  return null;
}
