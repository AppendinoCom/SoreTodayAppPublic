import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/health/health_body_importer.dart';
import '../../data/health/health_log.dart';
import '../../data/health/health_providers.dart';
import '../../data/providers.dart';

/// The lifter's last read of the body from the store, asked for by a pull
/// or by "Read everything again": whether it runs and how it went. Reads
/// the app makes on its own (at start, on resume) leave it as it is; they
/// show in [healthBodyLastReadProvider].
class BodyRefreshState {
  const BodyRefreshState({this.running = false, this.result});

  final bool running;

  /// How the last asked-for read went; `null` before the first.
  final BodyImportResult? result;
}

final healthBodyRefreshProvider =
    NotifierProvider<HealthBodyRefresh, BodyRefreshState>(
      HealthBodyRefresh.new,
    );

class HealthBodyRefresh extends Notifier<BodyRefreshState> {
  @override
  BodyRefreshState build() => const BodyRefreshState();

  /// Reads the body from the store now: from a while before the last read,
  /// or all of its history with [full].
  Future<void> refresh({bool full = false}) async {
    if (state.running) return;
    state = BodyRefreshState(running: true, result: state.result);
    final importer = ref.read(healthBodyImporterProvider);
    final result = await importer.run(full: full);
    if (ref.mounted) state = BodyRefreshState(result: result);
  }
}

/// When the store last answered a read of the body; `null` before the
/// first. Kept current.
final healthBodyLastReadProvider = StreamProvider<DateTime?>((ref) async* {
  ref.watch(dataEpochProvider);
  final log = ref.watch(healthLogProvider);
  yield await log.since(HealthRecordKind.bodyChecked);
  await for (final _ in log.changes()) {
    yield await log.since(HealthRecordKind.bodyChecked);
  }
});

bool _never(ScrollNotification _) => false;

/// Pull to read the body from the store again, while it is read; [child]
/// as it is otherwise. [child] must scroll always, so the pull works on a
/// short page too.
class HealthBodyRefreshable extends ConsumerWidget {
  const HealthBodyRefreshable({
    required this.child,
    this.edgeOffset = 0,
    super.key,
  });

  final Widget child;

  /// Where the spinner starts: below a header the page scrolls under.
  final double edgeOffset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on =
        ref.watch(healthBodyReadingProvider).value == HealthBodyReading.on;
    // Always in the tree, so the page under it is not built anew when the
    // reading state loads; it only answers a pull while the body is read.
    return RefreshIndicator(
      notificationPredicate: on ? defaultScrollNotificationPredicate : _never,
      edgeOffset: edgeOffset,
      onRefresh: () => ref.read(healthBodyRefreshProvider.notifier).refresh(),
      child: child,
    );
  }
}
