import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/heart_rate/strap_link.dart';
import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/settings_widgets.dart';
import 'strap_provider.dart';
import '../common/glass/glass.dart';

/// P3: where the heart rate comes from, the paired strap and Find a strap
/// (docs/WATCH_APP.md §4).
class HeartRateSourcePage extends ConsumerWidget {
  const HeartRateSourcePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final strap = ref.watch(strapProvider);
    final set = ref.read(prefsProvider.notifier).set;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.heartRateSourceTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          padding: const EdgeInsets.all(16).underBars(context),
          children: [
            RadioGroup<HeartRateSource>(
              groupValue: prefs.heartRateSource,
              onChanged: (value) =>
                  set(AppPrefs.keyHeartRateSource, value?.name),
              child: Column(
                children: [
                  for (final source in HeartRateSource.values)
                    RadioListTile<HeartRateSource>(
                      key: Key('hr_source_${source.name}'),
                      value: source,
                      title: Text(_sourceName(l10n, source)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                _explain(l10n, prefs),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
            SettingsGroup(
              label: l10n.strapTitle,
              children: [
                if (prefs.strapId != null)
                  SettingsTile(
                    key: const Key('strap_paired'),
                    icon: Icons.favorite_outline,
                    color: c.rd,
                    tint: c.rdl,
                    title: prefs.strapName ?? l10n.strapTitle,
                    subtitle: _status(l10n, strap),
                    trailing: TextButton(
                      key: const Key('strap_forget'),
                      onPressed: () => ref.read(prefsProvider.notifier).setAll({
                        AppPrefs.keyStrapId: null,
                        AppPrefs.keyStrapName: null,
                      }),
                      child: Text(l10n.strapForget),
                    ),
                  ),
                SettingsTile(
                  key: const Key('strap_find'),
                  icon: Icons.bluetooth_searching,
                  color: c.ac,
                  tint: c.acl,
                  title: l10n.strapFind,
                  subtitle: l10n.strapFindHint,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const _FindStrap()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _sourceName(AppLocalizations l10n, HeartRateSource source) =>
    switch (source) {
      HeartRateSource.automatic => l10n.heartRateSourceAutomatic,
      HeartRateSource.watch => l10n.heartRateSourceWatch,
      HeartRateSource.strap => l10n.heartRateSourceStrap,
      HeartRateSource.none => l10n.heartRateSourceNone,
    };

/// What the choice uses right now, in plain words.
String _explain(AppLocalizations l10n, AppPrefs prefs) {
  final strap = prefs.strapName;
  return switch (prefs.heartRateSource) {
    HeartRateSource.automatic when strap != null => l10n.heartRateUsingStrap(
      strap,
    ),
    HeartRateSource.automatic => l10n.heartRateUsingWatch,
    HeartRateSource.watch => l10n.heartRateUsingWatchOnly,
    HeartRateSource.strap when strap != null => l10n.heartRateUsingStrapOnly(
      strap,
    ),
    HeartRateSource.strap => l10n.heartRateNoStrap,
    HeartRateSource.none => l10n.heartRateUsingNone,
  };
}

/// `Connected · 82 %`.
String _status(AppLocalizations l10n, StrapState strap) => [
  switch (strap.status) {
    StrapStatus.connected => l10n.strapConnected,
    StrapStatus.connecting => l10n.strapConnecting,
    StrapStatus.disconnected => l10n.strapDisconnected,
    StrapStatus.none => l10n.strapNotUsed,
  },
  if (strap.battery case final battery?) '$battery %',
].join(' · ');

/// Scans for straps nearby; tapping one pairs it.
class _FindStrap extends ConsumerWidget {
  const _FindStrap();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.strapFind)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => StreamBuilder<List<StrapFound>>(
          stream: ref.read(strapLinkProvider).scan(),
          builder: (context, snapshot) {
            final found = [...?snapshot.data]
              ..sort((a, b) => (b.rssi ?? -200).compareTo(a.rssi ?? -200));
            if (snapshot.hasError) {
              return Center(child: Text(l10n.strapScanFailed));
            }
            return ListView(
              children: [
                if (snapshot.connectionState != ConnectionState.done)
                  const LinearProgressIndicator(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    found.isEmpty ? l10n.strapSearching : l10n.strapTapToPair,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ),
                for (final strap in found)
                  ListTile(
                    leading: const Icon(Icons.favorite_outline),
                    title: Text(strap.name),
                    subtitle: strap.rssi == null
                        ? null
                        : Text(l10n.strapSignal(_bars(strap.rssi!))),
                    onTap: () async {
                      await ref.read(prefsProvider.notifier).setAll({
                        AppPrefs.keyStrapId: strap.id,
                        AppPrefs.keyStrapName: strap.name,
                      });
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Signal strength as 1–4 bars.
int _bars(int rssi) => rssi > -60
    ? 4
    : rssi > -70
    ? 3
    : rssi > -80
    ? 2
    : 1;
