import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../workout_controller.dart';
import 'cardio_live_page.dart';
import 'workout_cardio_panel.dart';

/// Opens the live cardio view over the workout as soon as it has loaded,
/// when [isOn] (a session just started from the cardio start sheet): the
/// first exercise its timer runs (`runsByTimer`). Once only; Back leaves
/// the workout screen under it.
class OpenLiveOnStart extends ConsumerStatefulWidget {
  const OpenLiveOnStart({
    required this.workoutId,
    required this.isOn,
    required this.child,
    super.key,
  });

  final String workoutId;
  final bool isOn;
  final Widget child;

  @override
  ConsumerState<OpenLiveOnStart> createState() => _OpenLiveOnStartState();
}

class _OpenLiveOnStartState extends ConsumerState<OpenLiveOnStart> {
  ProviderSubscription<AsyncValue<WorkoutView>>? _subscription;

  @override
  void initState() {
    super.initState();
    if (!widget.isOn) return;
    _subscription = ref.listenManual(workoutProvider(widget.workoutId), (
      _,
      next,
    ) {
      final view = next.value;
      if (view == null || view.isFinished) return;
      final sheet = view.sheets.where(runsByTimer).firstOrNull;
      _subscription?.close();
      _subscription = null;
      if (sheet == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CardioLivePage(
              workoutId: widget.workoutId,
              sheetKey: sheet.key,
            ),
          ),
        );
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _subscription?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
