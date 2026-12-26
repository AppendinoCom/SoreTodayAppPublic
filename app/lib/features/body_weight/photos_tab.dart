import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_providers.dart';
import '../../data/providers.dart';
import '../../domain/body/progress_photo.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../program/program.dart';
import 'body_weight_text.dart';
import 'photo_compare.dart';
import 'photo_sheets.dart';
import 'photo_widgets.dart';
import '../common/glass/glass.dart';
import '../common/notice/notice.dart';

/// The photos tab of the Body screen: progress photos by day, newest
/// first, with a way to add one and to compare two days.
class PhotosTab extends ConsumerWidget {
  const PhotosTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(photoDaysProvider);
    return days.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          LoadFailed(onRetry: () => ref.invalidate(photoDaysProvider)),
      data: (days) => _Gallery(days: days),
    );
  }
}

class _Gallery extends ConsumerWidget {
  const _Gallery({required this.days});

  final List<PhotoDay> days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28).underBars(context),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('photo_add'),
                onPressed: () => addProgressPhoto(context, ref),
                icon: const Icon(Icons.add_a_photo_outlined, size: 20),
                label: Text(l10n.photoAdd),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('photo_compare'),
                onPressed: days.length < 2
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const PhotoCompareScreen(),
                        ),
                      ),
                icon: const Icon(Icons.compare_rounded, size: 20),
                label: Text(l10n.photoCompare),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const PhotoPrivacyNote(),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 0),
            child: Text(
              l10n.photoEmpty,
              style: AppText.bodySm.copyWith(color: c.mu),
            ),
          ),
        for (final day in days) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
            child: Text(
              weighInDay(l10n, day.day, today),
              style: AppText.section.copyWith(color: c.tx),
            ),
          ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3 / 4,
            children: [for (final photo in day.photos) _Thumb(photo)],
          ),
        ],
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb(this.photo);

  final ProgressPhoto photo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      key: Key('photo_${photo.id}'),
      borderRadius: BorderRadius.circular(AppRadii.field),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (context) => _PhotoScreen(photo)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.field),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PhotoImage(photo),
            if (photo.pose != null)
              Positioned(
                left: 6,
                bottom: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.inverse.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      poseName(l10n, photo.pose),
                      style: AppText.caption.copyWith(color: c.onInverse),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One photo, full size, to look at or delete.
class _PhotoScreen extends ConsumerWidget {
  const _PhotoScreen(this.photo);

  final ProgressPhoto photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = CalendarDay.of(ref.watch(clockProvider)());
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(
          '${weighInDay(l10n, photo.day, today)} · '
          '${poseName(l10n, photo.pose)}',
        ),
        actions: [
          IconButton(
            key: const Key('photo_delete'),
            tooltip: l10n.photoDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: InteractiveViewer(
        child: Center(child: PhotoImage(photo, fit: BoxFit.contain)),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    if (!await confirmPhotoDelete(context)) return;
    if (!context.mounted) return;
    final notices = Notices.of(context);
    final deleted = AppLocalizations.of(context).photoDeleted;
    await ref.read(progressPhotoRepositoryProvider).delete(photo);
    if (context.mounted) Navigator.of(context).pop();
    notices.show(deleted);
  }
}
