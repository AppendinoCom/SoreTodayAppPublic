import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/body_weight_providers.dart';
import '../../data/health/health_body_importer.dart';
import '../../data/health/health_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/proposal_day.dart' show healthStoreName;
import '../common/notice/notice.dart';
import 'health_body_refresh.dart';
import 'health_body_status.dart';

/// Asks to read the body from the health store and reads it. Says so when
/// the store could not be opened, and when nothing came back: Apple Health
/// never tells whether the lifter allowed reading, so the app cannot say
/// it was refused.
Future<void> connectHealthBody(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final store = healthStoreName(l10n);
  final connected = await ref.read(healthBodyAccessProvider).connect();
  final samples = await ref.read(healthBodyRepositoryProvider).all();
  if (connected && samples.isNotEmpty) return;
  connected
      ? notices.info(nothingFromHealthText(l10n, store))
      : notices.error(l10n.hbFailed(store));
}

/// What the lifter reads when the store gave nothing.
String nothingFromHealthText(AppLocalizations l10n, String store) =>
    defaultTargetPlatform == TargetPlatform.android
    ? l10n.hbNothingAndroid(store)
    : l10n.hbNothing(store);

/// Whether the Body page should offer to read the body from the store.
bool offersHealth(HealthBodyReading? reading) =>
    reading == HealthBodyReading.off;

/// The offer to read the body from the store, above logging by hand.
class HealthBodyOffer extends ConsumerWidget {
  const HealthBodyOffer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final store = healthStoreName(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.hbOffer(store),
          style: AppText.secondary.copyWith(color: c.mu),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('body_use_health'),
          onPressed: () => connectHealthBody(context, ref),
          icon: const Icon(Icons.favorite_border_rounded, size: 20),
          label: Text(l10n.hbUse(store)),
        ),
      ],
    );
  }
}

/// While the body is read from the store: where it comes from, that it
/// stays on the phone, and the way to stop. Says so honestly when the store
/// gave nothing.
class HealthBodyNote extends ConsumerWidget {
  const HealthBodyNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final store = healthStoreName(l10n);
    final samples = ref.watch(healthBodySamplesProvider).value;
    final running = ref.watch(healthBodyRefreshProvider).running;
    if (samples == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.favorite_rounded, size: 14, color: c.rd),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  samples.isEmpty
                      ? nothingFromHealthText(l10n, store)
                      : l10n.hbOn(store),
                  key: const Key('body_health_note'),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 22, top: 4),
            child: const HealthBodyStatus(),
          ),
          Wrap(
            spacing: 16,
            children: [
              TextButton(
                key: const Key('body_read_all_health'),
                style: _linkStyle,
                onPressed: running
                    ? null
                    : () => ref
                          .read(healthBodyRefreshProvider.notifier)
                          .refresh(full: true),
                child: Text(l10n.hbReadAll),
              ),
              TextButton(
                key: const Key('body_stop_health'),
                style: _linkStyle,
                onPressed: () =>
                    ref.read(healthBodyAccessProvider).disconnect(),
                child: Text(l10n.hbStop(store)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final _linkStyle = TextButton.styleFrom(
  padding: EdgeInsets.zero,
  visualDensity: VisualDensity.compact,
);

/// A little mark on a weigh-in that came from the store.
class FromHealthMark extends StatelessWidget {
  const FromHealthMark({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.favorite_rounded, size: 11, color: c.rd),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            l10n.hbFrom(healthStoreName(l10n)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ),
      ],
    );
  }
}

/// At the foot of Progress → Body while the body is read from the store:
/// where it comes from, when it was last read and what was read. Reads
/// the store once when the page opens, as the Body page does.
class HealthBodyFootnote extends ConsumerStatefulWidget {
  const HealthBodyFootnote({super.key});

  @override
  ConsumerState<HealthBodyFootnote> createState() => _HealthBodyFootnoteState();
}

class _HealthBodyFootnoteState extends ConsumerState<HealthBodyFootnote> {
  @override
  void initState() {
    super.initState();
    ref.read(healthBodyImporterProvider).run();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    if (ref.watch(healthBodyReadingProvider).value != HealthBodyReading.on) {
      return const SizedBox.shrink();
    }
    return Padding(
      key: const Key('body_health_footnote'),
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.favorite_rounded, size: 14, color: c.rd),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hbFrom(healthStoreName(l10n)),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
                const HealthBodyStatus(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
