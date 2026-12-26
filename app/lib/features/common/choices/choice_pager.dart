import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Steps through an ordered sequence one at a time:
/// `‹  Week 3 of 12  ›`, with an optional line under the title.
class ChoicePager extends StatelessWidget {
  const ChoicePager({
    required this.title,
    required this.onPrevious,
    required this.onNext,
    this.subtitle,
    this.subtitleColor,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Color? subtitleColor;

  /// `null` at the first item.
  final VoidCallback? onPrevious;

  /// `null` at the last item.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final subtitle = this.subtitle;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.bd),
        boxShadow: context.shadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            _Arrow(
              key: const Key('pager_previous'),
              icon: Icons.chevron_left_rounded,
              label: l10n.choicePrevious,
              onTap: onPrevious,
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  children: [
                    Text(
                      title,
                      key: const Key('pager_title'),
                      textAlign: TextAlign.center,
                      style: AppText.section.copyWith(color: c.tx),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: AppText.secondary.copyWith(
                          color: subtitleColor ?? c.mu,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _Arrow(
              key: const Key('pager_next'),
              icon: Icons.chevron_right_rounded,
              label: l10n.choiceNext,
              onTap: onNext,
            ),
          ],
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final onTap = this.onTap;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: c.seg,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
          child: SizedBox.square(
            dimension: 44,
            child: Icon(icon, color: onTap == null ? c.li : c.acd),
          ),
        ),
      ),
    );
  }
}
