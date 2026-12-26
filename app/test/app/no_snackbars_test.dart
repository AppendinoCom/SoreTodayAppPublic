import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Short messages go through the shared notice at the top
/// (`lib/features/common/notice/`), never the stock snackbar at the
/// bottom: it covers the main button and cannot be thrown away.
final _snackbar = RegExp(
  r'\b(SnackBar|SnackBarAction|SnackBarThemeData|MaterialBanner)\b|'
  r'\bScaffoldMessenger\b|'
  r'\b(showSnackBar|hideCurrentSnackBar|clearSnackBars|showMaterialBanner)\(|'
  r'\bsnackBarTheme\b',
);

/// The places in [lines] that use a snackbar.
List<int> snackbarLines(List<String> lines) => [
  for (var i = 0; i < lines.length; i++)
    if (_snackbar.hasMatch(lines[i])) i + 1,
];

void main() {
  test('no snackbar in the app', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final path = file.path.replaceAll(r'\', '/');
      for (final line in snackbarLines(file.readAsLinesSync())) {
        offenders.add('$path:$line');
      }
    }
    expect(offenders, isEmpty, reason: 'Use Notices.of(context) instead.');
  });

  test('the pattern catches snackbars and nothing named like them', () {
    expect(snackbarLines(['SnackBar(content: Text(x))']), [1]);
    expect(snackbarLines(['messenger.showSnackBar(bar);']), [1]);
    expect(snackbarLines(['  ..hideCurrentSnackBar()']), [1]);
    expect(snackbarLines(['snackBarTheme: theme,']), [1]);
    expect(snackbarLines(['action: SnackBarAction(label: l)']), [1]);
    expect(snackbarLines(['ScaffoldMessenger.of(context)']), [1]);
    expect(snackbarLines(['Notices.of(context).show(text);']), isEmpty);
    expect(snackbarLines(['class SnackBarLike {}']), isEmpty);
  });
}
