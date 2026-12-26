import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/common/choices/choice_group.dart';
import 'package:soretoday/features/common/choices/choice_sheet.dart';
import 'package:soretoday/features/common/choices/value_row.dart';
import 'package:soretoday/features/common/option_sheet.dart';

import 'choices_harness.dart';

/// The first page of the sheet: a muscle row that pushes its list, and
/// Done that closes with what is picked.
class _FilterPage extends StatefulWidget {
  const _FilterPage();

  @override
  State<_FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<_FilterPage> {
  var muscles = <String>{};
  var gear = <String>{};

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SheetHeader(
        title: 'Filter',
        trailing: TextButton(
          onPressed: () => closeChoiceSheet(context, (muscles, gear)),
          child: const Text('Done'),
        ),
      ),
      ChoiceGroup(
        children: [
          ValueRow(
            key: const Key('muscle'),
            label: 'Muscle',
            value: muscles.firstOrNull ?? 'Any muscle',
            onTap: () => pushChoiceList<String>(
              context,
              title: 'Muscle',
              backLabel: 'Filter',
              noneLabel: 'Any muscle',
              selected: muscles,
              groups: const [
                SheetOptionGroup([
                  SheetOption('Chest', 'Chest'),
                  SheetOption('Back', 'Back'),
                ]),
              ],
              onChanged: (picked) => setState(() => muscles = picked),
            ),
          ),
          ValueRow(
            key: const Key('gear'),
            label: 'Equipment',
            value: gear.isEmpty ? 'Any' : gear.join(', '),
            onTap: () => pushChoiceList<String>(
              context,
              title: 'Equipment',
              backLabel: 'Filter',
              multiple: true,
              selected: gear,
              groups: const [
                SheetOptionGroup([
                  SheetOption('Dumbbell', 'Dumbbell'),
                  SheetOption('Cable', 'Cable'),
                ]),
              ],
              onChanged: (picked) => setState(() => gear = picked),
            ),
          ),
        ],
      ),
    ],
  );
}

void main() {
  testWidgets('a list pushed inside the sheet picks and comes back', (
    tester,
  ) async {
    Object? result;
    await pumpChoice(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showChoiceSheet<Object>(
            context,
            builder: (context) => const _FilterPage(),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('muscle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('choice_list_back')), findsOneWidget);
    await tester.tap(find.text('Chest'));
    await tester.pumpAndSettle();
    // Back on the first page, which shows the pick.
    expect(find.text('Chest'), findsOneWidget);
    expect(find.byKey(const Key('choice_list_back')), findsNothing);

    await tester.tap(find.byKey(const Key('gear')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dumbbell'));
    await tester.tap(find.text('Cable'));
    await tester.pump();
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('choice_list_back')));
    await tester.pumpAndSettle();
    expect(find.text('Dumbbell, Cable'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    final (muscles, gear) = result! as (Set<String>, Set<String>);
    expect(muscles, {'Chest'});
    expect(gear, {'Dumbbell', 'Cable'});
  });

  testWidgets('at large text the title has the whole width under the '
      'actions', (tester) async {
    await pumpChoice(
      tester,
      const SheetHeader(
        title: 'Elliptical',
        leading: Icon(Icons.sync_alt_rounded, key: Key('lead')),
      ),
      textScale: 3,
    );
    final title = tester.getRect(find.text('Elliptical'));
    expect(
      title.top,
      greaterThanOrEqualTo(
        tester.getRect(find.byKey(const Key('lead'))).bottom,
      ),
    );
    // The whole width of the header, not its middle half.
    final header = tester.getRect(find.byType(SheetHeader));
    expect(title.width, greaterThan(header.width - 20));
  });

  testWidgets('the header keeps its actions at the edges, the title centred', (
    tester,
  ) async {
    await pumpChoice(
      tester,
      SheetHeader(
        title: 'Filter',
        leading: TextButton(onPressed: () {}, child: const Text('Reset')),
        trailing: TextButton(onPressed: () {}, child: const Text('Done')),
      ),
    );
    final header = tester.getRect(find.byType(SheetHeader));
    final done = tester.getRect(find.widgetWithText(TextButton, 'Done'));
    final reset = tester.getRect(find.widgetWithText(TextButton, 'Reset'));
    final title = tester.getCenter(find.text('Filter'));
    expect(header.right - done.right, lessThan(12));
    expect(reset.left - header.left, lessThan(12));
    expect(title.dx, closeTo(header.center.dx, 1));
  });
}
