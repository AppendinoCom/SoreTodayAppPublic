import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/cardio/cardio_block.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_template.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/features/cardio/cardio.dart';
import 'package:soretoday/features/common/notice/notice.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  const plain = Slot(
    id: 'cardio',
    exerciseId: 'lib.0685',
    inputMode: SetInputMode.distance,
    note: 'Flat route',
    sets: [PlannedSet(type: SetType.working, seconds: 1200)],
  );

  Future<List<Slot>> pump(WidgetTester tester, Slot slot) async {
    final changes = <Slot>[];
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => NoticeHost(child: child!),
          home: Scaffold(
            body: SingleChildScrollView(
              child: SlotSessionBuilder(slot: slot, onChanged: changes.add),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return changes;
  }

  testWidgets('a plain cardio set opens as a steady block and an added '
      'interval set is written back as marked sets', (tester) async {
    final changes = await pump(tester, plain);
    expect(find.text('20:00 · Zone 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('builder_add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('builder_add_interval')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('block_done')));
    await tester.pumpAndSettle();

    final slot = changes.last;
    expect(slot.note, 'Flat route');
    expect(slot.id, 'cardio');
    final blocks = blocksOfSets(slot.sets);
    expect(blocks.length, 2);
    expect((blocks.last as IntervalBlock).rounds, 8);
    expect(slot.sets.where((s) => s.cardio?.block == 1).length, 15);
  });

  testWidgets('an interval session reopens as its interval set', (
    tester,
  ) async {
    final built = slotWithBlocks(plain, [
      newIntervalBlock().copyWith(rounds: 7),
    ]);
    await pump(tester, built);
    expect(find.text('7 × 0:30 / 0:30 · Zones 4–5'), findsOneWidget);
  });
}
