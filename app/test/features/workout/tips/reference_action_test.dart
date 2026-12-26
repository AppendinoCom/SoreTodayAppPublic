import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/progress_reference_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../workout_harness.dart';
import 'tips_support.dart';

const _noTimer = {AppPrefs.keyTimerEnabled: false};

final _use = find.text('Use as new reference');
final _undo = find.text('New reference · Undo');

/// Logs the last set of Bench press and opens its card again, should the
/// screen have moved on.
Future<void> _logLastSet(WorkoutHarness h) async {
  await h.logSet('working-1', load: '75', count: '10');
  if (h.row('warmup-0').evaluate().isEmpty) {
    await h.tap(find.text('Bench press'));
  }
}

/// Logs every set of Bench press and leaves its card open.
Future<void> _finishBenchPress(WorkoutHarness h) async {
  await h.logSet('warmup-0', load: '47.5', count: '8');
  await h.logSet('working-0', load: '82.5', count: '8');
  await _logLastSet(h);
}

void main() {
  testWidgets('an exercise that is done can become the new reference, and '
      'that can be taken back', (tester) async {
    final h = WorkoutHarness(tester);
    final references = ProgressReferenceRepository(h.db);
    await h.open(prefs: _noTimer, seed: (_) => seedEarlierWorkout(h));

    expect(_use, findsNothing);
    await h.logSet('warmup-0', load: '47.5', count: '8');
    await h.logSet('working-0', load: '82.5', count: '8');
    expect(_use, findsNothing);

    await h.wait(600);
    await _logLastSet(h);
    expect(_use, findsOneWidget);

    // Asked first; a no changes nothing.
    await h.tap(_use);
    expect(find.text('Use today as the new reference?'), findsOneWidget);
    expect(find.textContaining('Bench press'), findsWidgets);
    await h.tap(find.text('Cancel'));
    expect(await references.of('press'), isNull);
    expect(_use, findsOneWidget);

    await h.tap(_use);
    await h.tap(find.text('Use'));
    expect(await references.of('press'), h.now);
    expect(_use, findsNothing);
    expect(_undo, findsOneWidget);

    await h.tap(_undo);
    expect(await references.of('press'), isNull);
    expect(_use, findsOneWidget);
    expect(_undo, findsNothing);
  });

  testWidgets('taking it back restores an older reference', (tester) async {
    final h = WorkoutHarness(tester);
    final references = ProgressReferenceRepository(h.db);
    final older = WorkoutHarness.start.subtract(const Duration(days: 30));
    await h.open(
      prefs: _noTimer,
      seed: (_) async {
        await seedEarlierWorkout(h);
        await references.put('press', older);
      },
    );
    await _finishBenchPress(h);

    // A reference from before this workout is not this workout's to undo.
    expect(_use, findsOneWidget);
    await h.tap(_use);
    await h.tap(find.text('Use'));
    expect(await references.of('press'), h.now);

    await h.tap(_undo);
    expect(await references.of('press'), older);
  });

  testWidgets('with the tips switched off there is no reference to set', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: {..._noTimer, AppPrefs.keyShowProgressTips: false},
      seed: (_) => seedEarlierWorkout(h),
    );
    await _finishBenchPress(h);

    expect(h.row('warmup-0'), findsOneWidget);
    expect(_use, findsNothing);
  });
}
