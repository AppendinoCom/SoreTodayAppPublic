import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Menus that drop down from the button or field they were opened from
/// (the corner of an app bar, a card's `⋯`, a dropdown) are hard to reach
/// and look out of place. A menu opens from the bottom instead:
/// `showActionSheet` / `ActionSheetButton` for actions, `pickOne` /
/// `showOptionSheet` for choosing a value. Only the files below may still
/// use one, each for its reason.
const _allowed = {
  // Progress → Body is being reworked by another session; its month
  // picker is to be converted there.
  'lib/features/body_weight/photo_compare.dart': 'month picker, to convert',
};

final _popup = RegExp(
  r'\b(PopupMenuButton|PopupMenuItem|MenuAnchor|DropdownButton|'
  r'DropdownButtonFormField|DropdownMenu|CupertinoContextMenu)\b|'
  r'\bshowMenu(<\w+>)?\(',
);

void main() {
  test('no popup menus outside the allowed files', () {
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.contains('/generated/'));
    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/');
      if (_allowed.containsKey(path)) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trimLeft();
        if (line.startsWith('//')) continue;
        if (_popup.hasMatch(line)) offenders.add('$path:${i + 1}');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'Open menus from the bottom: showActionSheet or pickOne.',
    );
  });

  test('the pattern catches popup menus and nothing named like them', () {
    expect(_popup.hasMatch('PopupMenuButton<int>('), isTrue);
    expect(_popup.hasMatch('  PopupMenuItem(value: 1)'), isTrue);
    expect(_popup.hasMatch('MenuAnchor('), isTrue);
    expect(_popup.hasMatch('DropdownButtonFormField<int?>('), isTrue);
    expect(_popup.hasMatch('await showMenu<int>('), isTrue);
    expect(_popup.hasMatch('showMenu('), isTrue);
    expect(_popup.hasMatch('showActionSheet('), isFalse);
    expect(_popup.hasMatch('PlansMenu('), isFalse);
    expect(_popup.hasMatch('showMenuSheet('), isFalse);
  });
}
