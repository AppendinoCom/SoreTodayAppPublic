import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// iPhone Duo keeps its camera and clock at the side of the window. The
/// frame of a page ([PageScaffold]) and a sheet's safe area keep the app
/// out of there; a bare one would put its content under the camera.
const _frames = {
  'lib/features/common/glass/page_scaffold.dart',
  'lib/features/shell/home_shell.dart',
};

final _bareScaffold = RegExp(r'(?<![\w.])Scaffold\(');
final _sheet = RegExp(r'showModalBottomSheet(<[^(]*>)?\(');

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  test('every page stands in a PageScaffold', () {
    expect([
      for (final file in files)
        if (!_frames.contains(file.path) &&
            _bareScaffold.hasMatch(file.readAsStringSync()))
          file.path,
    ], isEmpty);
  });

  test('every sheet keeps to the safe area', () {
    expect([
      for (final file in files)
        for (final call in _sheet.allMatches(file.readAsStringSync()))
          if (!_argumentsOf(
            file.readAsStringSync(),
            call.end - 1,
          ).contains('useSafeArea: true'))
            file.path,
    ], isEmpty);
  });
}

/// The text between the bracket at [open] and the one that closes it.
String _argumentsOf(String source, int open) {
  var depth = 0;
  for (var i = open; i < source.length; i++) {
    if (source[i] == '(') depth++;
    if (source[i] == ')' && --depth == 0) return source.substring(open, i);
  }
  return source.substring(open);
}
