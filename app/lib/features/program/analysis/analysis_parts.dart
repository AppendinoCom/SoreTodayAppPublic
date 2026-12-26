import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/analysis/plan_analysis.dart';
import '../run_widgets.dart';
import 'analysis_text.dart';
import 'finding_text.dart';

/// The status of a check as a small tinted label.
class StatusPill extends StatelessWidget {
  const StatusPill({required this.status, required this.words, super.key});

  final CheckStatus status;
  final AnalysisWords words;

  @override
  Widget build(BuildContext context) {
    final (color, tint) = statusColors(context, status);
    return TagPill(
      words.status(status),
      color: color,
      tint: tint,
      icon: statusIcon(status),
    );
  }
}

/// The heading of a part of the plan check, with a line under it.
class AnalysisSection extends StatelessWidget {
  const AnalysisSection({
    required this.title,
    required this.child,
    this.hint,
    this.trailing,
    super.key,
  });

  final String title;
  final String? hint;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppText.section.copyWith(color: c.tx),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Text(
                hint!,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            )
          else
            const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// One finding: what was found, why it matters, what would help and the
/// weeks it shows in.
class FindingTile extends StatelessWidget {
  const FindingTile({
    required this.finding,
    required this.words,
    this.compact = false,
    super.key,
  });

  final Finding finding;
  final AnalysisWords words;

  /// Title and fix only, for the card.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final text = words.describe(finding);
    final (color, _) = statusColors(context, finding.status);
    final weeks = words.weeksOf(finding);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(statusIcon(finding.status), size: 20, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.title,
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
              if (!compact) ...[
                const SizedBox(height: 3),
                Text(text.body, style: AppText.bodySm.copyWith(color: c.mu)),
              ],
              if (text.fix case final fix?) ...[
                const SizedBox(height: 6),
                _FixLine(fix),
              ],
              if (!compact && (weeks != null || finding.isGuideline)) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (weeks != null) TagPill(weeks),
                    if (finding.isGuideline)
                      TagPill(words.l10n.anGuideline, icon: Icons.info_outline),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FixLine extends StatelessWidget {
  const _FixLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(Icons.lightbulb_outline_rounded, size: 16, color: c.ac),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: AppText.bodySm.copyWith(color: c.tx)),
        ),
      ],
    );
  }
}

/// A light horizontal track with a filled bar to [value] of [scale], a
/// shaded [band] behind it and a [marker] line where one is given.
class BandBar extends StatelessWidget {
  const BandBar({
    required this.value,
    required this.scale,
    required this.color,
    this.band,
    this.height = 10,
    super.key,
  });

  final double value;
  final double scale;
  final Color color;
  final Band? band;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    double at(double v) => scale <= 0 ? 0 : (v / scale).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final lo = at(band?.min ?? 0), hi = at(band?.max ?? scale);
        return SizedBox(
          height: height,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: c.seg,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
              if (band != null)
                Positioned(
                  left: width * lo,
                  width: width * (hi - lo),
                  top: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: c.gr.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                width: width * at(value),
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
