import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/energy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';

/// The *i* of Energy (board E2): the four things it is made of with
/// today's values, the sum now, and how *By tonight* is worked out.
Future<void> showEnergyInfo(
  BuildContext context,
  EnergyEstimate estimate, {
  bool withPlanned = true,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) =>
      EnergyInfoSheet(estimate: estimate, withPlanned: withPlanned),
);

class EnergyInfoSheet extends StatelessWidget {
  const EnergyInfoSheet({
    required this.estimate,
    this.withPlanned = true,
    super.key,
  });

  final EnergyEstimate estimate;

  /// Whether *By tonight* counts training still planned (not in Wellness
  /// focus, which plans none).
  final bool withPlanned;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final now = estimate.now;
    return SafeArea(
      key: const Key('energy_info_sheet'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 22, color: c.acd),
                const SizedBox(width: 10),
                Text(
                  l10n.enEnergy,
                  style: AppText.section.copyWith(color: c.tx),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(l10n.enInfoIntro, style: AppText.bodySm.copyWith(color: c.tx)),
            ..._parts(l10n, now),
            _Row(
              keyName: 'energy_info_total',
              title: l10n.enInfoNow(clockText(context, estimate.at)),
              value: l10n.enInfoTotal(now.value),
              plain: true,
            ),
            const SizedBox(height: 8),
            Text(
              _tonight(context, l10n),
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
            const SizedBox(height: 12),
            Text(l10n.enInfoFoot, style: AppText.caption.copyWith(color: c.mu)),
            const SizedBox(height: 16),
            OutlinedButton(
              key: const Key('energy_info_done'),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.enGotIt),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _parts(AppLocalizations l10n, Energy now) {
    final stress = now.stress;
    return [
      _Row(
        keyName: 'energy_info_readiness',
        title: l10n.enInfoReadiness,
        sub: l10n.enInfoReadinessSub,
        value: '${now.readiness}',
      ),
      _Row(
        keyName: 'energy_info_training',
        title: l10n.enInfoTraining,
        sub: l10n.enInfoTrainingSub(now.strain.round()),
        value: _minus(l10n, now.trainingPart),
      ),
      _Row(
        keyName: 'energy_info_stress',
        title: l10n.enInfoStress,
        sub: stress == null
            ? l10n.enInfoStressNone
            : l10n.enInfoStressSub(stress),
        value: _minus(l10n, now.stressPart),
      ),
      _Row(
        keyName: 'energy_info_awake',
        title: l10n.enInfoAwake,
        sub: l10n.enInfoAwakeSub(_hours(l10n, now.hoursAwake)),
        value: _minus(l10n, now.awakePart),
      ),
    ];
  }

  String _tonight(BuildContext context, AppLocalizations l10n) {
    final tonight = estimate.tonight;
    final bedtime = estimate.bedtime;
    if (tonight == null || bedtime == null) return l10n.enInfoTonightNone;
    return (withPlanned ? l10n.enInfoTonight : l10n.enInfoTonightDone)(
      clockText(context, bedtime),
      tonight.strain.round(),
      tonight.value,
    );
  }
}

/// Points taken, one decimal: `−27.0`; nothing taken is `0`.
String _minus(AppLocalizations l10n, double points) => points <= 0
    ? '0'
    : l10n.enInfoMinus(NumberFormat('0.0', l10n.localeName).format(points));

/// Hours awake: whole, or one decimal when not.
String _hours(AppLocalizations l10n, double hours) =>
    NumberFormat('0.#', l10n.localeName).format(hours);

class _Row extends StatelessWidget {
  const _Row({
    required this.keyName,
    required this.title,
    required this.value,
    this.sub,
    this.plain = false,
  });

  final String keyName;
  final String title;
  final String? sub;
  final String value;

  /// The sum: not bold, no line under it.
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sub = this.sub;
    return Container(
      key: Key(keyName),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: (plain ? AppText.bodySm : AppText.cardTitleSm)
                      .copyWith(color: c.tx),
                ),
                if (sub != null)
                  Text(sub, style: AppText.caption.copyWith(color: c.mu)),
              ],
            ),
          ),
          Text(
            value,
            key: Key('${keyName}_value'),
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
        ],
      ),
    );
  }
}
