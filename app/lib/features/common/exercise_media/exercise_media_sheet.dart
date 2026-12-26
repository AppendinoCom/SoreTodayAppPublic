import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/media/youtube.dart';
import '../../../domain/model/exercise.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../exercise_video.dart';
import 'exercise_motion.dart';

/// The lifter's own [photo] of [exercise], seen whole, or without one its
/// [motion], in a sheet over the workout: opened by a tap, so that
/// nothing moves under the lifter's thumb unasked. Below it the way to its
/// video, where it has one.
Future<void> showExerciseMediaSheet(
  BuildContext context, {
  required Exercise exercise,
  File? photo,
  ExerciseMotion? motion,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          exercise.name,
          style: AppText.cardTitle.copyWith(color: context.c.tx),
        ),
        const SizedBox(height: 14),
        if (photo != null)
          Flexible(child: _WholePhoto(photo, motion: motion))
        else if (motion != null)
          _Motion(motion),
        if (webUri(exercise.videoUrl) != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1.1,
            child: WatchVideoButton(videoUrl: exercise.videoUrl),
          ),
      ],
    ),
  ),
);

class _Motion extends StatelessWidget {
  const _Motion(this.motion);

  final ExerciseMotion motion;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadii.card),
    child: SizedBox(
      height: 320,
      child: motion.moving(key: const ValueKey('exercise_media_sheet_view')),
    ),
  );
}

/// A photo in its own shape, as large as the sheet has room for.
class _WholePhoto extends StatelessWidget {
  const _WholePhoto(this.photo, {this.motion});

  final File photo;

  /// Shown when the photo's file cannot be read.
  final ExerciseMotion? motion;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Image.file(
          photo,
          key: const ValueKey('exercise_media_sheet_photo'),
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) => switch (motion) {
            final motion? => _Motion(motion),
            null => Icon(Icons.broken_image_outlined, color: context.c.mu),
          },
        ),
      ),
    ),
  );
}

/// Opens the video of an exercise that shows another picture.
class WatchVideoButton extends ConsumerWidget {
  const WatchVideoButton({required this.videoUrl, super.key});

  final String? videoUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    key: const Key('exercise_watch_video'),
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
    ),
    onPressed: () => openExerciseVideo(ref, videoUrl),
    icon: const Icon(Icons.open_in_new_rounded, size: 16),
    label: Text(AppLocalizations.of(context).exWatchVideo),
  );
}
