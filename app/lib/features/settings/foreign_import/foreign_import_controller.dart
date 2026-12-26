import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/foreign_import_service.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/providers.dart';
import '../../../domain/import/foreign_history.dart';
import '../../../domain/import/foreign_import.dart';
import '../../../domain/onboarding/onboarding_profile.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../common/file_transfer.dart';

/// An import from another app the lifter is looking at before it is
/// saved.
class ForeignImportState {
  const ForeignImportState({
    required this.text,
    required this.unit,
    required this.preview,
    this.picked = const {},
    this.includeWalks = false,
    this.isSaving = false,
  });

  /// The file as it was picked.
  final String text;

  /// The unit weights are read in when the file does not say.
  final ForeignWeightUnit unit;

  /// The file's names with the exercise the lifter chose for each.
  final Map<String, String> picked;

  /// Takes in workouts that are nothing but a walk as well.
  final bool includeWalks;
  final ForeignImport preview;
  final bool isSaving;

  ForeignFormat get format => preview.format;

  ForeignImportState copyWith({
    ForeignWeightUnit? unit,
    Map<String, String>? picked,
    bool? includeWalks,
    ForeignImport? preview,
    bool? isSaving,
  }) => ForeignImportState(
    text: text,
    unit: unit ?? this.unit,
    picked: picked ?? this.picked,
    includeWalks: includeWalks ?? this.includeWalks,
    preview: preview ?? this.preview,
    isSaving: isSaving ?? this.isSaving,
  );
}

/// How opening a file went.
sealed class ForeignOpenOutcome {
  const ForeignOpenOutcome();
}

/// The preview is ready in the controller's state.
class ForeignOpened extends ForeignOpenOutcome {
  const ForeignOpened();
}

/// The lifter picked no file.
class ForeignCancelled extends ForeignOpenOutcome {
  const ForeignCancelled();
}

/// The file is not the export the lifter said; [problem] says why, or is
/// `null` when the file could not be read at all.
class ForeignRejected extends ForeignOpenOutcome {
  const ForeignRejected(this.format, this.problem);

  final ForeignFormat format;
  final ForeignFileException? problem;
}

final foreignImportControllerProvider =
    NotifierProvider<ForeignImportController, ForeignImportState?>(
      ForeignImportController.new,
    );

/// Picks a file of another app, keeps its preview up to date with what
/// the lifter decides, and saves it. `null` while no file is open.
class ForeignImportController extends Notifier<ForeignImportState?> {
  @override
  ForeignImportState? build() => null;

  ForeignImportService get _service => ref.read(foreignImportServiceProvider);

  /// Lets the lifter pick an export of [format] and reads it.
  Future<ForeignOpenOutcome> open(ForeignFormat format) async {
    final String? text;
    try {
      text = await ref.read(pickTextFileProvider)(TextFileKind.csv);
    } on Exception {
      return ForeignRejected(format, null);
    }
    if (text == null) return const ForeignCancelled();
    final prefs = await ref.read(prefsProvider.future);
    final unit = prefs.weightUnit == WeightUnit.lb
        ? ForeignWeightUnit.lb
        : ForeignWeightUnit.kg;
    try {
      final preview = await _service.preview(format, text, assumedUnit: unit);
      state = ForeignImportState(text: text, unit: unit, preview: preview);
      return const ForeignOpened();
    } on ForeignFileException catch (problem) {
      return ForeignRejected(format, problem);
    } on Exception {
      return ForeignRejected(format, null);
    }
  }

  /// Reads the weights of a file that does not name its unit in [unit].
  Future<void> setUnit(ForeignWeightUnit unit) =>
      _refresh((current) => current.copyWith(unit: unit));

  /// Takes workouts that are nothing but a walk in, or leaves them out.
  Future<void> setIncludeWalks(bool include) =>
      _refresh((current) => current.copyWith(includeWalks: include));

  /// Takes the file's [name] in as the exercise [exerciseId], or as the
  /// app would on its own when [exerciseId] is `null`.
  Future<void> pick(String name, String? exerciseId) => _refresh((current) {
    final picked = {...current.picked}..remove(name);
    if (exerciseId != null) picked[name] = exerciseId;
    return current.copyWith(picked: picked);
  });

  Future<void> _refresh(
    ForeignImportState Function(ForeignImportState) change,
  ) async {
    final current = state;
    if (current == null || current.isSaving) return;
    final next = change(current);
    try {
      final preview = await _service.preview(
        current.format,
        current.text,
        assumedUnit: next.unit,
        picked: next.picked,
        includeWalks: next.includeWalks,
      );
      if (state == current) state = next.copyWith(preview: preview);
    } on Exception {
      // The file was read before; it reads the same again.
    }
  }

  /// Saves what the preview shows; `null` when that failed and nothing
  /// was written.
  Future<ForeignImportResult?> save() async {
    final current = state;
    if (current == null || current.isSaving) return null;
    state = current.copyWith(isSaving: true);
    try {
      final result = await _service.save(current.preview);
      // Today's "Get started" list counts the history as brought along.
      await ref
          .read(settingsRepositoryProvider)
          .put(OnboardingProfile.keyHistory, HistorySource.imported.name);
      ref.read(dataEpochProvider.notifier).bump();
      return result;
    } on Exception {
      return null;
    } finally {
      if (state?.isSaving ?? false) state = state!.copyWith(isSaving: false);
    }
  }

  /// Leaves the file; nothing more is written.
  void close() => state = null;
}
