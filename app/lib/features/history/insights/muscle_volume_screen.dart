import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/recovery/muscle_load.dart';
import '../../../domain/stats/muscle_volume.dart';
import '../../../domain/stats/periods.dart';
import '../../../domain/stats/volume_period.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/muscle_labels.dart';
import '../../common/stats/stats_widgets.dart';
import 'insight_providers.dart';
import 'muscle_sources_sheet.dart';
import 'volume_widgets.dart';
import '../../common/glass/glass.dart';

/// Sets per muscle for a period: the figure shaded by them, the muscles
/// as bars against the period before, and what fed a muscle on a tap.
class MuscleVolumeScreen extends ConsumerStatefulWidget {
  const MuscleVolumeScreen({super.key});

  @override
  ConsumerState<MuscleVolumeScreen> createState() => _MuscleVolumeScreenState();
}

class _MuscleVolumeScreenState extends ConsumerState<MuscleVolumeScreen> {
  var _range = VolumeRange.thisWeek;
  VolumePeriod? _custom;
  String? _selected;

  /// Asks for the days of a custom range, starting from the [shown] one.
  Future<void> _pickRange(DateTime now, VolumePeriod shown) async {
    final today = dayOf(now);
    final current = _custom ?? shown;
    final last = current.lastDay.isAfter(today) ? today : current.lastDay;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 10),
      lastDate: today,
      initialDateRange: DateTimeRange(start: current.from, end: last),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _custom = VolumePeriod.days(picked.start, picked.end);
      _range = VolumeRange.custom;
    });
  }

  Future<void> _open(String muscle, VolumePeriod period) async {
    setState(() => _selected = muscle);
    await showMuscleSources(context, muscle: muscle, period: period);
    if (mounted) setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final period = volumePeriodOf(
      _range,
      now: now,
      firstWeekday: firstWeekdayOf(context),
      custom: _custom,
    );
    final volume = ref.watch(muscleVolumeProvider(period));
    final before = ref.watch(muscleVolumeProvider(period.before));
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.volTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => CustomScrollView(
          key: const Key('volume_page'),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
            ),
            PinnedFilterBar(
              key: const Key('volume_range_bar'),
              resetKey: (_range, _custom),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: _rangePills(l10n, now, period),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                16,
                2,
                16,
                32,
              ).underBottomBar(context),
              sliver: SliverList.list(
                children: [
                  _periodLine(l10n, period, now),
                  const SizedBox(height: 12),
                  if (volume == null || before == null)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    ..._content(l10n, volume, before),
                ],
              ),
            ),
            const PinnedBarRoom(),
          ],
        ),
      ),
    );
  }

  Widget _rangePills(AppLocalizations l10n, DateTime now, VolumePeriod shown) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final range in VolumeRange.values)
            FilterPill(
              key: Key('volume_range_${range.name}'),
              label: switch (range) {
                VolumeRange.thisWeek => l10n.histRangeThisWeek,
                VolumeRange.lastWeek => l10n.histRangeLastWeek,
                VolumeRange.fourWeeks => l10n.histRangeFourWeeks,
                VolumeRange.custom => l10n.volRangeCustom,
              },
              icon: range == VolumeRange.custom
                  ? Icons.date_range_rounded
                  : null,
              isSelected: range == _range,
              onTap: range == VolumeRange.custom
                  ? () => _pickRange(now, shown)
                  : () => setState(() => _range = range),
            ),
        ],
      );

  /// The days of the period, and whether its figures are averages.
  Widget _periodLine(AppLocalizations l10n, VolumePeriod period, DateTime now) {
    final c = context.c;
    final format = DateFormat.MMMd(l10n.localeName);
    final last = period.lastDay.isAfter(dayOf(now))
        ? dayOf(now)
        : period.lastDay;
    final days = period.from == last
        ? format.format(period.from)
        : '${format.format(period.from)} – ${format.format(last)}';
    return Text(
      period.weeks > 1 ? '$days · ${l10n.volAveragePerWeek}' : days,
      key: const Key('volume_period'),
      style: AppText.secondary.copyWith(color: c.mu),
    );
  }

  List<Widget> _content(
    AppLocalizations l10n,
    MuscleVolume volume,
    MuscleVolume before,
  ) {
    final c = context.c;
    final ranked = volume.ranked;
    final top = ranked.isEmpty ? 0.0 : volume.perWeek(ranked.first);
    final scale = (top > fullColourSets + 4 ? top : fullColourSets + 4) * 1.05;
    final untrained = [
      for (final muscle in recoveryMuscles)
        if (volume.perWeek(muscle) <= 0) muscle,
    ];
    return [
      StatsCard(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        child: Column(
          children: [
            VolumeFigures(
              volume: volume,
              selected: _selected,
              onMuscle: (muscle) => _open(muscle, volume.period),
            ),
            const SizedBox(height: 12),
            const VolumeLegend(),
          ],
        ),
      ),
      SectionHeader(l10n.volMuscles, detail: l10n.volSetsPerWeek),
      StatsCard(
        key: const Key('volume_list'),
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: ranked.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    l10n.histMuscleNone,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ),
              )
            : Column(
                children: [
                  for (final muscle in ranked)
                    VolumeRow(
                      key: Key('volume_row_$muscle'),
                      muscle: muscle,
                      perWeek: volume.perWeek(muscle),
                      before: before.perWeek(muscle),
                      scale: scale,
                      isSelected: muscle == _selected,
                      onTap: () => _open(muscle, volume.period),
                    ),
                ],
              ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
        child: Text(
          l10n.volRangeHint,
          style: AppText.caption.copyWith(color: c.mu),
        ),
      ),
      if (untrained.isNotEmpty && ranked.isNotEmpty) ...[
        SectionHeader(l10n.volNotTrained),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final muscle in untrained) InfoPill(muscleLabel(l10n, muscle)),
          ],
        ),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.volHowTitle,
              style: AppText.secondary.copyWith(
                fontWeight: FontWeight.w600,
                color: c.mu,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.volHowBody,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ],
        ),
      ),
    ];
  }
}
