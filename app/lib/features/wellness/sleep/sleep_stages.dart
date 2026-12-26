import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/night_sleep.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';
import '../../common/shrink_text.dart';

/// The four rows a night is drawn in, top to bottom.
enum StageRow { awake, rem, light, deep }

/// The colour of a stage row.
Color stageColor(AppPalette c, StageRow row) => switch (row) {
  StageRow.deep => c.pu,
  StageRow.rem => c.bl,
  StageRow.light => Color.lerp(c.bl, c.card, 0.6)!,
  StageRow.awake => c.am,
};

String stageName(AppLocalizations l10n, StageRow row) => switch (row) {
  StageRow.deep => l10n.slDeep,
  StageRow.rem => l10n.slRem,
  StageRow.light => l10n.slLight,
  StageRow.awake => l10n.slAwake,
};

/// The minutes of each stage of a night with stages.
Map<StageRow, int> stageMinutes(NightSleep night) => {
  StageRow.deep: night.deepMinutes ?? 0,
  StageRow.rem: night.remMinutes ?? 0,
  StageRow.light: night.lightMinutes ?? 0,
  StageRow.awake: night.awakeMinutes,
};

/// The night's stages as one bar, awake to deep, and a legend with their
/// minutes under it.
class StageBar extends StatelessWidget {
  const StageBar({required this.night, super.key});

  final NightSleep night;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final minutes = stageMinutes(night);
    const order = [StageRow.awake, StageRow.rem, StageRow.light, StageRow.deep];
    const legend = [
      StageRow.deep,
      StageRow.rem,
      StageRow.light,
      StageRow.awake,
    ];
    return Column(
      key: const Key('sleep_stage_bar'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 12,
          child: Row(
            children: [
              for (final row in order)
                if (minutes[row]! > 0)
                  Expanded(
                    flex: minutes[row]!,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: stageColor(c, row),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          runSpacing: 4,
          children: [
            for (final row in legend)
              FractionallySizedBox(
                widthFactor: 0.5,
                child: _Legend(
                  color: stageColor(c, row),
                  name: stageName(l10n, row),
                  value: durationText(l10n, minutes[row]!),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.name, required this.value});

  final Color color;
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$name '),
                TextSpan(
                  text: value,
                  style: TextStyle(color: c.tx, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ),
      ],
    );
  }
}

/// The stages over the night: one lane a stage, time running left to
/// right from the night's start to its end. Time between the stored
/// stages is awake.
class Hypnogram extends StatelessWidget {
  const Hypnogram({required this.night, super.key});

  final NightSleep night;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final label = AppText.caption.copyWith(color: c.mu);
    return Column(
      key: const Key('sleep_hypnogram'),
      children: [
        SizedBox(
          height: 112,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 48,
                child: Column(
                  children: [
                    for (final row in StageRow.values)
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ShrinkText(stageName(l10n, row), style: label),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: CustomPaint(
                  painter: _HypnogramPainter(
                    segments: night.stages,
                    total: night.inBedMinutes,
                    colors: {
                      for (final row in StageRow.values)
                        row: stageColor(c, row),
                    },
                    grid: c.bds,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 48),
          child: Row(
            children: [
              Text(clockText(context, night.start), style: label),
              const Spacer(),
              Text(clockText(context, night.end), style: label),
            ],
          ),
        ),
      ],
    );
  }
}

class _HypnogramPainter extends CustomPainter {
  _HypnogramPainter({
    required this.segments,
    required this.total,
    required this.colors,
    required this.grid,
  });

  final List<SleepSegment> segments;
  final int total;
  final Map<StageRow, Color> colors;
  final Color grid;

  static StageRow _row(SleepStageKind kind) => switch (kind) {
    SleepStageKind.deep => StageRow.deep,
    SleepStageKind.rem => StageRow.rem,
    SleepStageKind.light => StageRow.light,
  };

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final lane = size.height / StageRow.values.length;
    final line = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i < StageRow.values.length; i++) {
      final y = lane * i + lane / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    double x(int minute) => size.width * minute / total;
    void block(StageRow row, int from, int minutes) {
      final top = lane * row.index + lane * 0.2;
      final rect = RRect.fromLTRBR(
        x(from),
        top,
        x(from) + (x(minutes) < 2 ? 2 : x(minutes)),
        top + lane * 0.6,
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, Paint()..color = colors[row]!);
    }

    var cursor = 0;
    for (final segment in segments) {
      if (segment.fromMinute > cursor) {
        block(StageRow.awake, cursor, segment.fromMinute - cursor);
      }
      block(_row(segment.kind), segment.fromMinute, segment.minutes);
      cursor = segment.fromMinute + segment.minutes;
    }
    if (cursor < total) block(StageRow.awake, cursor, total - cursor);
  }

  @override
  bool shouldRepaint(_HypnogramPainter old) =>
      old.segments != segments || old.total != total || old.grid != grid;
}
