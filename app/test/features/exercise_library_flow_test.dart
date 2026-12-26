import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_library_service.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/library/exercise_library.dart';
import 'package:soretoday/domain/library/exercise_matching.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/features/common/exercise_placeholder.dart';
import 'package:soretoday/features/exercises/exercise_detail_screen.dart';
import 'package:soretoday/features/exercises/exercise_list_widgets.dart';
import 'package:soretoday/features/exercises/exercise_picker_screen.dart';
import 'package:soretoday/features/exercises/exercise_video_header.dart';

import '../support/exercise_filter.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';

/// A library of five exercises; its bench press is the one the training
/// history calls "Bench Press".
final _library = jsonEncode({
  'version': 'test',
  'exercises': [
    {
      'id': '0025',
      'name': 'Barbell Bench Press',
      'muscles': ['Chest'],
      'secondary': ['Triceps'],
      'equipment': ['barbell'],
      'steps': ['Lie on the bench.', 'Unrack.', 'Lower.', 'Press up.'],
    },
    {
      'id': '0294',
      'name': 'Dumbbell Biceps Curl',
      'muscles': ['Biceps'],
      'equipment': ['dumbbell'],
      'steps': ['Stand tall.', 'Curl.'],
    },
    {
      'id': '0652',
      'name': 'Pull-Up',
      'muscles': ['Lats'],
      'secondary': ['Biceps'],
      'equipment': ['bodyweight', 'pull-up-bar'],
      'steps': ['Hang from the bar.', 'Pull until the chin is over it.'],
    },
    {
      'id': '0241',
      'name': 'Cable Triceps Pushdown',
      'muscles': ['Triceps'],
      'equipment': ['cable'],
      'steps': ['Push the bar down.'],
    },
    {
      'id': '0549',
      'name': 'Kettlebell Swing',
      'muscles': ['Glutes'],
      'equipment': ['kettlebell'],
      'steps': ['Hinge.', 'Swing.'],
    },
  ],
});

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await ExerciseLibraryService(
      db,
      ExerciseRepository(db),
      SettingsRepository(db),
      () async => LibraryMatcher(decodeExerciseLibrary(_library)),
    ).sync();
  });
  tearDown(() => db.close());

  Finder row(String name) => find.widgetWithText(ExerciseListRow, name);

  // A text in the sheet on top.
  Finder inSheet(String text) => find.descendant(
    of: find.byType(BottomSheet).last,
    matching: find.text(text),
  );

  Future<void> openLibrary(WidgetTester tester) async {
    await pumpTrainingApp(tester, db);
    await openExercises(tester);
  }

  testWidgets('the library stands next to the lifter’s exercises, each once', (
    tester,
  ) async {
    await openLibrary(tester);

    // Four of the history and four more of the library: its bench press
    // is the one the lifter already has.
    expect(find.text('8 exercises'), findsOneWidget);
    expect(row('Barbell Bench Press'), findsNothing);
    expect(
      find.descendant(
        of: row('Bench Press'),
        matching: find.textContaining('Chest · Barbell'),
      ),
      findsOneWidget,
    );
    // No video: a drawing stands in for it.
    expect(
      find.descendant(
        of: row('Dumbbell Biceps Curl'),
        matching: find.byType(ExercisePlaceholder),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: row('Dumbbell Biceps Curl'),
        matching: find.text('Biceps · Dumbbells'),
      ),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('the list is filtered by source, equipment and muscle', (
    tester,
  ) async {
    await openLibrary(tester);

    await showScope(tester, 'library');
    expect(find.text('5 exercises'), findsOneWidget);
    expect(row('Bench Press'), findsOneWidget);
    expect(row('Dip'), findsNothing);

    await showScope(tester, 'mine');
    expect(find.text('Nothing found'), findsOneWidget);
    await showScope(tester, 'all');

    // Equipment: several at once, the button says what they give.
    await openFilter(tester);
    expect(inFilter('Show 8 exercises'), findsOneWidget);
    await tapInFilter(tester, const Key('exercise_filter_equipment'));
    await tester.tap(inFilter('Dumbbells'));
    await tester.pumpAndSettle();
    await tester.tap(inFilter('Cable'));
    await tester.pumpAndSettle();
    await tapInFilter(tester, const Key('choice_list_back'));
    expect(inFilter('Dumbbells, Cable'), findsOneWidget);
    await tapInFilter(tester, const Key('exercise_filter_show'));
    expect(find.text('2 exercises'), findsOneWidget);
    expect(find.text('Showing Dumbbells, Cable'), findsOneWidget);
    expect(row('Dumbbell Biceps Curl'), findsOneWidget);
    expect(row('Cable Triceps Pushdown'), findsOneWidget);

    // The muscle list only offers what the other filters leave, and
    // takes several muscles: any of them is found.
    await openFilter(tester);
    await tapInFilter(tester, const Key('exercise_filter_muscle'));
    expect(inFilter('Chest'), findsNothing);
    await tester.tap(inFilter('Triceps'));
    await tester.pumpAndSettle();
    expect(inFilter('Triceps'), findsOneWidget, reason: 'the list stays');
    await tester.tap(inFilter('Biceps'));
    await tester.pumpAndSettle();
    await tapInFilter(tester, const Key('choice_list_back'));
    expect(inFilter('Biceps, Triceps'), findsOneWidget);
    expect(inFilter('Show 2 exercises'), findsOneWidget);
    await tapInFilter(tester, const Key('exercise_filter_muscle'));
    await tester.tap(inFilter('Biceps'));
    await tester.pumpAndSettle();
    await tapInFilter(tester, const Key('choice_list_back'));
    expect(inFilter('Show 1 exercise'), findsOneWidget);
    await filterDone(tester);
    expect(find.text('1 exercise'), findsOneWidget);
    expect(row('Cable Triceps Pushdown'), findsOneWidget);

    // Reset turns every filter off in the sheet; leaving it keeps them.
    await openFilter(tester);
    await tapInFilter(tester, const Key('exercise_filter_reset'));
    expect(inFilter('Show 8 exercises'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('1 exercise'), findsOneWidget);
    await tester.tap(find.byKey(const Key('filter_summary_clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('filter_summary')), findsNothing);
    await closeApp(tester);
  });

  testWidgets('search finds an exercise by a short name', (tester) async {
    await openLibrary(tester);
    await tester.enterText(find.byType(TextField), 'db curl');
    await tester.pumpAndSettle();
    expect(find.byType(ExerciseListRow), findsOneWidget);
    expect(row('Dumbbell Biceps Curl'), findsOneWidget);
    // Results are one list, without headings.
    expect(find.byType(ExerciseSectionTitle), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a library exercise shows how to do it and takes a video link', (
    tester,
  ) async {
    await openLibrary(tester);
    await tester.enterText(find.byType(TextField), 'pull');
    await tester.pumpAndSettle();
    await tester.tap(row('Pull-Up'));
    await tester.pumpAndSettle();

    expect(find.textContaining('How to do it'), findsOneWidget);
    expect(find.textContaining('2 steps'), findsOneWidget);
    expect(find.text('Hang from the bar.'), findsOneWidget);
    expect(find.text('Pull until the chin is over it.'), findsOneWidget);
    expect(find.text('Bodyweight'), findsOneWidget);
    expect(find.text('Pull-up bar'), findsOneWidget);
    expect(find.text('NO VIDEO YET'), findsOneWidget);

    await tester.tap(find.text('Add video link'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('exercise_video_link'));
    await tester.enterText(field, 'nonsense');
    await tester.tap(inSheet('Save'));
    await tester.pumpAndSettle();
    expect(find.text('This does not look like a link'), findsOneWidget);
    await tester.enterText(field, 'youtu.be/abcdefghijk');
    await tester.tap(inSheet('Save'));
    await tester.pumpAndSettle();

    final repository = ExerciseRepository(db);
    var pullUp = (await repository.all())['lib.0652']!;
    expect(pullUp.videoUrl, 'https://youtu.be/abcdefghijk');
    expect(pullUp.source, ExerciseSource.library);
    expect(find.text('NO VIDEO YET'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ExerciseVideoHeader),
        matching: find.text('Watch video'),
      ),
      findsOneWidget,
    );

    // The link is taken away again.
    await tester.tap(find.byTooltip('Video link'));
    await tester.pumpAndSettle();
    await tester.tap(inSheet('Remove link'));
    await tester.pumpAndSettle();
    pullUp = (await repository.all())['lib.0652']!;
    expect(pullUp.videoUrl, isNull);
    expect(find.text('NO VIDEO YET'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('an exercise the lifter knows keeps its steps folded', (
    tester,
  ) async {
    await openLibrary(tester);
    await tester.tap(row('Bench Press'));
    await tester.pumpAndSettle();

    // Its own video stays; the steps came from the library.
    expect(find.text('NO VIDEO YET'), findsNothing);
    expect(find.textContaining('How to do it'), findsOneWidget);
    expect(find.textContaining('4 steps'), findsOneWidget);
    expect(find.text('Lie on the bench.'), findsOneWidget);
    expect(find.text('Press up.'), findsNothing);
    await tester.tap(find.text('Show all (4)'));
    await tester.pumpAndSettle();
    expect(find.text('Press up.'), findsOneWidget);
    await closeApp(tester);
  });

  group('the picker', () {
    /// Opens the picker over the app; what it pops with lands in the
    /// list given back.
    Future<List<String?>> openPicker(WidgetTester tester) async {
      await pumpTrainingApp(tester, db);
      final picked = <String?>[];
      final router = GoRouter.of(tester.element(find.byType(FloatingTabBar)));
      unawaited(router.push<String>(exercisePickerRoute).then(picked.add));
      await tester.pumpAndSettle();
      expect(find.byType(ExercisePickerScreen), findsOneWidget);
      return picked;
    }

    testWidgets('leads with what was trained last and pops with the id', (
      tester,
    ) async {
      final picked = await openPicker(tester);

      expect(find.text('RECENT'), findsOneWidget);
      expect(find.text('OTHER EXERCISES'), findsOneWidget);
      // Trained on the 3rd, the 30th and the 30th; nothing shows twice.
      final recent = tester.getTopLeft(find.text('RECENT')).dy;
      final other = tester.getTopLeft(find.text('OTHER EXERCISES')).dy;
      for (final name in ['Cable Curl', 'Bench Press', 'Back Squat']) {
        expect(find.text(name), findsOneWidget, reason: name);
        final at = tester.getTopLeft(find.text(name)).dy;
        expect(at > recent && at < other, isTrue, reason: name);
      }
      expect(
        tester.getTopLeft(find.text('Cable Curl')).dy,
        lessThan(tester.getTopLeft(find.text('Bench Press')).dy),
      );
      expect(tester.getTopLeft(find.text('Dip')).dy, greaterThan(other));

      await tester.tap(find.text('Dip'));
      await tester.pumpAndSettle();
      expect(picked, ['dip']);
      expect(find.byType(ExercisePickerScreen), findsNothing);
      await closeApp(tester);
    });

    testWidgets('searches and filters like the list', (tester) async {
      final picked = await openPicker(tester);

      await tester.enterText(
        find.byKey(const Key('exercise_picker_search')),
        'pull',
      );
      await tester.pumpAndSettle();
      expect(find.text('RECENT'), findsNothing);
      expect(find.text('Pull-Up'), findsOneWidget);
      expect(find.text('Lats · Bodyweight'), findsOneWidget);
      expect(find.text('Dip'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('exercise_picker_search')),
        '',
      );
      await tester.pumpAndSettle();
      await showScope(tester, 'library');
      expect(find.text('Dip'), findsNothing);
      await pickMuscle(tester, 'Glutes');
      await tester.tap(find.text('Kettlebell Swing'));
      await tester.pumpAndSettle();
      expect(picked, ['lib.0549']);
      await closeApp(tester);
    });

    testWidgets('shows an exercise before it is picked', (tester) async {
      final picked = await openPicker(tester);
      await tester.enterText(
        find.byKey(const Key('exercise_picker_search')),
        'swing',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Exercise details'));
      await tester.pumpAndSettle();
      expect(find.byType(ExerciseDetailScreen), findsOneWidget);
      expect(find.text('Hinge.'), findsOneWidget);
      expect(picked, isEmpty);
      await closeApp(tester);
    });

    testWidgets('makes an exercise that is missing and picks it', (
      tester,
    ) async {
      final picked = await openPicker(tester);
      await tester.enterText(
        find.byKey(const Key('exercise_picker_search')),
        'Zercher carry',
      );
      await tester.pumpAndSettle();
      expect(find.text('Nothing found'), findsOneWidget);
      await tester.tap(find.text('Create “Zercher carry”'));
      await tester.pumpAndSettle();

      // The form opens with the name typed.
      expect(inSheet('Zercher carry'), findsOneWidget);
      await tester.tap(inSheet('Save'));
      await tester.pumpAndSettle();

      final mine = (await ExerciseRepository(
        db,
      ).all()).values.singleWhere((exercise) => exercise.isCustom);
      expect(mine.name, 'Zercher carry');
      expect(picked, [mine.id]);
      expect(find.byType(ExercisePickerScreen), findsNothing);
      await closeApp(tester);
    });
  });
}
