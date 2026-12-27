import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/heart_rate/heart_rate_choice.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Where the live view's heart rate comes from. When the watch stands in
/// for a strap that sends nothing it says so, with an amber dot: a wrist
/// reading can be far off the strap's (it can follow the steps), and the
/// gym's machine may still show the strap.
class HeartSourceLine extends ConsumerWidget {
  const HeartSourceLine({required this.reading, super.key});

  final HeartReading? reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final source = reading?.source;
    final silent = source == null ? null : silentStrapOf(prefs, source);
    final text = switch ((source, silent)) {
      (null, _) => l10n.cardioLiveNoHeart,
      (final from?, final strap?) => l10n.devicesHeartFallback(strap, from),
      (final from?, null) => l10n.cardioLiveSource(from),
    };
    return Text.rich(
      key: const Key('live_heart_source'),
      textAlign: TextAlign.center,
      TextSpan(
        style: AppText.secondary.copyWith(color: c.mu),
        children: [
          if (silent != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(color: c.am, shape: BoxShape.circle),
              ),
            ),
          TextSpan(text: text),
        ],
      ),
    );
  }
}
