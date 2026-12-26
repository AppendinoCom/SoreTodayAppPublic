import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/media/exercise_media_providers.dart';
import '../../domain/media/youtube.dart';
import '../../domain/model/exercise.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/exercise_placeholder.dart';
import '../common/exercise_video.dart';
import '../common/sentence_case.dart';

/// The top of an exercise's page: the YouTube still of its video with a
/// play button, opening the video outside the app. A link that is not
/// YouTube is a plain button; a build without other people's pictures has
/// the drawing of the equipment in place of the still. An exercise without a link shows a drawing
/// of its equipment and offers to add one through [onAddLink].
class ExerciseVideoHeader extends ConsumerWidget {
  const ExerciseVideoHeader({
    required this.exercise,
    this.onAddLink,
    super.key,
  });

  final Exercise exercise;

  /// Left out, the exercise cannot be given a link here.
  final VoidCallback? onAddLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoUrl = exercise.videoUrl;
    final link = webUri(videoUrl);
    if (link == null) {
      return _NoVideoBanner(exercise: exercise, onAddLink: onAddLink);
    }
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    void open() => ref.read(openLinkProvider)(link);
    if (youtubeVideoId(videoUrl) == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: open,
          icon: const Icon(Icons.open_in_new_rounded, size: 18),
          label: Text(l10n.exOpenVideo),
        ),
      );
    }
    final still = watchVideoStill(ref, videoUrl);
    return Semantics(
      button: true,
      label: l10n.exWatchVideo,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.card),
          boxShadow: context.shadows.card,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (still == null)
                  ExercisePlaceholder(
                    muscle: exercise.primaryMuscles.firstOrNull,
                    equipment: exercise.equipment.firstOrNull,
                    glyphSize: 96,
                    glyphAlignment: const Alignment(0.78, -0.1),
                  )
                else ...[
                  ColoredBox(color: c.seg),
                  Image.network(
                    still,
                    // The still is 4:3 with black bars; covering crops them.
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.shrink(),
                  ),
                ],
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        c.scrim.withValues(alpha: 0),
                        c.scrim.withValues(alpha: 0.5),
                      ],
                      stops: const [0.5, 1],
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: c.scrim,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c.onScrim.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: c.onScrim,
                      size: 36,
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  bottom: 12,
                  child: Row(
                    children: [
                      Icon(
                        Icons.open_in_new_rounded,
                        color: c.onScrim,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.exWatchVideo,
                        style: AppText.caption.copyWith(
                          color: c.onScrim,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: open),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stands where the video would: the exercise's drawing, large, and the
/// way to give the exercise a video.
class _NoVideoBanner extends StatelessWidget {
  const _NoVideoBanner({required this.exercise, this.onAddLink});

  final Exercise exercise;
  final VoidCallback? onAddLink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final muscle = exercise.primaryMuscles.firstOrNull;
    final ink = regionColorsOf(context, muscle).ink;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: context.shadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: SizedBox(
          height: 148,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExercisePlaceholder(
                muscle: muscle,
                equipment: exercise.equipment.firstOrNull,
                glyphSize: 96,
                glyphAlignment: const Alignment(0.78, -0.1),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      l10n.libNoVideo.upperIn(context),
                      style: AppText.eyebrow.copyWith(color: ink),
                    ),
                    if (onAddLink != null) ...[
                      const SizedBox(height: 8),
                      Material(
                        color: c.card,
                        shape: const StadiumBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onAddLink,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add_link_rounded,
                                  size: 18,
                                  color: ink,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.libAddVideo,
                                  style: AppText.secondary.copyWith(
                                    color: c.tx,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
