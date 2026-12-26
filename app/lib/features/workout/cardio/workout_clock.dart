import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/model/workout_time.dart';
import '../../common/cardio_text.dart';

/// A workout's active time as a clock, `12:05` (`1:02:30` past an hour),
/// ticking each second while the workout runs and still once it is paused
/// or finished. The time a cardio-only workout shows everywhere.
class WorkoutClock extends ConsumerStatefulWidget {
  const WorkoutClock({required this.workout, this.style, super.key});

  final Workout workout;
  final TextStyle? style;

  @override
  ConsumerState<WorkoutClock> createState() => _WorkoutClockState();
}

class _WorkoutClockState extends ConsumerState<WorkoutClock> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Redraws only when the shown second changes: a still clock (a paused
    // or finished workout) asks for no frames.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _text() != _shown) setState(() {});
    });
  }

  String? _shown;

  String _text() {
    final workout = widget.workout;
    final end = workout.completedAt ?? ref.read(clockProvider)();
    return formatStopwatch(activeTime(workout, end).inSeconds);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(clockProvider);
    final text = _shown = _text();
    return Text(text, key: const Key('workout_clock'), style: widget.style);
  }
}
