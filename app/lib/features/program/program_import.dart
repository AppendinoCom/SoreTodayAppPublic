import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/legacy_import_service.dart';
import '../../data/providers.dart';
import '../../domain/model/program.dart';
import '../../domain/plan/program_source.dart';

enum ImportPhase { idle, importing, done, notAnExport, failed }

class ImportState {
  const ImportState(this.phase, {this.summary, this.addedProgram});

  final ImportPhase phase;

  /// What an export brought in, once [phase] is [ImportPhase.done].
  final LegacyImportSummary? summary;

  /// The name of a program that came without history, once [phase] is
  /// [ImportPhase.done].
  final String? addedProgram;
}

/// Lets the lifter choose a file and returns its text; `null` if they
/// changed their mind.
final pickExportFileProvider = Provider<Future<String?> Function()>(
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

final importControllerProvider =
    NotifierProvider<ImportController, ImportState>(ImportController.new);

/// Imports a file the lifter picks: a SoreToday v2 export with its whole
/// history, or a program on its own.
class ImportController extends Notifier<ImportState> {
  @override
  ImportState build() => const ImportState(ImportPhase.idle);

  Future<void> importFromFile() async {
    try {
      final text = await ref.read(pickExportFileProvider)();
      if (text == null) return;
      state = const ImportState(ImportPhase.importing);
      state = switch (readProgramSource(text)) {
        ExportSource(:final text) => ImportState(
          ImportPhase.done,
          summary: await ref
              .read(legacyImportServiceProvider)
              .importExport(text, at: ref.read(clockProvider)()),
        ),
        PlanSource(:final program) => ImportState(
          ImportPhase.done,
          addedProgram: await _addProgram(program),
        ),
      };
      ref.read(dataEpochProvider.notifier).bump();
    } on NotAProgramFile {
      state = const ImportState(ImportPhase.notAnExport);
    } on NotALegacyExport {
      state = const ImportState(ImportPhase.notAnExport);
    } on Exception {
      state = const ImportState(ImportPhase.failed);
    }
  }

  /// Puts a program into the library. It becomes the one to follow only
  /// when the lifter follows none; a run in progress is left alone.
  Future<String> _addProgram(Program program) async {
    final programs = ref.read(programRepositoryProvider);
    await ref.read(exerciseRepositoryProvider).saveAll(program.exercises);
    await programs.save(program);
    if (await programs.activeRun() == null) {
      await programs.switchTo(program.id, at: ref.read(clockProvider)());
    }
    return program.name;
  }
}
