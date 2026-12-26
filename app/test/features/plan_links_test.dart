import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/routine_folder_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/data/sharing/shared_plan_reader.dart';
import 'package:soretoday/data/sharing/sharing_providers.dart';
import 'package:soretoday/domain/export/plan_file.dart';
import 'package:soretoday/domain/export/share_link.dart';
import 'package:soretoday/domain/export/shared_plan.dart';
import 'package:soretoday/domain/model/routine.dart';

import 'package:soretoday/data/sharing/shares_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/common/exercise_video.dart';
import 'package:soretoday/features/program/sharing/my_links_page.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../support/file_transfer_app.dart';
import '../support/plan_builders.dart';
import '../support/test_database.dart';
import '../support/workouts_nav.dart';

const _page = 'http://localhost:5173/p/x48y3k2f9q';

SharedPlan _shared() => SharedPlan.fromJson({
  'name': 'Home',
  'author_name': 'Demo Lifter',
  'summary': {'weeks': 0},
  'plan': jsonDecode(
    File('../fixtures/plan-files/routines-folder.json').readAsStringSync(),
  ),
  'exercises': <String, Object?>{},
});

void main() {
  late AppDatabase db;
  final opened = <ShareLink>[];

  setUp(() {
    db = testDatabase();
    opened.clear();
  });
  tearDown(() => db.close());

  Future<FileTransferApp> openRoutines(
    WidgetTester tester, {
    Object? failure,
    List<Override> more = const [],
  }) async {
    await RoutineRepository(db).save(
      Routine(
        id: 'r.upper',
        name: 'Upper',
        slots: [planSlot('s', exercise: 'lib.0025')],
      ),
      at: fileTestNow,
    );
    final harness = FileTransferApp(
      tester,
      db,
      overrides: [
        sharedPlanReaderProvider.overrideWithValue((link) async {
          opened.add(link);
          if (failure != null) throw failure;
          return _shared();
        }),
        ...more,
      ],
    );
    await harness.pump();
    await openRoutinesPage(tester);
    return harness;
  }

  Future<void> openLink(FileTransferApp harness, String text) async {
    await harness.tap(find.byKey(const ValueKey('plans_menu')));
    await harness.tap(find.text('Open a link'));
    await harness.tester.enterText(
      find.byKey(const ValueKey('paste_link_field')),
      text,
    );
    await harness.tester.pumpAndSettle();
    await harness.tap(find.byKey(const ValueKey('paste_link_open')));
  }

  testWidgets('a pasted link shows the plan, and Add files it in its folder', (
    tester,
  ) async {
    final harness = await openRoutines(tester);
    await openLink(harness, _page);
    expect(opened.single.page.toString(), _page);
    expect(find.text('Home'), findsWidgets);
    expect(find.textContaining('By Demo Lifter'), findsOneWidget);

    await harness.tap(find.byKey(const ValueKey('shared_plan_add')));
    final plan = _shared().plan;
    final shelf = await RoutineFolderRepository(db).shelf();
    expect(shelf.folders.single.name, 'Home');
    expect(shelf.routinesIn(plan.routineFolders.single.id), [
      for (final entry in plan.routines) entry.routine.id,
    ]);
  });

  testWidgets('a shared plan can be reported by e-mail, with its link', (
    tester,
  ) async {
    final sent = <Uri>[];
    var hasMail = true;
    final harness = await openRoutines(
      tester,
      more: [
        openLinkProvider.overrideWithValue((link) async {
          sent.add(link);
          return hasMail;
        }),
      ],
    );
    await openLink(harness, _page);
    // It stands under the days, which are built as the list gets there.
    final report = find.byKey(const ValueKey('shared_plan_report'));
    await tester.dragUntilVisible(
      report,
      find.byKey(const ValueKey('shared_link_page')),
      const Offset(0, -200),
    );
    await harness.tap(report);
    final mail = sent.single;
    expect(mail.scheme, 'mailto');
    expect(mail.path, 'contact@soretoday.app');
    expect(Uri.decodeComponent(mail.query), contains(_page));
    expect(mail.query, isNot(contains('+')));

    hasMail = false;
    await harness.tap(report);
    expect(
      find.text('No mail app here. Write to contact@soretoday.app'),
      findsOneWidget,
    );
  });

  testWidgets('what is not a link is refused before anything is asked', (
    tester,
  ) async {
    final harness = await openRoutines(tester);
    await openLink(harness, 'https://example.com/library');
    expect(find.text('This is not a link to a shared plan.'), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('a revoked link says so', (tester) async {
    final harness = await openRoutines(
      tester,
      failure: const SharedLinkFailure(SharedLinkProblem.gone),
    );
    await openLink(harness, _page);
    expect(find.textContaining('This link no longer works'), findsOneWidget);
  });

  testWidgets('without an account a link is explained and the file offered', (
    tester,
  ) async {
    final harness = await openRoutines(tester);
    await harness.tap(find.byKey(const ValueKey('plans_menu')));
    await harness.tap(find.text('Link to routines'));
    // The picker's button says what happens: a link, not a file.
    await harness.tap(find.text('Link 1 routine'));
    expect(find.textContaining('Links live on a server'), findsOneWidget);
    await harness.tap(find.byKey(const ValueKey('link_share_file')));
    await harness.settle(() => harness.shared.isNotEmpty);
    expect(
      decodePlanFile(harness.shared.single.readAsStringSync()).routines,
      hasLength(1),
    );
  });

  testWidgets('a folder without an account offers its routines as a file', (
    tester,
  ) async {
    final folders = RoutineFolderRepository(db);
    await folders.create('f.home', 'Home', at: fileTestNow);
    final harness = await openRoutines(tester);
    await folders.save(
      (await folders.shelf()).moveToFolder('r.upper', 'f.home'),
    );
    await tester.pumpAndSettle();
    await harness.tap(find.byTooltip('Folder options'));
    await harness.tap(find.text('Share link'));
    expect(find.textContaining('Links live on a server'), findsOneWidget);
    await harness.tap(find.byKey(const ValueKey('link_share_file')));
    await harness.settle(() => harness.shared.isNotEmpty);
    final plan = decodePlanFile(harness.shared.single.readAsStringSync());
    expect([for (final r in plan.routines) r.routine.id], ['r.upper']);
  });

  // The group under the title repeated "My links"; it counts them now.
  testWidgets('My links counts the links under its title', (tester) async {
    PublicLink link(String id, String name) => PublicLink(
      id: id,
      url: 'http://localhost:5173/p/$id',
      name: name,
      isProgram: false,
      listed: true,
      updatedAt: DateTime.utc(2026, 12, 21),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MyLinkList(links: [link('a1', 'Home'), link('b2', 'Extras')]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 links'), findsOneWidget);
    expect(find.text('My links'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });
}
