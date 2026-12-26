import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/choices/tile_grid.dart';

import 'choices_harness.dart';

const _items = [
  TileGridItem(
    value: 'run',
    label: 'Run',
    icon: Icon(Icons.directions_run_rounded),
    key: Key('tile_run'),
  ),
  TileGridItem(
    value: 'ride',
    label: 'Ride',
    icon: Icon(Icons.pedal_bike_rounded),
    key: Key('tile_ride'),
  ),
  TileGridItem(
    value: 'hard',
    label: 'Loadable dumbbell handles',
    icon: Icon(Icons.fitness_center_rounded),
    key: Key('tile_hard'),
  ),
  TileGridItem(
    value: 'swim',
    label: 'Swim',
    icon: Icon(Icons.pool_rounded),
    key: Key('tile_swim'),
  ),
];

class _Pick extends StatefulWidget {
  const _Pick({this.multiple = false});

  final bool multiple;

  @override
  State<_Pick> createState() => _PickState();
}

class _PickState extends State<_Pick> {
  var picked = <String>{'run'};

  @override
  Widget build(BuildContext context) => TileGrid<String>(
    items: _items,
    selected: picked,
    multiple: widget.multiple,
    onTap: (value) => setState(() {
      if (!widget.multiple) {
        picked = {value};
      } else if (!picked.remove(value)) {
        picked.add(value);
      }
    }),
  );
}

void main() {
  testWidgets('one choice: a tap moves the pick', (tester) async {
    await pumpChoice(tester, const _Pick());
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byKey(const Key('tile_run'))),
      matchesSemantics(
        label: 'Run',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byKey(const Key('tile_swim')));
    await tester.pump();
    expect(
      tester.getSemantics(find.byKey(const Key('tile_swim'))),
      matchesSemantics(
        label: 'Swim',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('tile_run'))),
      matchesSemantics(
        label: 'Run',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('several choices show a tick on each', (tester) async {
    await pumpChoice(tester, const _Pick(multiple: true));
    await tester.tap(find.byKey(const Key('tile_ride')));
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
  });

  testWidgets('tiles of a row are equally tall', (tester) async {
    await pumpChoice(tester, const _Pick());
    final run = tester.getRect(find.byKey(const Key('tile_run')));
    final hard = tester.getRect(find.byKey(const Key('tile_hard')));
    expect(run.height, hard.height);
    expect(run.top, hard.top);
  });

  testWidgets('a muted tile is quieter and still starts', (tester) async {
    String? started;
    await pumpChoice(
      tester,
      TileGrid<String>(
        items: const [
          TileGridItem(value: 'run', label: 'Run', icon: Icon(Icons.abc)),
          TileGridItem(
            value: 'row',
            label: 'Rower',
            icon: Icon(Icons.rowing_rounded),
            muted: true,
          ),
        ],
        onTap: (v) => started = v,
      ),
    );
    Color? colorOf(String label) =>
        tester.widget<Text>(find.text(label)).style?.color;
    expect(colorOf('Rower'), isNot(colorOf('Run')));
    await tester.tap(find.text('Rower'));
    expect(started, 'row');
  });

  testWidgets('an action grid marks nothing', (tester) async {
    String? started;
    await pumpChoice(
      tester,
      TileGrid<String>(items: _items, onTap: (v) => started = v),
    );
    await tester.tap(find.text('Ride'));
    expect(started, 'ride');
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
  });

  test('columns drop as the text grows', () {
    expect(TileGrid.columnsFor(3, 1), 3);
    expect(TileGrid.columnsFor(3, 2), 2);
    expect(TileGrid.columnsFor(3, 3.1), 1);
  });

  for (final brightness in Brightness.values) {
    testWidgets('fits at the largest text, ${brightness.name}', (tester) async {
      await pumpChoice(
        tester,
        const _Pick(),
        textScale: 3.1,
        brightness: brightness,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a short label is centred in its tile like a long one', (
    tester,
  ) async {
    await pumpChoice(tester, const _Pick());
    for (final (key, label) in [
      ('tile_run', 'Run'),
      ('tile_hard', 'Loadable dumbbell handles'),
    ]) {
      final tile = tester.getCenter(find.byKey(Key(key)));
      final text = tester.getCenter(find.text(label));
      expect(text.dx, closeTo(tile.dx, 1), reason: label);
    }
  });
}
