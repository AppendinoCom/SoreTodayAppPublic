import 'dart:io';
import 'dart:ui';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Lets the lifter choose a JSON file and returns its text; `null` if they
/// changed their mind.
final pickDataFileProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JSON',
          extensions: ['json'],
          mimeTypes: ['application/json'],
          uniformTypeIdentifiers: ['public.json'],
        ),
      ],
    );
    return file?.readAsString();
  },
);

/// Where a backup is written before it is handed to the share sheet.
final backupDirectoryProvider = Provider<Future<Directory> Function()>(
  (ref) => getTemporaryDirectory,
);

/// Hands a file to the system's share sheet. [origin] is where the sheet
/// points on a tablet.
final shareFileProvider = Provider<Future<void> Function(File, {Rect? origin})>(
  (ref) =>
      (file, {origin}) => SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: mimeTypeOf(file.path))],
          sharePositionOrigin: origin,
        ),
      ),
);

/// The type the share sheet is told a file of [path] is.
String mimeTypeOf(String path) => switch (path.split('.').last.toLowerCase()) {
  'csv' => 'text/csv',
  'zip' => 'application/zip',
  _ => 'application/json',
};
