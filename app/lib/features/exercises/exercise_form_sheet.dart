import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme.dart';
import '../../data/exercise_photo_providers.dart';
import '../../data/providers.dart';
import '../../domain/media/youtube.dart';
import '../../domain/model/exercise.dart';
import '../../domain/model/slot.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../domain/library/equipment.dart';
import '../../domain/library/muscles.dart';
import '../common/equipment_glyph.dart';
import '../common/notice/notice.dart';
import '../common/option_sheet.dart';
import '../common/sentence_case.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';
import 'exercise_form_choice.dart';
import 'exercise_photo_field.dart';

/// Opens the sheet that makes a new exercise of the lifter's own, named
/// [initialName] to begin with, or edits [exercise]. A new one starts from
/// the muscles and equipment of [like], the exercise it will stand in for,
/// and from how that one is [measured]. Gives back what was saved; `null`
/// when the sheet was left or the exercise deleted.
Future<Exercise?> showExerciseForm(
  BuildContext context, {
  Exercise? exercise,
  String? initialName,
  Exercise? like,
  SetInputMode measured = SetInputMode.numeric,
}) => showModalBottomSheet<Exercise>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) => _ExerciseForm(
    exercise: exercise,
    initialName: initialName,
    like: like,
    measured: measured,
  ),
);

class _ExerciseForm extends ConsumerStatefulWidget {
  const _ExerciseForm({
    required this.exercise,
    required this.initialName,
    required this.like,
    required this.measured,
  });

  final Exercise? exercise;
  final String? initialName;
  final Exercise? like;
  final SetInputMode measured;

  @override
  ConsumerState<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends ConsumerState<_ExerciseForm> {
  late final _name = TextEditingController(
    text: widget.exercise?.name ?? widget.initialName,
  );
  late final _video = TextEditingController(text: widget.exercise?.videoUrl);
  late final _start = widget.exercise ?? widget.like;
  late String? _muscle = _start?.primaryMuscles.firstOrNull;
  late var _secondary = [
    // The form has one main muscle: the others of [like] go here.
    ...?widget.like?.primaryMuscles.skip(1),
    ...?_start?.secondaryMuscles,
  ];
  late var _equipment = [...?_start?.equipment];
  late var _mode = widget.exercise == null
      // A list to pick from belongs to a plan's slot; its value is words.
      ? widget.measured.isLoadText
            ? SetInputMode.text
            : widget.measured
      : widget.exercise?.inputMode ?? SetInputMode.numeric;
  var _showErrors = false;
  var _isSaving = false;

  /// The photo chosen here; until then, or once removed, `null`.
  File? _newPhoto;

  /// Whether the photo was added, changed or removed here.
  var _photoChanged = false;

  /// Takes the focus from the text fields while a list to choose from is
  /// open, so that the keyboard does not come back when it closes.
  final _rest = FocusNode(skipTraversal: true);

  bool get _nameMissing => _name.text.trim().isEmpty;
  bool get _videoWrong =>
      _video.text.trim().isNotEmpty && webUri(_video.text) == null;

  @override
  void dispose() {
    _name.dispose();
    _video.dispose();
    _rest.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameMissing || _videoWrong) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _isSaving = true);
    final old = widget.exercise;
    final muscle = _muscle;
    final exercise = Exercise(
      id: old?.id ?? 'own.${const Uuid().v7()}',
      name: _name.text.trim(),
      // A second muscle group the exercise already had is kept.
      primaryMuscles: [
        ?muscle,
        ...?old?.primaryMuscles.skip(1).where((m) => m != muscle),
      ],
      secondaryMuscles: [
        for (final other in _secondary)
          if (other != muscle) other,
      ],
      equipment: _equipment,
      videoUrl: webUri(_video.text)?.toString(),
      note: old?.note,
      substitutionIds: old?.substitutionIds ?? const [],
      inputMode: _mode == SetInputMode.numeric ? null : _mode,
      isCustom: true,
      libraryId: old?.libraryId,
      instructions: old?.instructions ?? const [],
    );
    await ref.read(exerciseRepositoryProvider).saveCustom(exercise);
    if (_photoChanged && mounted) await _savePhoto(exercise.id);
    ref.invalidate(exerciseCatalogueProvider);
    if (mounted) Navigator.of(context).pop(exercise);
  }

  /// Keeps or removes the photo. The exercise is saved whatever happens to
  /// its photo.
  Future<void> _savePhoto(String exerciseId) async {
    final notices = Notices.of(context);
    final failed = AppLocalizations.of(context).exPhotoNotSaved;
    final photos = ref.read(exercisePhotoRepositoryProvider);
    final photo = _newPhoto;
    try {
      if (photo == null) {
        await photos.delete(exerciseId);
      } else {
        await photos.save(
          exerciseId,
          photo,
          addedAt: ref.read(clockProvider)(),
        );
      }
    } on Object {
      notices.error(failed);
    }
  }

  /// The vocabulary's muscles by part of the body, with [extra] names it
  /// does not know (a program's own) at the end.
  List<SheetOptionGroup<String>> _muscleGroups(
    AppLocalizations l10n,
    Iterable<String> extra,
  ) => [
    for (final MapEntry(key: region, value: muscles) in musclesByRegion.entries)
      SheetOptionGroup([
        for (final muscle in [
          ...muscles,
          if (region == MuscleRegion.other)
            ...extra.where((name) => !muscleVocabulary.contains(name)),
        ])
          SheetOption(muscle, muscleLabel(l10n, muscle)),
      ], title: regionLabel(l10n, region)),
  ];

  Future<void> _pickMuscle() async {
    final l10n = AppLocalizations.of(context);
    _rest.requestFocus();
    final chosen = await showOptionSheet<String>(
      context,
      title: l10n.exFieldMuscle,
      noneLabel: l10n.libNoMuscle,
      selected: {?_muscle},
      groups: _muscleGroups(l10n, [?_muscle]),
    );
    if (chosen != null) setState(() => _muscle = chosen.firstOrNull);
  }

  Future<void> _pickSecondary() async {
    final l10n = AppLocalizations.of(context);
    _rest.requestFocus();
    final chosen = await showOptionSheet<String>(
      context,
      title: l10n.libFieldSecondary,
      multiple: true,
      selected: _secondary.toSet(),
      groups: _muscleGroups(l10n, _secondary),
    );
    if (chosen != null) setState(() => _secondary = chosen.toList());
  }

  Future<void> _pickEquipment() async {
    final l10n = AppLocalizations.of(context);
    _rest.requestFocus();
    final mu = context.c.mu;
    final chosen = await showOptionSheet<String>(
      context,
      title: l10n.libFilterEquipment,
      multiple: true,
      selected: _equipment.toSet(),
      groups: [
        SheetOptionGroup([
          for (final id in {...Equipment.all, ..._equipment})
            SheetOption(
              id,
              equipmentLabel(l10n, id),
              leading: EquipmentGlyph(id, color: mu),
            ),
        ]),
      ],
    );
    if (chosen != null) setState(() => _equipment = chosen.toList());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final muscle = _muscle;
    final old = widget.exercise;
    final photo = _photoChanged || old == null
        ? _newPhoto
        : watchExercisePhoto(ref, old);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Focus(focusNode: _rest, child: const SizedBox.shrink()),
                    Text(
                      widget.exercise == null ? l10n.exAdd : l10n.exEdit,
                      style: AppText.detailTitle.copyWith(
                        color: c.tx,
                        fontSize: 22,
                      ),
                    ),
                    _label(l10n.exFieldName),
                    TextField(
                      controller: _name,
                      autofocus: widget.exercise == null,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: l10n.exFieldNameHint,
                        errorText: _showErrors && _nameMissing
                            ? l10n.exNameRequired
                            : null,
                      ),
                    ),
                    _label(l10n.exFieldPhoto),
                    ExercisePhotoField(
                      photo: photo,
                      onOpening: _rest.requestFocus,
                      onChanged: (photo) => setState(() {
                        _newPhoto = photo;
                        _photoChanged = true;
                      }),
                    ),
                    _label(l10n.exFieldMuscle),
                    ExerciseFormChoice(
                      key: const Key('exercise_form_muscle'),
                      value: muscle == null ? null : muscleLabel(l10n, muscle),
                      onTap: _pickMuscle,
                    ),
                    _label(l10n.libFieldSecondary),
                    ExerciseFormChoice(
                      key: const Key('exercise_form_secondary'),
                      value: _secondary
                          .map((name) => muscleLabel(l10n, name))
                          .join(', '),
                      onTap: _pickSecondary,
                    ),
                    _label(l10n.libFilterEquipment),
                    ExerciseFormChoice(
                      key: const Key('exercise_form_equipment'),
                      value: _equipment
                          .map((id) => equipmentLabel(l10n, id))
                          .join(', '),
                      onTap: _pickEquipment,
                    ),
                    _label(l10n.exFieldMeasure),
                    SegmentedPicker<SetInputMode>(
                      // A list to pick from belongs to a plan's slot, so
                      // an exercise of its own is never logged by one.
                      values: [
                        for (final mode in SetInputMode.values)
                          if (mode != SetInputMode.choice) mode,
                      ],
                      selected: _mode,
                      onChanged: (mode) => setState(() => _mode = mode),
                      labelOf: (mode) => switch (mode) {
                        SetInputMode.numeric => l10n.exMeasureWeight,
                        SetInputMode.time => l10n.exMeasureTime,
                        SetInputMode.text => l10n.exMeasureText,
                        SetInputMode.distance => l10n.inputCardio,
                        SetInputMode.choice => l10n.exMeasureChoice,
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                      child: Text(switch (_mode) {
                        SetInputMode.numeric => l10n.exMeasureWeightHelp,
                        SetInputMode.time => l10n.exMeasureTimeHelp,
                        SetInputMode.text => l10n.exMeasureTextHelp,
                        SetInputMode.distance => l10n.exMeasureDistanceHelp,
                        SetInputMode.choice => l10n.exMeasureChoiceHelp,
                      }, style: AppText.caption.copyWith(color: c.mu)),
                    ),
                    _label(l10n.exFieldVideo),
                    TextField(
                      controller: _video,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: l10n.exFieldVideoHint,
                        errorText: _showErrors && _videoWrong
                            ? l10n.exVideoInvalid
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Stays in reach however long the form above it is.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                onPressed: _isSaving ? null : _save,
                child: Text(l10n.actionSave),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      text.upperIn(context),
      style: AppText.eyebrow.copyWith(color: context.c.mu),
    ),
  );
}

/// Asks, then deletes one of the lifter's own exercises. `true` when it
/// is gone.
Future<bool> confirmDeleteExercise(
  BuildContext context,
  WidgetRef ref,
  Exercise exercise,
) async {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  final isSure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.exDeleteTitle(exercise.name)),
      content: Text(l10n.exDeleteBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: c.rd),
          child: Text(l10n.actionDelete),
        ),
      ],
    ),
  );
  if (isSure != true) return false;
  await ref.read(exerciseRepositoryProvider).deleteCustom(exercise.id);
  await ref.read(exercisePhotoRepositoryProvider).deleteOrphans();
  ref.invalidate(exerciseCatalogueProvider);
  return true;
}
