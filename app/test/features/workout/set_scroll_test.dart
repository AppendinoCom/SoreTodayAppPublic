import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'workout_harness.dart';

const _prefs = {
  AppPrefs.keyTimerEnabled: false,
  AppPrefs.keyAllowExtraSets: true,
};
const _plain = <String, Object?>{};

Map<String, Object?> _slot(String id) => {
  'id': 's.$id',
  'exercise': id,
  'warmups': [_plain],
  'sets': [
    {'reps': '8-10', 'rir': 0},
    {'reps': '8-10', 'rir': 0},
  ],
};

/// Seven exercises; the fourth is trained, three closed cards above it.
final _program = Program.fromJson({
  'id': 'p',
  'name': 'Upper',
  'exercises': [
    {'id': 'row', 'name': 'Row'},
    {'id': 'shrug', 'name': 'Shrug'},
    {'id': 'bench', 'name': 'Bench'},
    {'id': 'raise', 'name': 'Lateral raise', 'note': 'Squeeze.'},
    {'id': 'curl', 'name': 'Curl'},
    {'id': 'pushdown', 'name': 'Pushdown'},
    {'id': 'crunch', 'name': 'Crunch'},
  ],
  'days': [
    {
      'id': 'd1',
      'name': 'Upper',
      'slots': [
        for (final id in [
          'row',
          'shrug',
          'bench',
          'raise',
          'curl',
          'pushdown',
          'crunch',
        ])
          _slot(id),
      ],
    },
  ],
  'weeks': [_plain],
});

/// The workout's list, not the scrollables of the text fields in it.
ScrollPosition _list(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// The fourth exercise open, its warm-up and first working set logged,
/// and the list scrolled so the "Add set" button sits low on the screen,
/// with the end of the card below the screen's edge.
Future<WorkoutHarness> _midExercise(WidgetTester tester) async {
  final h = WorkoutHarness(tester, program: _program);
  await h.open(prefs: _prefs, size: const Size(402, 700));
  await h.tap(find.text('Lateral raise'));
  await h.logSet('warmup-0', load: '7', count: '10');
  await h.logSet('working-0', load: '12', count: '9');
  await _placeLow(tester, find.byTooltip('Add set'));
  return h;
}

/// Scrolls the list so [finder] sits near the bottom of the screen.
Future<void> _placeLow(WidgetTester tester, Finder finder) async {
  final list = _list(tester);
  final screen = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final shift = tester.getCenter(finder).dy - screen * 0.85;
  list.jumpTo(
    (list.pixels + shift).clamp(list.minScrollExtent, list.maxScrollExtent),
  );
  await tester.pumpAndSettle();
}

/// Runs [action] and expects the list not to have scrolled.
Future<void> _expectStill(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  final before = _list(tester).pixels;
  await action();
  await tester.pumpAndSettle();
  expect(_list(tester).pixels, before);
}

void main() {
  testWidgets('adding a set leaves the list where it is', (tester) async {
    final h = await _midExercise(tester);
    expect(h.rowLabels.where((label) => label != 'W1'), hasLength(2));
    await _expectStill(tester, () => tester.tap(find.byTooltip('Add set')));
    expect(h.row('working-2'), findsOneWidget);
  });

  testWidgets('removing an added set leaves the list where it is', (
    tester,
  ) async {
    final h = await _midExercise(tester);
    await tester.tap(find.byTooltip('Add set'));
    await tester.pumpAndSettle();
    await _placeLow(tester, find.byTooltip('Remove set'));
    await _expectStill(tester, () => tester.tap(find.byTooltip('Remove set')));
    expect(h.row('working-2'), findsNothing);
  });

  testWidgets('ticking and opening a logged set leave the list where it is', (
    tester,
  ) async {
    final h = await _midExercise(tester);
    await tester.tap(find.byTooltip('Add set'));
    await tester.pumpAndSettle();
    await tester.enterText(h.fieldOf('working-1', 0), '12');
    await tester.enterText(h.fieldOf('working-1', 1), '8');
    await tester.pumpAndSettle();
    await _placeLow(tester, h.tickOf('working-1'));
    await _expectStill(tester, () => tester.tap(h.tickOf('working-1')));
    expect(h.loggedLineOf('working-1'), findsOneWidget);
    await _placeLow(tester, h.loggedLineOf('working-1'));
    await _expectStill(tester, () => tester.tap(h.loggedLineOf('working-1')));
  });

  testWidgets('a card that opens is still brought into view', (tester) async {
    final h = WorkoutHarness(tester, program: _program);
    await h.open(prefs: _prefs);
    final before = _list(tester).pixels;
    await h.tap(find.text('Lateral raise'));
    expect(_list(tester).pixels, greaterThan(before));
    expect(find.byTooltip('Add set'), findsOneWidget);
  });

  testWidgets('swiping a set away leaves the list where it is', (tester) async {
    final h = await _midExercise(tester);
    await tester.tap(find.byTooltip('Add set'));
    await tester.pumpAndSettle();
    await _placeLow(tester, h.row('working-1'));
    await _expectStill(tester, () => h.swipeRowInPlace('working-1'));
    expect(h.row('working-1'), findsNothing);
  });
}
