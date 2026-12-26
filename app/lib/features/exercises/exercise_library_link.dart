import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/library/library_link.dart';
import '../../domain/model/exercise.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/option_sheet.dart';
import '../common/sentence_case.dart';
import '../common/stats/stats_widgets.dart';
import '../common/notice/notice.dart';

/// Pairs an exercise a program brought or the lifter made with its twin
/// in the library, by hand: the way to do it, or the twin it is paired
/// with and the way back. Nothing for a library exercise or a deleted one.
class ExerciseLibraryLink extends ConsumerWidget {
  const ExerciseLibraryLink({
    required this.exercise,
    required this.catalogue,
    super.key,
  });

  final Exercise exercise;
  final Map<String, Exercise> catalogue;

  Future<void> _link(BuildContext context, WidgetRef ref) =>
      pairExerciseByHand(context, ref, exercise, catalogue);

  Future<void> _unlink(WidgetRef ref, Exercise? twin) =>
      _save(ref, unlinkFromLibrary(exercise, twin: twin));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    if (canLinkToLibrary(exercise)) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('exercise_link_library'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => _link(context, ref),
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: Text(l10n.exLinkLibrary),
          ),
        ),
      );
    }
    if (!canUnlinkFromLibrary(exercise)) return const SizedBox.shrink();
    final twin = _twin();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: StatsCard(
        key: const Key('exercise_library_twin'),
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        onTap: twin == null ? null : () => context.push(exerciseRoute(twin.id)),
        child: Row(
          children: [
            Icon(Icons.menu_book_outlined, color: c.acd, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.exLinkedLibrary.upperIn(context),
                    style: AppText.eyebrow.copyWith(color: c.mu),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    twin?.name ?? exercise.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitleSm.copyWith(color: c.tx),
                  ),
                ],
              ),
            ),
            TextButton(
              key: const Key('exercise_unlink_library'),
              onPressed: () => _unlink(ref, twin),
              child: Text(l10n.exUnlinkLibrary),
            ),
          ],
        ),
      ),
    );
  }

  Exercise? _twin() => libraryTwinOf(exercise, catalogue);
}

Future<void> _save(WidgetRef ref, Exercise changed) async {
  await ref.read(exerciseRepositoryProvider).restoreAll([changed]);
  ref.invalidate(exerciseCatalogueProvider);
}

/// Lets the lifter pick the library exercise [exercise] is and pairs the
/// two: it shows that one's picture and takes its steps from then on. A
/// pairing it had goes first, with the steps it brought. Its id, name and
/// history stay its own.
Future<void> pairExerciseByHand(
  BuildContext context,
  WidgetRef ref,
  Exercise exercise,
  Map<String, Exercise> catalogue,
) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final picked = await context.push<String>(exercisePickerRoute);
  if (picked == null || !context.mounted) return;
  final fresh = ref.read(exerciseCatalogueProvider).value ?? catalogue;
  final chosen = fresh[picked];
  final twin = chosen == null ? null : libraryTwinOf(chosen, fresh);
  if (twin == null || twin.id == exercise.id) {
    notices.info(l10n.exLinkPickLibrary);
    return;
  }
  final current = fresh[exercise.id] ?? exercise;
  final unpaired = isLinkedToLibrary(current)
      ? unlinkFromLibrary(current, twin: libraryTwinOf(current, fresh))
      : current;
  await _save(ref, linkToLibrary(unpaired, twin));
}

enum _PictureFix { choose, none }

/// Under the picture of an exercise that is not itself one of the
/// library: the way to say the picture shows another exercise, then to
/// choose the right one or have none.
class WrongPictureButton extends ConsumerWidget {
  const WrongPictureButton({
    required this.exercise,
    required this.catalogue,
    super.key,
  });

  final Exercise exercise;
  final Map<String, Exercise> catalogue;

  /// Whether [exercise] shows a picture the lifter may correct.
  static bool canCorrect(Exercise exercise) =>
      exercise.source != ExerciseSource.library && !exercise.isArchived;

  Future<void> _fix(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final chosen = await showOptionSheet<_PictureFix>(
      context,
      title: l10n.mediaWrongPicture,
      groups: [
        SheetOptionGroup([
          SheetOption(
            _PictureFix.choose,
            l10n.mediaPictureChoose,
            leading: Icon(Icons.search_rounded, size: 20, color: c.ac),
          ),
          SheetOption(
            _PictureFix.none,
            l10n.mediaPictureNone,
            leading: Icon(Icons.hide_image_outlined, size: 20, color: c.mu),
          ),
        ]),
      ],
    );
    if (!context.mounted) return;
    switch (chosen?.firstOrNull) {
      case _PictureFix.choose:
        await pairExerciseByHand(context, ref, exercise, catalogue);
      case _PictureFix.none:
        await _save(
          ref,
          unlinkFromLibrary(exercise, twin: libraryTwinOf(exercise, catalogue)),
        );
      case null:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    key: const Key('exercise_wrong_picture'),
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
    ),
    onPressed: () => _fix(context, ref),
    icon: const Icon(Icons.flag_outlined, size: 16),
    label: Text(AppLocalizations.of(context).mediaWrongPicture),
  );
}
