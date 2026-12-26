import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/builtin/program_categories.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../run_widgets.dart';
import 'offer_text.dart';

/// A ready-made plan in a list: its name, what it is, and what it is
/// chosen by. One the lifter has already says so.
class PlanCard extends StatelessWidget {
  const PlanCard({
    required this.offer,
    required this.isOwned,
    required this.onTap,
    super.key,
  });

  final PlanOffer offer;
  final bool isOwned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.plan(offer.name),
                    style: AppText.cardTitle.copyWith(color: c.tx),
                  ),
                  if (offer.summary.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        l10n.plan(offer.summary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySm.copyWith(color: c.mu),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      offerFacts(l10n, offer),
                      style: AppText.secondary.copyWith(color: c.tx),
                    ),
                  ),
                  if (isOwned)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: OwnedLine(offer),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.li),
          ],
        ),
      ),
    );
  }
}

/// Says that the lifter has [offer] already, and where.
class OwnedLine extends StatelessWidget {
  const OwnedLine(this.offer, {super.key});

  final PlanOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      children: [
        Icon(Icons.check_rounded, size: 16, color: c.acd),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            ownedText(l10n, offer),
            style: AppText.secondary.copyWith(
              color: c.acd,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// `In your programs` or `In your routines`.
String ownedText(AppLocalizations l10n, PlanOffer offer) =>
    offer.type == ProgramType.routines ? l10n.ppInRoutines : l10n.bpOwned;
