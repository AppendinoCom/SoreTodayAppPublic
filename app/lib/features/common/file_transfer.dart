import 'dart:io';
import 'dart:ui';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// The kinds of file the app takes in.
enum TextFileKind { csv, json }

const _typeGroups = {
  TextFileKind.csv: XTypeGroup(
    label: 'CSV',
    extensions: ['csv', 'txt'],
    mimeTypes: ['text/csv', 'text/comma-separated-values', 'text/plain'],
    uniformTypeIdentifiers: [
      'public.comma-separated-values-text',
      'public.plain-text',
    ],
  ),
  TextFileKind.json: XTypeGroup(
    label: 'JSON',
    extensions: ['json'],
    mimeTypes: ['application/json'],
    uniformTypeIdentifiers: ['public.json'],
  ),
};

/// Lets the lifter choose a file of a kind with the system's picker and
/// returns its text; `null` if they changed their mind.
final pickTextFileProvider =
    Provider<Future<String?> Function(TextFileKind kind)>(
      (ref) => (kind) async {
        final file = await openFile(acceptedTypeGroups: [_typeGroups[kind]!]);
        return file?.readAsString();
      },
    );

/// Where a file is written before it is handed to the share sheet.
final shareDirectoryProvider = Provider<Future<Directory> Function()>(
  (ref) => getTemporaryDirectory,
);

/// Hands a JSON file to the system's share sheet. [origin] is where the
/// sheet points on a tablet.
final shareJsonFileProvider =
    Provider<Future<void> Function(File, {Rect? origin})>(
      (ref) =>
          (file, {origin}) => SharePlus.instance.share(
            ShareParams(
              files: [XFile(file.path, mimeType: 'application/json')],
              sharePositionOrigin: origin,
            ),
          ),
    );
