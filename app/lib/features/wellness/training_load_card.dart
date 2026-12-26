import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/wellness/training_load.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/stats_widgets.dart';
import 'wellness_text.dart';

/// The training load on the Wellness tab (docs/WELLNESS.md §5.2, 7): the
/// last 7 days against the usual week, the status, lifting and cardio
/// stacked. A tap opens Strain and load.
class TrainingLoadCard extends StatelessWidget {
  const TrainingLoadCard({
    required this.load,
    this.notRecovering = false,
    super.key,
  });

  final TrainingLoad load;

  /// Readiness stayed low through the push (§4.3).
  final bool notRecovering;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final ratio = load.ratio;
    final week = points(load.week.total);
    return StatsCard(
      key: const Key('wellness_training_load'),
      onTap: () => context.push(strainLoadRoute),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.wlTrainingLoad,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
              const SizedBox(width: 8),
              LoadStatusChip(status: load.status),
              const Spacer(),
              Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$week ',
                  style: AppText.screenTitle.copyWith(color: c.tx),
                ),
                TextSpan(
                  text: _rest(
                    ratio == null
                        ? l10n.wlLoadWeekPlain(week)
                        : l10n.wlLoadWeek(week, ratioText(l10n, ratio)),
                    '$week',
                  ),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LoadWeekBar(load: load),
          const SizedBox(height: 10),
          Text(
            loadStatusLine(l10n, load.status, notRecovering: notRecovering),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            children: [
              LoadLegend(
                color: c.ac,
                text: l10n.wlLiftingPoints(points(load.week.lifting)),
              ),
              LoadLegend(
                color: c.bl,
                text: l10n.wlCardioPoints(points(load.week.cardio)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The line without its leading number, which is drawn large.
  String _rest(String line, String number) =>
      line.startsWith(number) ? line.substring(number.length).trim() : line;
}

/// The status as a small tinted label.
class LoadStatusChip extends StatelessWidget {
  const LoadStatusChip({required this.status, super.key});

  final LoadStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (fg, bg) = switch (status) {
      LoadStatus.calibrating || LoadStatus.below => (c.mu, c.divider),
      LoadStatus.steady || LoadStatus.building => (c.acd, c.acl),
      LoadStatus.pushing => (c.am, c.aml),
      LoadStatus.overreaching => (c.rd, c.rdl),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          loadStatusName(AppLocalizations.of(context), status),
          key: const Key('wellness_load_status'),
          style: AppText.secondary.copyWith(
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The week as one bar, lifting then cardio, with the usual week marked
/// on it once there is one.
class LoadWeekBar extends StatelessWidget {
  const LoadWeekBar({required this.load, super.key});

  final TrainingLoad load;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final usual = load.ratio == null ? null : load.usual;
    final full = math.max(load.week.total, (usual ?? 0) * 1.6);
    double share(double value) => full <= 0 ? 0 : value / full;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final mark = usual == null ? null : share(usual) * width;
        return SizedBox(
          height: usual == null ? 10 : 34,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: c.divider,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Row(
                  children: [
                    Container(
                      width: share(load.week.lifting) * width,
                      height: 10,
                      color: c.ac,
                    ),
                    Container(
                      width: share(load.week.cardio) * width,
                      height: 10,
                      color: c.bl,
                    ),
                  ],
                ),
              ),
              if (mark != null) ...[
                Positioned(
                  left: mark - 1,
                  top: -5,
                  child: Container(width: 2, height: 20, color: c.tx),
                ),
                Positioned(
                  left: mark - 40,
                  width: 80,
                  top: 18,
                  child: Text(
                    l10n.wlUsualMark(points(usual!)),
                    textAlign: TextAlign.center,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// A coloured square and its label, as under a chart.
class LoadLegend extends StatelessWidget {
  const LoadLegend({required this.color, required this.text, super.key});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 5),
      Text(text, style: AppText.secondary.copyWith(color: context.c.mu)),
    ],
  );
}
