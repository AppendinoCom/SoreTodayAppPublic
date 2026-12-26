import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_providers.dart';
import '../../data/providers.dart';
import '../../domain/body/progress_photo.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import 'body_weight_text.dart';
import 'photo_widgets.dart';
import '../common/glass/glass.dart';

/// Two days side by side in one pose: the oldest and the latest at first,
/// either day changeable.
class PhotoCompareScreen extends ConsumerStatefulWidget {
  const PhotoCompareScreen({super.key});

  @override
  ConsumerState<PhotoCompareScreen> createState() => _PhotoCompareState();
}

class _PhotoCompareState extends ConsumerState<PhotoCompareScreen> {
  CalendarDay? _before;
  CalendarDay? _after;
  PhotoPose? _pose = PhotoPose.front;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final days = ref.watch(photoDaysProvider).value ?? const <PhotoDay>[];
    final start = defaultComparison(days);
    PhotoDay? find(CalendarDay? day) =>
        days.where((d) => d.day == day).firstOrNull;
    final before = find(_before) ?? start?.$1;
    final after = find(_after) ?? start?.$2;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.photoCompare)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => before == null || after == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.photoCompareNeedsTwo,
                    textAlign: TextAlign.center,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  28,
                ).underBars(context),
                children: [
                  PoseChoice(
                    pose: _pose,
                    onChanged: (pose) => setState(() => _pose = pose),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Side(
                          key: const Key('compare_before'),
                          days: days,
                          day: before,
                          pose: _pose,
                          onDay: (day) => setState(() => _before = day),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Side(
                          key: const Key('compare_after'),
                          days: days,
                          day: after,
                          pose: _pose,
                          onDay: (day) => setState(() => _after = day),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _Side extends ConsumerWidget {
  const _Side({
    required this.days,
    required this.day,
    required this.pose,
    required this.onDay,
    super.key,
  });

  final List<PhotoDay> days;
  final PhotoDay day;
  final PhotoPose? pose;
  final ValueChanged<CalendarDay> onDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final photo = photoToCompare(day, pose);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButton<CalendarDay>(
          value: day.day,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          items: [
            for (final option in days)
              DropdownMenuItem(
                value: option.day,
                child: Text(
                  weighInDay(l10n, option.day, today),
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) onDay(value);
          },
        ),
        const SizedBox(height: 6),
        AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.field),
            child: photo == null ? ColoredBox(color: c.bds) : PhotoImage(photo),
          ),
        ),
        if (photo != null && photo.pose != pose)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              poseName(l10n, photo.pose),
              style: AppText.caption.copyWith(color: c.am),
            ),
          ),
      ],
    );
  }
}
