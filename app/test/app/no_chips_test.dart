import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Chips wrap onto a second line and hide what is picked, so selectors use
/// the shared pieces in `lib/features/common/choices/` instead. Only the
/// folders below may still use them, each for its reason.
const _allowed = {
  // The live workout screen is out of scope of the selector work.
  'lib/features/workout/': 'live workout screen, not part of this pass',
};

final _chip = RegExp(
  r'\b(ChoiceChip|FilterChip|InputChip|ActionChip|RawChip)(\.\w+)?\(|\bChip\(',
);

/// Home-made pills: a `FilterPill` used to pick, or a `Wrap` of options
/// that each say whether they are selected. They wrap like chips do.
final _pill = RegExp(r'\bFilterPill\(');
final _wrap = RegExp(r'\bWrap\(');
final _selects = RegExp(r'\b(isSelected|selected)\s*:');

/// How far below a `Wrap(` its options are looked for.
const _wrapReach = 25;

/// Where a home-made pill row may stay, each for its reason.
const _pillsAllowed = {
  ..._allowed,
  // The pill itself.
  'lib/features/common/stats/stats_widgets.dart': 'defines FilterPill',
  // A palette of colour swatches, not a row of words.
  'lib/features/common/choices/choice_scale_editor.dart': 'colour swatches',
  // Add-a-set-type buttons, never selected: actions, not a selector.
  'lib/features/program/editor/slot_sheet.dart': 'add buttons',
  // This week / last week / 4 weeks / custom range: still to convert.
  'lib/features/history/insights/muscle_volume_screen.dart': 'to convert',
};

/// The places in [lines] that build a home-made pill selector.
List<int> pillLines(List<String> lines) => [
  for (var i = 0; i < lines.length; i++)
    if (_pill.hasMatch(lines[i]) ||
        (_wrap.hasMatch(lines[i]) &&
            lines
                .skip(i)
                .take(_wrapReach)
                .any((line) => _selects.hasMatch(line))))
      i + 1,
];

void main() {
  test('no chips outside the allowed folders', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/');
      if (_allowed.keys.any(path.startsWith)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_chip.hasMatch(lines[i])) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty, reason: 'Use a selector from common/choices.');
  });

  test('no home-made pill selectors outside the allowed files', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = file.path.replaceAll(r'\', '/');
      if (_pillsAllowed.keys.any(path.startsWith)) continue;
      for (final line in pillLines(file.readAsLinesSync())) {
        offenders.add('$path:$line');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'Use a value row, stepper, segmented picker or tile grid.',
    );
  });

  test('the pill pattern catches pills and a wrap of selected options', () {
    expect(pillLines(['FilterPill(']), [1]);
    expect(pillLines(['Wrap(', '  children: [', '    Opt(isSelected: on),']), [
      1,
    ]);
    expect(
      pillLines(['Wrap(', '  children: [InfoPill(label)],', ')']),
      isEmpty,
    );
    expect(pillLines(['FilterPillLabel(']), isEmpty);
  });

  test('the pattern catches chips and nothing named like them', () {
    expect(_chip.hasMatch('ChoiceChip('), isTrue);
    expect(_chip.hasMatch('  child: Chip('), isTrue);
    expect(_chip.hasMatch('FilterChip.elevated('), isTrue);
    expect(_chip.hasMatch('ChoiceChipLabel('), isFalse);
    expect(_chip.hasMatch('MenuChip('), isFalse);
  });
}
