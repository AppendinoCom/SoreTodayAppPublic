import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/share/share_card.dart';
import 'package:soretoday/features/share/share_image.dart';
import 'package:soretoday/features/share/workout_share_card.dart';

import 'share_fixtures.dart';

ShareCard _card(ShareOptions options) => buildShareCard(
  shareWorkout,
  options: options,
  title: 'Upper A',
  records: shareRecords,
  bodyWeightKg: 82.4,
);

Future<void> _pump(
  WidgetTester tester,
  ShareOptions options, {
  Key? boundary,
}) async {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    localized(
      RepaintBoundary(
        key: boundary,
        child: WorkoutShareCard(
          card: _card(options),
          names: shareNames,
          isDark: options.isDark,
        ),
      ),
    ),
  );
}

/// Compares the card with its picture, pixel by pixel. The pictures were drawn on
/// a Mac; Linux and Windows smooth the letters differently, so there the texts
/// are checked and the pixels are not.
Future<void> _expectPicture(String name) async {
  if (!Platform.isMacOS) return;
  await expectLater(
    find.byType(WorkoutShareCard),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a square card shows the workout and the room it has', (
    tester,
  ) async {
    await _pump(tester, const ShareOptions());
    expect(tester.takeException(), isNull);
    expect(find.text('Upper A'), findsOneWidget);
    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('92.5 kg × 8'), findsOneWidget);
    expect(find.textContaining('Body weight 82.4 kg'), findsOneWidget);
    expect(find.text('+3 more exercises'), findsOneWidget);
    // The run set a record, so it is kept though trained late.
    expect(find.text('Treadmill run'), findsOneWidget);
    expect(find.text('5 km · 25:30 · 5:06 /km'), findsOneWidget);
    await _expectPicture('share_card_square_light');
  });

  testWidgets('a story card has room for more and names the records', (
    tester,
  ) async {
    await _pump(
      tester,
      const ShareOptions(format: ShareFormat.story, isDark: true),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Pull-up'), findsOneWidget);
    expect(find.text('12 reps'), findsOneWidget);
    expect(find.text('1:15'), findsOneWidget);
    expect(find.text('Red × 15'), findsOneWidget);
    expect(find.text('Heaviest, Est. 1RM'), findsOneWidget);
    expect(find.textContaining('more exercise'), findsNothing);
    await _expectPicture('share_card_story_dark');
  });

  testWidgets('hidden weights leave no weight anywhere', (tester) async {
    await _pump(
      tester,
      const ShareOptions(format: ShareFormat.story, hideWeights: true),
    );
    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .join('\n');
    expect(texts, isNot(contains('kg')));
    expect(texts, isNot(contains('lb')));
    expect(find.text('8 reps'), findsOneWidget);
  });

  for (final format in ShareFormat.values) {
    testWidgets('a ${format.name} image is exactly its pixel size', (
      tester,
    ) async {
      final key = GlobalKey();
      await _pump(tester, ShareOptions(format: format), boundary: key);
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() => renderSharePng(boundary, format));
      final image = await tester.runAsync(() => decodeImageFromList(png!));
      expect((image!.width, image.height), (format.width, format.height));
    });
  }

  test('an image is named by its day and shape', () {
    expect(
      shareImageFileName(DateTime(2026, 12, 8, 18), ShareFormat.story),
      'sore-today-2026-12-08-story.png',
    );
  });
}
