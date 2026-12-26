import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/common/notice/notice.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

const _text = 'Skull Crusher removed';

/// An app with the notice host, as `SoreTodayApp` has it, and a button
/// that runs [onTap] with a context under the navigator.
Widget _app(void Function(BuildContext context) onTap, {bool host = true}) =>
    MaterialApp(
      theme: appTheme(Brightness.light),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: host ? (context, child) => NoticeHost(child: child!) : null,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              key: const Key('fire'),
              onPressed: () => onTap(context),
              child: const Text('Fire'),
            ),
          ),
          bottomNavigationBar: FilledButton(
            key: const Key('primary'),
            onPressed: () {},
            child: const Text('Save'),
          ),
        ),
      ),
    );

Future<void> _fire(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('fire')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('appears at the top, clear of the main button', (tester) async {
    await tester.pumpWidget(_app((c) => Notices.of(c).show(_text)));
    await _fire(tester);
    final bubble = tester.getRect(find.text(_text));
    expect(bubble.top, greaterThanOrEqualTo(kToolbarHeight));
    final primary = tester.getRect(find.byKey(const Key('primary')));
    expect(bubble.bottom, lessThan(primary.top));
  });

  testWidgets('a swipe up or sideways throws it away', (tester) async {
    await tester.pumpWidget(_app((c) => Notices.of(c).show(_text)));
    await _fire(tester);
    await tester.drag(find.text(_text), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);

    await _fire(tester);
    await tester.drag(find.text(_text), const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);
  });

  testWidgets('a short drag or one down springs back', (tester) async {
    await tester.pumpWidget(_app((c) => Notices.of(c).show(_text)));
    await _fire(tester);
    await tester.timedDrag(
      find.text(_text),
      const Offset(0, 60),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    await tester.timedDrag(
      find.text(_text),
      const Offset(-20, -8),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(find.text(_text), findsOneWidget);
  });

  testWidgets('goes on its own; with Undo it stays longer', (tester) async {
    await tester.pumpWidget(_app((c) => Notices.of(c).show(_text)));
    await _fire(tester);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);

    await tester.pumpWidget(
      _app((c) => Notices.of(c).undo(_text, onUndo: () {})),
    );
    await _fire(tester);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text(_text), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);
  });

  testWidgets('an error stays until closed', (tester) async {
    await tester.pumpWidget(_app((c) => Notices.of(c).error(_text)));
    await _fire(tester);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text(_text), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notice_close')));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);
  });

  testWidgets('a plain notice has no close mark', (tester) async {
    await tester.pumpWidget(_app((c) => Notices.of(c).show(_text)));
    await _fire(tester);
    expect(find.byKey(const ValueKey('notice_close')), findsNothing);
  });

  testWidgets('a new notice replaces the one shown, Undo and all', (
    tester,
  ) async {
    var count = 0;
    var undone = 0;
    await tester.pumpWidget(
      _app((c) {
        count++;
        Notices.of(c).undo('Removed $count', onUndo: () => undone++);
      }),
    );
    await _fire(tester);
    await _fire(tester);
    expect(find.text('Removed 1'), findsNothing);
    expect(find.text('Removed 2'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
  });

  testWidgets('Undo runs its step and takes the notice away', (tester) async {
    var undone = false;
    await tester.pumpWidget(
      _app((c) => Notices.of(c).undo(_text, onUndo: () => undone = true)),
    );
    await _fire(tester);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, isTrue);
    expect(find.text(_text), findsNothing);
  });

  testWidgets('a notice from a bottom sheet shows over it', (tester) async {
    var undone = false;
    await tester.pumpWidget(
      _app(
        (context) => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (sheet) => SizedBox.expand(
            child: Center(
              child: TextButton(
                key: const Key('in_sheet'),
                onPressed: () =>
                    Notices.of(sheet).undo(_text, onUndo: () => undone = true),
                child: const Text('Remove'),
              ),
            ),
          ),
        ),
      ),
    );
    await _fire(tester);
    await tester.tap(find.byKey(const Key('in_sheet')));
    await tester.pumpAndSettle();
    // The topmost thing under the Undo button is the notice, not the sheet.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, isTrue);
  });

  testWidgets('a notice stays when the page that raised it closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (context) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (page) => Scaffold(
              body: Center(
                child: TextButton(
                  key: const Key('delete'),
                  onPressed: () {
                    Notices.of(page).undo(_text, onUndo: () {});
                    Navigator.of(page).pop();
                  },
                  child: const Text('Delete'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _fire(tester);
    await tester.tap(find.byKey(const Key('delete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete')), findsNothing);
    expect(find.text(_text), findsOneWidget);
  });

  testWidgets('with a screen reader, a notice with Undo waits', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(accessibleNavigation: true),
        child: _app((c) => Notices.of(c).undo(_text, onUndo: () {})),
      ),
    );
    await _fire(tester);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text(_text), findsOneWidget);
    expect(find.byKey(const ValueKey('notice_close')), findsOneWidget);
  });

  testWidgets('with reduced motion it appears at once', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _app((c) => Notices.of(c).show(_text)),
      ),
    );
    await tester.tap(find.byKey(const Key('fire')));
    await tester.pump();
    await tester.pump();
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(of: find.text(_text), matching: find.byType(FadeTransition))
          .first,
    );
    expect(fade.opacity.value, 1);
  });

  testWidgets('without a host it still shows, in the overlay', (tester) async {
    await tester.pumpWidget(
      _app((c) => Notices.of(c).show(_text), host: false),
    );
    await _fire(tester);
    expect(find.text(_text), findsOneWidget);
  });
}
