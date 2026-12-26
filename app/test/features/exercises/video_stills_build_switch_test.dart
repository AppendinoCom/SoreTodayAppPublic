// scripts/verify.sh runs this file a second time with
// --dart-define=EXERCISE_MEDIA=off, so both kinds of build are checked
// with the switch as the compiler sees it, nothing overridden.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/media/exercise_media_providers.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/common/exercise_placeholder.dart';
import 'package:soretoday/features/common/exercise_media/exercise_thumbnail.dart';
import 'package:soretoday/features/exercises/exercise_video_header.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../support/test_database.dart';

const _off = String.fromEnvironment('EXERCISE_MEDIA') == 'off';

/// Notes every host the app wants to reach and lets nothing out.
class _NoNetwork extends HttpOverrides {
  final hosts = <String>{};

  @override
  HttpClient createHttpClient(SecurityContext? context) => _DeadClient(hosts);
}

class _DeadClient implements HttpClient {
  _DeadClient(this._hosts);

  final Set<String> _hosts;

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    _hosts.add(url.host);
    throw const SocketException('no network in this test');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

const _withVideo = Exercise(
  id: 'own.press',
  name: 'My Press',
  source: ExerciseSource.own,
  videoUrl: 'https://youtu.be/dQw4w9WgXcQ',
);

void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  test('the build switch reaches the app', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(videoStillsBuiltInProvider), !_off);
  });

  testWidgets('a build without it asks nobody for a picture, and the video '
      'still opens', (tester) async {
    final network = _NoNetwork();
    final before = HttpOverrides.current;
    HttpOverrides.global = network;
    addTearDown(() => HttpOverrides.global = before);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: ListView(
              children: const [
                ExerciseThumbnail(exercise: _withVideo),
                ExerciseThumbnail(exercise: _withVideo, opensPicture: true),
                ExerciseVideoHeader(exercise: _withVideo),
              ],
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(network.hosts, _off ? isEmpty : {'img.youtube.com'});
    final header = find.byType(ExerciseVideoHeader);
    expect(
      find.descendant(of: header, matching: find.byType(ExercisePlaceholder)),
      _off ? findsOneWidget : findsNothing,
    );
    expect(
      find.descendant(of: header, matching: find.text('Watch video')),
      findsOneWidget,
    );
  });
}
