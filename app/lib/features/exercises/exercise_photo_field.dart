import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/photo_picker.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/exercise_media/exercise_photo_image.dart';
import '../common/photo_source_sheet.dart';
import 'exercise_form_choice.dart';

/// The photo in the form of the lifter's own exercise: added, changed or
/// removed here, kept when the form is saved.
class ExercisePhotoField extends ConsumerWidget {
  const ExercisePhotoField({
    required this.photo,
    required this.onChanged,
    this.onOpening,
    super.key,
  });

  /// `null` for none.
  final File? photo;

  /// Told the new photo, or `null` when it was removed.
  final ValueChanged<File?> onChanged;

  /// Called before the camera or the library opens.
  final VoidCallback? onOpening;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    onOpening?.call();
    final chosen = await choosePhoto(
      context,
      ref.read(pickExercisePhotoProvider),
    );
    if (chosen != null && context.mounted) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final photo = this.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (photo == null)
          ExerciseFormChoice(
            key: const Key('exercise_photo_add'),
            hint: l10n.photoAdd,
            icon: Icons.photo_camera_outlined,
            onTap: () => _choose(context, ref),
          )
        else
          Row(
            children: [
              _Preview(photo),
              const SizedBox(width: 8),
              TextButton(
                key: const Key('exercise_photo_change'),
                onPressed: () => _choose(context, ref),
                child: Text(l10n.exPhotoChange),
              ),
              TextButton(
                key: const Key('exercise_photo_remove'),
                style: TextButton.styleFrom(foregroundColor: c.rd),
                onPressed: () => onChanged(null),
                child: Text(l10n.exPhotoRemove),
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            l10n.exPhotoPrivacy,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ),
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.photo);

  final File photo;

  static const _width = 104.0;
  static const _height = 78.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.option),
      child: SizedBox(
        width: _width,
        height: _height,
        child: ExercisePhotoImage(
          key: const Key('exercise_photo_preview'),
          photo: photo,
          side: _width,
          fallback: ColoredBox(
            color: c.seg,
            child: Icon(Icons.broken_image_outlined, color: c.mu),
          ),
        ),
      ),
    );
  }
}
