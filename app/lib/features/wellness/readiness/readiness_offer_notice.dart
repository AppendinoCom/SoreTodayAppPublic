import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../domain/wellness/readiness_confidence.dart';
import '../../../domain/wellness/readiness_offer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
// Today names its planned sessions; the offer names them the same way.
import '../../today/today_text.dart' show upcomingName;
import '../wellness_providers.dart';
import 'readiness_actions.dart';
import 'readiness_providers.dart';

/// The day's offer inside Today's planned session
/// (docs/wellness/READINESS_PLAN.md §11.3, board 14): one component for
/// every level, so the lifter meets the same place, words and undo each
/// time. Offered, never forced; gone once the lifter answers.
class ReadinessOfferNotice extends ConsumerWidget {
  const ReadinessOfferNotice({this.smart = false, super.key});

  /// On the Smart workout screen (§11.6): the lifting offer even with
  /// nothing planned today, without *Move it* when there is nothing to
  /// move.
  final bool smart;

  ReadinessView _view(WidgetRef ref) => smart
      ? ref.watch(smartReadinessViewProvider)
      : ref.watch(readinessViewProvider(ref.watch(wellnessTodayProvider)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = _view(ref);
    final offer = view.offer;
    if (offer == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final hold = offer.kind == ReadinessOfferKind.hold;
    final names = _Names.of(l10n, view);
    final movable =
        !smart ||
        ref
            .watch(readinessViewProvider(ref.watch(wellnessTodayProvider)))
            .plan
            .lifting;
    final choices = [
      for (final choice in offer.choices)
        if (movable || choice != ReadinessChoice.move) choice,
    ];
    final note = _note(l10n, offer.confidence);
    return Container(
      key: const Key('low_day_offer'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: hold ? c.seg : c.aml,
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hold ? Icons.scale_outlined : Icons.eco_outlined,
                size: 20,
                color: hold ? c.tx : c.am,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _title(l10n, offer.kind),
                  key: const Key('readiness_offer_title'),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(
            key: const Key('readiness_offer_body'),
            TextSpan(
              text: _body(l10n, offer.kind, names.cardio),
              children: [
                if (note != null)
                  TextSpan(
                    text: ' $note',
                    style: TextStyle(color: c.mu),
                  ),
              ],
            ),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final choice in choices)
                _ChoiceButton(
                  choice: choice,
                  label: _label(l10n, offer.kind, choice),
                  main: choice == choices.first,
                  onPressed: () => _pick(context, ref, offer.kind, choice),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    ReadinessOfferKind kind,
    ReadinessChoice choice,
  ) async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final view = smart
        ? ref.read(smartReadinessViewProvider)
        : ref.read(readinessViewProvider(ref.read(wellnessTodayProvider)));
    final name = _Names.of(l10n, view).session;
    final actions = ref.read(readinessActionsProvider);
    final undo = NoticeAction(
      onPressed: () => actions.answer(null, smart: smart),
    );
    switch (choice) {
      case ReadinessChoice.move:
        final undoMove = await actions.moveToTomorrow();
        if (undoMove == null) {
          notices.error(l10n.rdCantMove);
        } else {
          notices.show(
            l10n.rdMovedNotice(name),
            action: NoticeAction(onPressed: undoMove),
          );
        }
      case ReadinessChoice.hold:
        await actions.answer(choice, smart: smart);
        notices.show(l10n.rdHeldNotice(name), action: undo);
      case ReadinessChoice.lighter:
        await actions.answer(choice, smart: smart);
        notices.show(
          kind == ReadinessOfferKind.cardio
              ? l10n.rdCardioNotice
              : l10n.rdLighterNotice(name),
          action: undo,
        );
      case ReadinessChoice.rest:
        await actions.answer(choice, smart: smart);
        notices.show(l10n.rdRestNotice, action: undo);
      case ReadinessChoice.asPlanned:
        await actions.answer(choice, smart: smart);
    }
  }
}

/// The names the offer and the answered line use: the session still
/// planned (lifting first, else the cardio), and the cardio.
class _Names {
  const _Names(this.session, this.cardio);

  factory _Names.of(AppLocalizations l10n, ReadinessView view) {
    final cardio = view.plan.cardio;
    final cardioName = cardio == null ? '' : upcomingName(l10n, cardio);
    final lifting = view.plan.liftingName;
    // The Smart workout screen's offer, with nothing planned to name.
    if (lifting != null && lifting.isEmpty) {
      return _Names(l10n.smartTitle, cardioName);
    }
    return _Names(lifting ?? cardioName, cardioName);
  }

  final String session;
  final String cardio;
}

String _title(AppLocalizations l10n, ReadinessOfferKind kind) => switch (kind) {
  ReadinessOfferKind.hold => l10n.rdHoldTitle,
  ReadinessOfferKind.lighter => l10n.rdLighterTitle,
  ReadinessOfferKind.restFirst => l10n.rdRestTitle,
  ReadinessOfferKind.cardio => l10n.rdCardioTitle,
};

String _body(AppLocalizations l10n, ReadinessOfferKind kind, String cardio) =>
    switch (kind) {
      ReadinessOfferKind.hold => l10n.rdHoldBody,
      ReadinessOfferKind.lighter => l10n.rdLighterBody,
      ReadinessOfferKind.restFirst => l10n.rdRestBody,
      ReadinessOfferKind.cardio => l10n.rdCardioBody(cardio),
    };

/// The sentence the body adds when the score is not fully sure (§11.7).
String? _note(AppLocalizations l10n, ReadinessConfidence confidence) =>
    switch (confidence) {
      ReadinessConfidence.learning => l10n.rdNoteLearning,
      ReadinessConfidence.checkInOnly => l10n.rdNoteCheckIn,
      ReadinessConfidence.full || ReadinessConfidence.noScore => null,
    };

String _label(
  AppLocalizations l10n,
  ReadinessOfferKind kind,
  ReadinessChoice choice,
) {
  final cardio = kind == ReadinessOfferKind.cardio;
  return switch (choice) {
    ReadinessChoice.hold => l10n.rdKeepWeights,
    ReadinessChoice.lighter => cardio ? l10n.rdMakeEasier : l10n.rdGoLighter,
    ReadinessChoice.move => l10n.rdMoveIt,
    ReadinessChoice.asPlanned =>
      cardio ? l10n.rdAsPlannedShort : l10n.rdAsPlanned,
    ReadinessChoice.rest => l10n.rdRestToday,
  };
}

/// One of the offer's buttons: the main one filled, *as planned* plain
/// text, the others outlined.
class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.choice,
    required this.label,
    required this.main,
    required this.onPressed,
  });

  final ReadinessChoice choice;
  final String label;
  final bool main;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final key = ValueKey('low_day_${choice.name}');
    const size = Size(0, 40);
    if (main) {
      return FilledButton(
        key: key,
        style: FilledButton.styleFrom(
          backgroundColor: c.tx,
          foregroundColor: c.card,
          minimumSize: size,
        ),
        onPressed: onPressed,
        child: Text(label),
      );
    }
    if (choice == ReadinessChoice.asPlanned) {
      return TextButton(
        key: key,
        style: TextButton.styleFrom(foregroundColor: c.tx, minimumSize: size),
        onPressed: onPressed,
        child: Text(label),
      );
    }
    return OutlinedButton(
      key: key,
      style: OutlinedButton.styleFrom(foregroundColor: c.tx, minimumSize: size),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

/// *Lighter today*, *Weights kept* or *Easier today* on the planned
/// session once the lifter answered so.
class AnsweredTodayChip extends ConsumerWidget {
  const AnsweredTodayChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      readinessViewProvider(ref.watch(wellnessTodayProvider)),
    );
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (key, text, color, tint) = switch (view.chose) {
      ReadinessChoice.lighter when !view.plan.lifting && view.plan.hasCardio =>
        ('easier_today_chip', l10n.rdEasierChip, c.am, c.aml),
      ReadinessChoice.lighter => (
        'lighter_today_chip',
        l10n.rdLighterChip,
        c.am,
        c.aml,
      ),
      ReadinessChoice.hold => (
        'weights_kept_chip',
        l10n.rdHeldChip,
        c.tx,
        c.seg,
      ),
      _ => (null, '', c.tx, c.seg),
    };
    if (key == null) return const SizedBox.shrink();
    return DecoratedBox(
      key: Key(key),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          text,
          style: AppText.secondary.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
