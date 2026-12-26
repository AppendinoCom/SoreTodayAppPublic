import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/prefs_provider.dart';
import '../../domain/model/effort_tracking.dart';

/// Whether the lifter tracks effort (RIR or RPE) at all, by the app's
/// setting. A program or routine may decide otherwise for itself: below
/// its screen an [EffortShown] says so.
final trackEffortProvider = Provider<bool>(
  (ref) => ref.watch(
    prefsProvider.select((prefs) => prefs.value?.trackEffort ?? true),
  ),
);

/// Tells the widgets below whether effort shows: on the screen or sheet
/// of one program, routine or workout, as that one tracks it.
class EffortShown extends InheritedWidget {
  const EffortShown({required this.isShown, required super.child, super.key});

  final bool isShown;

  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EffortShown>()?.isShown;

  @override
  bool updateShouldNotify(EffortShown oldWidget) =>
      oldWidget.isShown != isShown;
}

/// Whether effort shows here: as the program, routine or workout above
/// decided ([EffortShown]), else as the app's setting says.
bool effortShown(BuildContext context, WidgetRef ref) =>
    EffortShown.maybeOf(context) ?? ref.watch(trackEffortProvider);

/// Whether a program or routine that chose [own] shows effort, where the
/// app's setting is read from [ref].
bool effortShownFor(WidgetRef ref, EffortTracking? own) =>
    tracksEffort(setting: ref.watch(trackEffortProvider), own: own);
