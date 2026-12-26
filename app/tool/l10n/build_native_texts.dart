/// Writes the texts the app needs outside Flutter from the ARB files, so
/// that every text is translated in one place: the watch and the lock
/// screen (Swift), the iOS permission texts and the Android resources.
///
/// Run in `app/` after a change of `lib/l10n/*.arb`:
///
///     dart tool/l10n/build_native_texts.dart
library;

import 'dart:convert';
import 'dart:io';

import 'native_texts.dart';

void main() {
  final arbs = readArbs(Directory('lib/l10n'));
  for (final MapEntry(key: path, value: content) in nativeFiles(arbs).entries) {
    File(path)
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }
  stdout.writeln('Native texts written in ${arbs.keys.join(', ')}.');
}

/// The ARB files of [directory] by language code, English first.
Map<String, Map<String, Object?>> readArbs(Directory directory) {
  final name = RegExp(r'app_(\w+)\.arb$');
  final files = {
    for (final file in directory.listSync().whereType<File>())
      ?name.firstMatch(file.path)?.group(1): file,
  };
  final codes = files.keys.toList()..sort();
  return {
    for (final code in ['en', ...codes.where((code) => code != 'en')])
      code: (jsonDecode(files[code]!.readAsStringSync()) as Map)
          .cast<String, Object?>(),
  };
}
