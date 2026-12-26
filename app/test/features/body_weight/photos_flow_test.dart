import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/progress_photo_repository.dart';
import 'package:soretoday/domain/body/progress_photo.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/body_weight/photo_compare.dart';

import '../../support/free_app.dart';
import '../../support/photo_files.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import 'body_harness.dart';

void main() {
  late AppDatabase db;
  late Directory temp;
  late Directory folder;
  late File shot;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    temp = await Directory.systemTemp.createTemp('photos_test');
    folder = Directory('${temp.path}/progress_photos');
    shot = await File('${temp.path}/shot.JPG').writeAsBytes(onePixelPng);
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  testWidgets('a photo is added with its pose, kept on the phone, deleted', (
    tester,
  ) async {
    final sources = <Object>[];
    await pumpBodyApp(
      tester,
      db,
      photoFolder: folder,
      pickPhoto: (source) async {
        sources.add(source);
        return shot;
      },
    );
    await openBody(tester);
    await tapOn(tester, find.byKey(const Key('body_tab_photos')));
    expect(find.byKey(const Key('photo_privacy')), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );

    await tapOn(tester, find.byKey(const Key('photo_add')));
    await tapOn(tester, find.byKey(const Key('photo_pick')));
    await settleFiles(tester);
    await tapOn(tester, find.byKey(const Key('photo_pose_side')));
    await tester.tap(find.byKey(const Key('photo_save')));
    await settleFiles(tester);

    final photos = await tester.runAsync(
      () => ProgressPhotoRepository(db, () async => folder).all(),
    );
    final photo = photos!.single;
    expect(photo.pose, PhotoPose.side);
    expect(photo.day, CalendarDay.of(trainingNow));
    expect(photo.fileName, 'pp-1.jpg');
    expect(File('${folder.path}/pp-1.jpg').existsSync(), isTrue);
    expect(find.byKey(const Key('photo_pp-1')), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('photo_pp-1')));
    await tapOn(tester, find.byKey(const Key('photo_delete')));
    await tester.tap(find.byKey(const Key('photo_delete_confirm')));
    await settleFiles(tester);
    expect(File('${folder.path}/pp-1.jpg').existsSync(), isFalse);
    expect(find.byKey(const Key('photo_pp-1')), findsNothing);
  });

  testWidgets('two days compare side by side, oldest and latest first', (
    tester,
  ) async {
    final repository = ProgressPhotoRepository(db, () async => folder);
    await tester.runAsync(() async {
      for (final (id, day, pose) in [
        ('a', 1, PhotoPose.front),
        ('b', 3, PhotoPose.front),
        ('c', 4, PhotoPose.back),
      ]) {
        await repository.add(
          id: id,
          source: shot,
          day: CalendarDay(2026, 12, day),
          pose: pose,
          addedAt: DateTime.utc(2026, 12, day),
        );
      }
    });
    await pumpBodyApp(tester, db, photoFolder: folder, dark: true);
    await openBody(tester);
    await tapOn(tester, find.byKey(const Key('body_tab_photos')));
    await tapOn(tester, find.byKey(const Key('photo_compare')));
    expect(find.byType(PhotoCompareScreen), findsOneWidget);
    final before = find.byKey(const Key('compare_before'));
    final after = find.byKey(const Key('compare_after'));
    expect(
      find.descendant(of: before, matching: find.text('Dec 1')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: after, matching: find.text('Yesterday')),
      findsOneWidget,
    );
    // The latest day has no front photo: its back one shows, marked.
    expect(
      find.descendant(of: after, matching: find.text('Back')),
      findsOneWidget,
    );
  });
}
