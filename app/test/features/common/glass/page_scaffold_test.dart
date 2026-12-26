import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/common/glass/glass.dart';

import '../../../support/duo.dart';

/// A page pushed on another one, with an icon button, a button with words
/// and a field.
Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme(Brightness.light),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PageScaffold(
                appBar: GlassAppBar(
                  title: const Text('Title'),
                  actions: [
                    IconButton(onPressed: () {}, icon: const Icon(Icons.edit)),
                    TextButton(onPressed: () {}, child: const Text('Save')),
                  ],
                ),
                body: const Column(children: [TextField(), Text('Content')]),
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  final rail = find.byKey(const ValueKey('page_rail'));
  Finder onRail(Finder what) => find.descendant(of: rail, matching: what);

  for (final posture in [Posture.closed, Posture.openLying]) {
    testWidgets('${posture.name}: the way back and the icons stand on the '
        'rail, words stay in the header', (tester) async {
      await fold(tester, posture);
      await _open(tester);

      expect(onRail(find.byType(BackButton)), findsOneWidget);
      expect(onRail(find.byIcon(Icons.edit)), findsOneWidget);
      expect(onRail(find.text('Save')), findsNothing);
      expect(find.text('Save'), findsOneWidget);
      final back = tester.getCenter(find.byType(BackButton));
      final edit = tester.getCenter(find.byIcon(Icons.edit));
      expect(back.dx, posture.size.width - 48);
      expect(edit.dx, back.dx);
      expect(edit.dy, greaterThan(back.dy));

      // Nothing of the page lies in the system's strip.
      for (final part in [find.text('Save'), find.byType(TextField)]) {
        expect(
          tester.getRect(part).right,
          lessThanOrEqualTo(posture.contentRight),
        );
      }

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });
  }

  for (final posture in [Posture.openUpright, Posture.iPhone]) {
    testWidgets('${posture.name}: everything stays in the header', (
      tester,
    ) async {
      await fold(tester, posture);
      await _open(tester);

      expect(rail, findsNothing);
      expect(tester.getCenter(find.byType(BackButton)).dx, lessThan(60));
      expect(find.byIcon(Icons.edit), findsOneWidget);
    });
  }

  testWidgets('what is being typed survives folding', (tester) async {
    await fold(tester, Posture.closed);
    await _open(tester);
    await tester.enterText(find.byType(TextField), 'half a sent');

    for (final posture in [
      Posture.openUpright,
      Posture.openLying,
      Posture.closed,
    ]) {
      await fold(tester, posture);
      expect(find.text('half a sent'), findsOneWidget, reason: posture.name);
    }
  });
}
