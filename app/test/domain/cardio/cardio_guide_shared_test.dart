import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/live_phase.dart';
import 'package:soretoday/domain/cardio/segment_clock.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';

/// A session led part after part as the app, the API
/// (`cardio-guide.shared.test.ts`) and the web (`partClock.shared.test.ts`) do it,
/// over the shared cases of `fixtures/cardio-guide.json`.
typedef Json = Map<String, dynamic>;

final _start = DateTime.utc(2026, 12, 22, 18);
DateTime _at(int seconds) => _start.add(Duration(seconds: seconds));

SegmentClock _pressed(SegmentClock clock, String press, DateTime now) =>
    switch (press) {
      'start' => clock.start(now),
      'pause' => clock.settle(now).pause(now),
      'resume' => clock.resume(now),
      'next' => clock.settle(now).skip(now),
      'finish' => clock.end(now),
      _ => clock.settle(now),
    };

Json _look(SegmentClock clock, DateTime now) {
  final phase = livePhaseOf(clock, now);
  return {
    'index': clock.index,
    'done': clock.done,
    'elapsed': clock.elapsed(now),
    'left': phase?.left,
    'countdown': phase?.countdown,
    'to_go': phase?.toGo,
  };
}

void main() {
  final cases = jsonDecode(
    File('../fixtures/cardio-guide.json').readAsStringSync(),
  ) as Json;

  for (final Json session in (cases['sessions'] as List).cast<Json>()) {
    final segments = [
      for (final set in session['sets'] as List)
        CardioSegment.fromJson((set as Map).cast<String, Object?>()),
    ];
    group(session['name'] as String, () {
      test('its rounds, blocks and lengths', () {
        final at = [for (var i = 0; i < segments.length; i++) i];
        expect([
          for (final i in at)
            switch (roundOf(segments, i)) {
              final r? => [r.round, r.rounds],
              _ => null,
            },
        ], session['rounds']);
        expect([
          for (final i in at)
            switch (blockOf(segments, i)!) {
              final b => [b.block, b.blocks],
            },
        ], session['blocks']);
        expect([
          for (final s in segments) s.estimatedSeconds(),
        ], session['estimated']);
        expect(isRunWalkPlan(segments), session['run_walk']);
      });

      for (final Json run in (session['clocks'] as List).cast<Json>()) {
        test(run['name'] as String, () {
          var clock = SegmentClock(segments);
          for (final Json step in (run['steps'] as List).cast<Json>()) {
            final now = _at(step['at'] as int);
            clock = _pressed(clock, step['do'] as String, now);
            expect(_look(clock, now), step['expect'], reason: '$step');
          }
        });
      }
    });
  }

  for (final Json goal in (cases['goals'] as List).cast<Json>()) {
    test(goal['name'] as String, () {
      final set = (goal['set'] as Json)['cardio'] as Json;
      final read = SessionGoal.fromJson(set['goal']);
      final expected = goal['goal'] as Json?;
      expect(read?.kind.name, expected?['kind']);
      if (read != null) {
        expect(read.isOpen ? null : read.value, expected?['value']);
      }
    });
  }
}
