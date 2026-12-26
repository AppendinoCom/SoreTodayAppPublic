import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/media/exercise_media_providers.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/common/exercise_media/exercise_thumbnail.dart';
import 'package:soretoday/features/common/exercise_placeholder.dart';
import 'package:soretoday/features/common/exercise_video.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../support/fake_motions.dart';

const _video = 'https://youtu.be/dQw4w9WgXcQ';

/// What an exercise shows whatever moving pictures a build brings along.
void main() {
  late List<Uri> opened;
  setUp(() => opened = []);

  Future<void> pump(
    WidgetTester tester,
    Exercise exercise, {
    Set<String> moving = const {},
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          withMotions(moving),
          videoStillsBuiltInProvider.overrideWithValue(true),
          openLinkProvider.overrideWithValue((link) async {
            opened.add(link);
            return true;
          }),
        ],
        child: MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: ExerciseThumbnail(exercise: exercise, opensPicture: true),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('its movement stands before its video, whole behind a tap', (
    tester,
  ) async {
    await pump(
      tester,
      const Exercise(
        id: 'curl',
        name: 'Curl',
        libraryId: '0294',
        videoUrl: _video,
      ),
      moving: const {'0294'},
    );
    expect(find.byType(FakeStill), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    await tester.tap(find.byType(ExerciseThumbnail));
    await tester.pumpAndSettle();
    expect(find.byType(FakeMoving), findsOneWidget);
    await tester.tap(find.byKey(const Key('exercise_watch_video')));
    expect(opened, [Uri.parse(_video)]);
  });

  testWidgets('without one the still of its video stands in', (tester) async {
    await pump(
      tester,
      const Exercise(id: 'own', name: 'My Own Thing', videoUrl: _video),
    );
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.byType(ExerciseThumbnail), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(FakeMoving), findsNothing);
  });

  testWidgets('without both it is a tile with its equipment', (tester) async {
    await pump(tester, const Exercise(id: 'own', name: 'My Own Thing'));
    expect(find.byType(ExercisePlaceholder), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
