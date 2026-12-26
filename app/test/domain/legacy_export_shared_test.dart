import 'package:soretoday/domain/legacy/legacy_history_importer.dart';
import 'package:soretoday/domain/settings/legacy_settings.dart';

import '../support/shared_answers.dart';
import '../support/shared_sheets.dart';

/// Exports of the old app the API reads as well
/// (`api/src/features/history-import/old-app/old-app-export.shared.test.ts`).
void main() =>
    testSharedCases('old-app-export', sharedFixture('old-app-export'), (json) {
      final export = json['export']! as Map<String, Object?>;
      final history = importLegacyExport(export);
      return {
        'program': {...history.program.toJson()}..remove('exercises'),
        'exercises': [
          for (final each in history.program.exercises) each.toJson(),
        ],
        'cycle': history.cycle,
        'changes': [for (final change in history.changes) change.toJson()],
        'workouts': [for (final workout in history.workouts) workout.toJson()],
        'notes': [for (final note in history.notes) note.toJson()],
        'progressResets': {
          for (final MapEntry(:key, :value) in history.progressResets.entries)
            key: value.toIso8601String(),
        },
        'settings': legacySettingsChanges(export),
        'warnings': history.warnings,
      };
    });
