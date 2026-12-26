import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../common/stats/stats_widgets.dart';

/// A card of the Progress tab: a title, a caption that says what it
/// shows, and its content; with [onTap] the whole card opens more.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.title,
    required this.children,
    this.caption,
    this.onTap,
    super.key,
  });

  final String title;
  final String? caption;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return StatsCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.cardTitle.copyWith(color: c.tx)),
                    if (caption != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        caption!,
                        style: AppText.caption.copyWith(color: c.mu),
                      ),
                    ],
                  ],
                ),
              ),
              if (onTap != null)
                Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

/// What a card says while there is not enough to show.
class ProgressEmpty extends StatelessWidget {
  const ProgressEmpty(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Text(text, style: AppText.secondary.copyWith(color: context.c.mu)),
  );
}
