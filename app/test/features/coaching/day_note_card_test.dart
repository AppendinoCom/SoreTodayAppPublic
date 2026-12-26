import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/data/coaching/day_note_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/coaching/day_note_providers.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/coaching/day_note_card.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

import '../../support/test_database.dart';

final _now = DateTime.utc(2026, 12, 21, 9);
final _wednesday = CalendarDay(2026, 12, 23);

Future<void> _note(AppDatabase db) => db
    .into(db.dayNotes)
    .insert(
      DayNotesCompanion.insert(
        id: 'n1',
        day: _wednesday.toString(),
        body: 'Two more warm-up sets.',
        authorId: 'coach',
        authorName: const Value('Maya'),
        writtenAt: _now,
        updatedAt: _now,
      ),
    );

/// The week's line for the note, as the week plan shows it.
class _Line extends ConsumerWidget {
  const _Line();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(dayNotesOfDayProvider(_wednesday));
    return Scaffold(
      body: Column(children: [for (final n in notes) DayNoteLine(note: n)]),
    );
  }
}

void main() {
  late AppDatabase db;
  setUp(() => db = testDatabase());
  tearDown(() => db.close());

  // Bug 2026-12-21: the sheet kept the note it was opened with, so after
  // "Mark as read" it still offered the button; and the card filled the
  // whole sheet.
  testWidgets('the sheet of a week note says Read once marked', (tester) async {
    await _note(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => _now),
        ],
        child: MaterialApp(
          theme: appTheme(Brightness.light),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const _Line(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('day_note_line_n1')));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('day_note_n1'));
    expect(tester.getSize(card).height, lessThan(300));

    await tester.tap(find.byKey(const ValueKey('day_note_read_n1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('day_note_read_n1')), findsNothing);
    expect(find.text('Read'), findsOneWidget);
    final stored = await DayNoteRepository(db).between(_wednesday, _wednesday);
    expect(stored.single.isRead, isTrue);
  });
}
