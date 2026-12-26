import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/features/common/glass/glass.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

const _statusBar = 47.0;
const _slimBar = 44.0;

/// A tab with a large title, a pinned bar with one button, and [rows]
/// rows under it.
class _Tab extends StatefulWidget {
  const _Tab({required this.rows, required this.onTap});

  final int rows;
  final VoidCallback onTap;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  var _query = 0;

  @override
  Widget build(BuildContext context) => TabScaffold.collapsing(
    title: 'Things',
    body: Builder(
      builder: (context) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
            sliver: const SliverToBoxAdapter(child: SizedBox(height: 64)),
          ),
          PinnedFilterBar(
            key: const Key('bar'),
            resetKey: _query,
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      key: const Key('narrow'),
                      onPressed: () => setState(() => _query++),
                      child: const Text('Narrow'),
                    ),
                  ),
                  TextButton(
                    key: const Key('filter'),
                    onPressed: widget.onTap,
                    child: const Text('Filter'),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: widget.rows,
            itemBuilder: (context, index) =>
                SizedBox(height: 56, child: Text('Row $index')),
          ),
          const PinnedBarRoom(),
        ],
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: _statusBar * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme(Brightness.light),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _barBox => find
    .descendant(of: find.byKey(const Key('bar')), matching: find.byType(Stack))
    .first;

double _barTop(WidgetTester tester) => tester.getTopLeft(_barBox).dy;

bool _joined(WidgetTester tester) =>
    BarJoin.of(tester.element(find.byKey(const Key('bar'))))!.value;

void main() {
  testWidgets('scrolls up under the title, then stays at the top', (
    tester,
  ) async {
    var taps = 0;
    await _pump(tester, _Tab(rows: 80, onTap: () => taps++));
    final resting = _barTop(tester);
    expect(resting, _statusBar + 64);
    expect(_joined(tester), isFalse);

    await tester.drag(find.text('Row 2'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Row 2'), findsNothing);
    final pinned = _barTop(tester);
    expect(pinned, _statusBar + _slimBar);
    expect(_joined(tester), isTrue);

    await tester.tap(find.byKey(const Key('filter')));
    expect(taps, 1);

    // Further on, it stays put.
    await tester.drag(find.text('Row 45'), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(_barTop(tester), pinned);

    // Back at the top it rests where it was, clear again.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 6000));
    await tester.pumpAndSettle();
    expect(_barTop(tester), resting);
    expect(_joined(tester), isFalse);
  });

  testWidgets('a new search takes the list back to its start, bar kept', (
    tester,
  ) async {
    await _pump(tester, _Tab(rows: 80, onTap: () {}));
    await tester.drag(find.text('Row 2'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final pinned = _barTop(tester);

    await tester.tap(find.byKey(const Key('narrow')));
    await tester.pumpAndSettle();
    expect(_barTop(tester), pinned);
    final bottomOfBar = tester.getBottomLeft(_barBox).dy;
    expect(tester.getTopLeft(find.text('Row 0')).dy, bottomOfBar);
  });

  testWidgets('a short list still lets the bar stay pinned', (tester) async {
    await _pump(tester, _Tab(rows: 2, onTap: () {}));
    final resting = _barTop(tester);
    await tester.drag(find.text('Row 0'), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(resting, greaterThan(_statusBar + _slimBar));
    expect(_barTop(tester), _statusBar + _slimBar);
    expect(find.text('Row 0'), findsOneWidget);
  });

  testWidgets('in a sheet it stays under the drag handle', (tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (context) => SizedBox(
                  height: 500,
                  child: CustomScrollView(
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: 80)),
                      const PinnedFilterBar(
                        key: Key('bar'),
                        child: SizedBox(
                          height: 44,
                          child: Text('Week 1', key: Key('filter')),
                        ),
                      ),
                      SliverList.builder(
                        itemCount: 40,
                        itemBuilder: (context, index) =>
                            SizedBox(height: 56, child: Text('Day $index')),
                      ),
                    ],
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final sheetTop = tester.getTopLeft(find.byType(CustomScrollView)).dy;
    await tester.drag(find.text('Day 2'), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Day 2'), findsNothing);
    expect(_barTop(tester), sheetTop);
  });
}
