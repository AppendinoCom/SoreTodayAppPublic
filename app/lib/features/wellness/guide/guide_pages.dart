import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_widgets.dart';
import 'guide_logic.dart';

/// 1. What you get: *Turn on Wellness* or *Not now*.
class WhatYouGetPage extends StatelessWidget {
  const WhatYouGetPage({
    required this.busy,
    required this.onTurnOn,
    required this.onNotNow,
    super.key,
  });

  final bool busy;
  final VoidCallback onTurnOn;
  final VoidCallback onNotNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return GuidePageFrame(
      title: l10n.wgWhatTitle,
      body: l10n.wgWhatBody,
      primary: l10n.wgTurnOn,
      primaryKey: 'wg_turn_on',
      onPrimary: busy ? null : onTurnOn,
      secondary: l10n.wgNotNow,
      secondaryKey: 'wg_not_now',
      onSecondary: busy ? null : onNotNow,
      children: [
        GuideList(
          rows: [
            GuideRow(
              icon: Icons.today_rounded,
              color: c.acd,
              title: l10n.wgWhatToday,
              hint: l10n.wgWhatTodayHint,
            ),
            GuideRow(
              icon: Icons.eco_outlined,
              color: c.am,
              title: l10n.wgWhatLighter,
              hint: l10n.wgWhatLighterHint,
            ),
            GuideRow(
              icon: Icons.speed_rounded,
              color: c.acd,
              title: l10n.wgWhatTab,
              hint: l10n.wgWhatTabHint,
            ),
          ],
        ),
      ],
    );
  }
}

/// 2. Connect Apple Health or Health Connect: what is read and why.
class ConnectPage extends StatelessWidget {
  const ConnectPage({
    required this.busy,
    required this.onConnect,
    required this.onSkip,
    super.key,
  });

  final bool busy;
  final VoidCallback onConnect;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final store = healthStoreName(l10n);
    return GuidePageFrame(
      icon: Icons.favorite_border_rounded,
      iconColor: c.rd,
      iconTint: c.rdl,
      title: l10n.wlConnect(store),
      body: l10n.wgConnectBody,
      primary: l10n.wlConnect(store),
      primaryKey: 'wg_connect',
      onPrimary: busy ? null : onConnect,
      secondary: l10n.obSkip,
      secondaryKey: 'wg_connect_skip',
      onSecondary: busy ? null : onSkip,
      note: l10n.wgConnectNote(store),
      children: [
        GuideList(
          rows: [
            GuideRow(
              icon: Icons.bedtime_outlined,
              color: c.pu,
              title: l10n.wgReadSleep,
              hint: l10n.wgReadSleepHint,
            ),
            GuideRow(
              icon: Icons.favorite_border_rounded,
              color: c.rd,
              title: l10n.wgReadHeart,
              hint: l10n.wgReadHeartHint,
            ),
            GuideRow(
              icon: Icons.air_rounded,
              color: c.acd,
              title: l10n.wgReadBody,
              hint: l10n.wgReadBodyHint,
            ),
            GuideRow(
              icon: Icons.sync_rounded,
              color: c.acd,
              title: l10n.wgWrites,
              hint: l10n.wgWritesHint,
            ),
          ],
        ),
      ],
    );
  }
}

/// 3. Check in each morning: *Turn on* or *Skip*. The first start words
/// it for Wellness focus with [body] and [skipLabel], and puts what
/// follows the sample questions in [below].
class CheckInPage extends StatelessWidget {
  const CheckInPage({
    required this.busy,
    required this.onTurnOn,
    required this.onSkip,
    this.body,
    this.skipLabel,
    this.below = const [],
    super.key,
  });

  final bool busy;
  final VoidCallback onTurnOn;
  final VoidCallback onSkip;
  final String? body;
  final String? skipLabel;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return GuidePageFrame(
      icon: Icons.check_rounded,
      iconColor: c.acd,
      iconTint: c.acl,
      title: l10n.wgCheckInTitle,
      body: body ?? l10n.wgCheckInBody,
      primary: l10n.wgTurnOnCheckIn,
      primaryKey: 'wg_check_in_on',
      onPrimary: busy ? null : onTurnOn,
      secondary: skipLabel ?? l10n.obSkip,
      secondaryKey: 'wg_check_in_skip',
      onSecondary: busy ? null : onSkip,
      note: l10n.wgCheckInNote,
      children: [
        // The questions as they will look; for show, nothing to tap.
        ExcludeSemantics(
          child: StatsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.ciOverline,
                  style: AppText.eyebrow.copyWith(color: c.acd),
                ),
                const SizedBox(height: 10),
                RatingRow(
                  id: 'guide_soreness',
                  label: l10n.ciSoreness,
                  low: l10n.ciSorenessLow,
                  high: l10n.ciSorenessHigh,
                  value: null,
                ),
                const SizedBox(height: 12),
                RatingRow(
                  id: 'guide_rested',
                  label: l10n.ciRested,
                  low: l10n.ciRestedLow,
                  high: l10n.ciRestedHigh,
                  value: null,
                ),
              ],
            ),
          ),
        ),
        ...below,
      ],
    );
  }
}

/// 4. Wellness is on: what was chosen, and where it all lives.
class DonePage extends ConsumerWidget {
  const DonePage({required this.flow, required this.onContinue, super.key});

  final GuideFlow flow;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    GuideRow row(String title, String hint, {required bool on}) => GuideRow(
      icon: on ? Icons.check_rounded : Icons.remove_rounded,
      color: on ? c.acd : c.li,
      title: title,
      hint: hint,
    );
    return GuidePageFrame(
      icon: Icons.check_rounded,
      iconColor: c.onAccent,
      iconTint: c.ac,
      title: l10n.wgDoneTitle,
      body: l10n.wgDoneBody,
      primary: l10n.obContinue,
      primaryKey: 'wg_done',
      onPrimary: onContinue,
      children: [
        GuideList(
          rows: [
            if (flow.canConnect)
              row(
                healthStoreName(l10n),
                flow.connected ? l10n.wgConnected : l10n.wgNotConnected,
                on: flow.connected,
              ),
            row(
              l10n.wgMorningCheckIn,
              flow.checkIn ? l10n.wlRowOn : l10n.wlRowOff,
              on: flow.checkIn,
            ),
            row(l10n.wgSorenessOnToday, l10n.wlRowOn, on: true),
            row(l10n.wgWhatTab, l10n.wgTabAdded, on: true),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          l10n.wgWhere,
          key: const Key('wg_where'),
          style: AppText.bodySm.copyWith(color: c.tx),
        ),
      ],
    );
  }
}

/// A page of the guide: an icon, a title and its line, what is under them,
/// a note, and the buttons at the foot.
class GuidePageFrame extends StatelessWidget {
  const GuidePageFrame({
    required this.title,
    required this.body,
    required this.primary,
    required this.primaryKey,
    required this.onPrimary,
    required this.children,
    this.icon,
    this.iconColor,
    this.iconTint,
    this.note,
    this.secondary,
    this.secondaryKey,
    this.onSecondary,
    super.key,
  });

  final IconData? icon;
  final Color? iconColor;
  final Color? iconTint;
  final String title;
  final String body;
  final List<Widget> children;
  final String? note;
  final String primary;
  final String primaryKey;
  final VoidCallback? onPrimary;
  final String? secondary;
  final String? secondaryKey;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final icon = this.icon;
    final note = this.note;
    final secondary = this.secondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            children: [
              if (icon != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: iconTint,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(icon, color: iconColor, size: 28),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: AppText.screenTitle.copyWith(color: c.tx),
                ),
              ),
              const SizedBox(height: 8),
              Text(body, style: AppText.bodyLg.copyWith(color: c.mu)),
              const SizedBox(height: 20),
              ...children,
              if (note != null) ...[
                const SizedBox(height: 10),
                Text(note, style: AppText.caption.copyWith(color: c.mu)),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                key: ValueKey(primaryKey),
                onPressed: onPrimary,
                child: Text(primary),
              ),
              if (secondary != null) ...[
                const SizedBox(height: 6),
                TextButton(
                  key: secondaryKey == null ? null : ValueKey(secondaryKey!),
                  onPressed: onSecondary,
                  child: Text(secondary),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A card of rows, each an icon, a title and a line, divided.
class GuideList extends StatelessWidget {
  const GuideList({required this.rows, super.key});

  final List<GuideRow> rows;

  @override
  Widget build(BuildContext context) => StatsCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          rows[i],
        ],
      ],
    ),
  );
}

class GuideRow extends StatelessWidget {
  const GuideRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.hint,
    super.key,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.cardTitleSm.copyWith(color: c.tx)),
                const SizedBox(height: 2),
                Text(hint, style: AppText.secondary.copyWith(color: c.mu)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
