import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/plan/program_source.dart';
import 'providers.dart';

const _seedFile = String.fromEnvironment('SEED_FILE');

/// For development only: a debug build started with
/// `--dart-define=SEED_FILE=<absolute path>` and no program yet begins
/// with that file imported. The file is a SoreToday v2 export or a bare
/// v2 program (`app/test/fixtures/legacy/*.json`). The iOS simulator reads
/// the Mac's files directly, so the path is one on the Mac.
Future<void> seedForDevelopment(ProviderContainer container) async {
  if (!kDebugMode || _seedFile.isEmpty) return;
  if (await container.read(programRepositoryProvider).activeRun() != null) {
    return;
  }
  final source = await File(_seedFile).readAsString();
  await container
      .read(legacyImportServiceProvider)
      .importExport(asLegacyExport(source), at: DateTime.now());
}
