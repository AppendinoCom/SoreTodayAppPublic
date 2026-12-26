import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/plan/emphasis.dart';
import '../../domain/run/day_status.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/sentence_case.dart';

/// A card of the page: white on the gradient with a soft shadow, a hairline
/// border in the dark theme. Tappable when [onTap] is set.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Fill instead of the card colour, for a tinted card.
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final radius = BorderRadius.circular(AppRadii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? c.bd),
        boxShadow: color == null ? context.shadows.card : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// The small capital label above a block.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {this.color, super.key});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.upperIn(context),
    style: AppText.eyebrow.copyWith(color: color ?? context.c.mu),
  );
}

/// A small tinted label.
class TagPill extends StatelessWidget {
  const TagPill(this.label, {this.color, this.tint, this.icon, super.key});

  final String label;

  /// Text colour; muted grey when left out.
  final Color? color;
  final Color? tint;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final foreground = color ?? c.mu;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: tint ?? c.seg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String dayStatusLabel(AppLocalizations l10n, DayStatus status) =>
    switch (status) {
      DayStatus.rest => l10n.restDay,
      DayStatus.planned => l10n.dayPlanned,
      DayStatus.upNext => l10n.upNext,
      DayStatus.inProgress => l10n.dayInProgress,
      DayStatus.done => l10n.dayDone,
      DayStatus.skipped => l10n.daySkipped,
    };

/// Text colour and tint of a status.
(Color, Color) dayStatusColors(AppPalette c, DayStatus status) =>
    switch (status) {
      DayStatus.rest || DayStatus.planned || DayStatus.skipped => (c.mu, c.seg),
      DayStatus.upNext => (c.acd, c.acl),
      DayStatus.inProgress => (c.am, c.aml),
      DayStatus.done => (c.gr, c.grl),
    };

/// Where a day stands, as a pill.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final DayStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, tint) = dayStatusColors(context.c, status);
    return TagPill(
      dayStatusLabel(AppLocalizations.of(context), status),
      color: color,
      tint: tint,
    );
  }
}

/// Where a day stands, as a round mark: a green tick when done, an amber
/// ring while in progress, an accent ring when up next, grey when planned,
/// a skip mark in a faint ring when skipped and a faint dash on a rest day. [label] goes inside an open mark.
class StatusDot extends StatelessWidget {
  const StatusDot(this.status, {this.size = 28, this.label, super.key});

  final DayStatus status;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (Color fill, Color? ring, Color foreground) = switch (status) {
      DayStatus.done => (c.gr, null, c.onAccent),
      DayStatus.inProgress => (c.aml, c.am, c.am),
      DayStatus.upNext => (c.acl, c.ac, c.acd),
      DayStatus.planned => (c.seg, null, c.mu),
      DayStatus.rest => (Colors.transparent, null, c.li),
      DayStatus.skipped => (Colors.transparent, c.li, c.mu),
    };
    // A mark too small to read is a plain dot.
    final Widget? mark = switch (status) {
      _ when size < 18 && status != DayStatus.rest => null,
      DayStatus.done => Icon(
        Icons.check_rounded,
        size: size * 0.6,
        color: foreground,
      ),
      DayStatus.rest => Container(
        width: size * 0.3,
        height: 2,
        decoration: BoxDecoration(
          color: foreground,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
      _ when label != null => Text(
        label!,
        style: AppText.counter.copyWith(
          color: foreground,
          fontSize: size * 0.42,
        ),
      ),
      DayStatus.skipped => Icon(
        Icons.skip_next_rounded,
        size: size * 0.6,
        color: foreground,
      ),
      DayStatus.inProgress => Icon(
        Icons.more_horiz_rounded,
        size: size * 0.6,
        color: foreground,
      ),
      _ => null,
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: ring == null
            ? null
            : Border.all(color: ring, width: size >= 24 ? 2 : 1.5),
      ),
      child: mark,
    );
  }
}

/// A rounded progress bar; [value] in 0..1.
class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {this.color, this.height = 6, super.key});

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: c.seg)),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: value.clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color ?? c.ac,
                    borderRadius: BorderRadius.circular(height / 2),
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

/// A square tinted tile with an icon, leading a row.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {this.color, this.tint, this.size = 40, super.key});

  final IconData icon;
  final Color? color;
  final Color? tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint ?? c.acl,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.5, color: color ?? c.acd),
    );
  }
}

/// A text written by the program's author, with its `**strong**` parts
/// set in a heavier weight. Cut after [maxLines] when given.
class ProgramText extends StatelessWidget {
  const ProgramText(this.text, {required this.style, this.maxLines, super.key});

  final String text;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final piece in splitEmphasis(text))
          TextSpan(
            text: piece.text,
            style: piece.isStrong
                ? TextStyle(fontWeight: FontWeight.w600, color: context.c.tx)
                : null,
          ),
      ],
    ),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: style,
  );
}

/// A text that shows a few lines and opens fully on tap.
class ExpandableText extends StatefulWidget {
  const ExpandableText(this.text, {this.collapsedLines = 3, super.key});

  final String text;
  final int collapsedLines;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => _isOpen = !_isOpen),
    child: AnimatedSize(
      duration: const Duration(milliseconds: 180),
      alignment: Alignment.topCenter,
      child: ProgramText(
        widget.text,
        maxLines: _isOpen ? null : widget.collapsedLines,
        style: AppText.bodySm.copyWith(color: context.c.mu),
      ),
    ),
  );
}

/// The whole-screen states every page of the run shares: loading and a
/// failed load with a way to try again.
class LoadFailed extends StatelessWidget {
  const LoadFailed({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.loadFailed, style: AppText.bodyLg),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
