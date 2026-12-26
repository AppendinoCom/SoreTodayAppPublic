import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_weight_providers.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/share/share_data.dart';
import 'package:soretoday/features/share/share_image.dart';
import 'package:soretoday/features/share/workout_share_sheet.dart';

import '../../support/test_database.dart';
import 'share_fixtures.dart';

/// The images handed to the share sheet, with their file names.
typedef _Shared = List<(List<int>, String)>;

Future<_Shared> _pump(WidgetTester tester, {WeighIn? weighIn}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final db = testDatabase();
  addTearDown(db.close);
  final shared = <(List<int>, String)>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        workoutShareDataProvider('w1').overrideWithValue(
          AsyncData(
            WorkoutShareData(
              workout: shareWorkout,
              title: 'Upper A',
              records: shareRecords,
              distanceIds: const {},
              names: shareNames,
            ),
          ),
        ),
        latestBodyWeightProvider.overrideWithValue(weighIn),
        shareImageProvider.overrideWithValue((png, name, {origin}) async {
          shared.add((png, name));
        }),
      ],
      child: localized(
        const Scaffold(body: WorkoutShareSheet(workoutId: 'w1')),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return shared;
}

final _weighIn = WeighIn(
  id: 'bw',
  day: CalendarDay.parse('2026-12-07'),
  kilograms: 82.4,
);

void main() {
  testWidgets('the body weight shows until it is hidden', (tester) async {
    await _pump(tester, weighIn: _weighIn);
    expect(find.textContaining('Body weight 82.4 kg'), findsOneWidget);
    await tester.tap(find.text('Hide body weight'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Body weight'), findsNothing);
    expect(find.text('2,008 kg'), findsOneWidget);
  });

  testWidgets('without a weigh-in there is nothing to hide', (tester) async {
    await _pump(tester);
    expect(find.text('Hide body weight'), findsNothing);
    expect(find.textContaining('Body weight'), findsNothing);
  });

  testWidgets('hidden weights take every weight off the card', (tester) async {
    await _pump(tester, weighIn: _weighIn);
    await tester.tap(find.text('Hide weights'));
    await tester.pumpAndSettle();
    expect(find.textContaining('kg'), findsNothing);
    expect(find.text('8 reps'), findsOneWidget);
  });

  testWidgets('share hands over a story image of the right size', (
    tester,
  ) async {
    final shared = await _pump(tester);
    await tester.tap(find.text('Story'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Share'));
      // The image is drawn and encoded off the test clock.
      for (var i = 0; i < 50 && shared.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pumpAndSettle();
    expect(shared, hasLength(1));
    final (png, name) = shared.single;
    expect(name, 'sore-today-2026-12-08-story.png');
    final image = await tester.runAsync(
      () => decodeImageFromList(Uint8List.fromList(png)),
    );
    expect((image!.width, image.height), (1080, 1920));
  });
}
