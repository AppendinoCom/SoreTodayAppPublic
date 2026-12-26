import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/model/planned_set.dart';
import '../../../domain/plan/edit/slot_edit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/cardio_text.dart';
import '../../common/formatting.dart';
import '../../common/unit_text.dart';

/// The target time and distance of a set logged by distance. The fields
/// keep what is typed (`20`, `20:00`); the set gets the seconds and metres
/// it means, and nothing for what cannot be read.
class CardioTargetFields extends ConsumerStatefulWidget {
  const CardioTargetFields({
    required this.set,
    required this.onChanged,
    super.key,
  });

  final PlannedSet set;
  final ValueChanged<PlannedSet> onChanged;

  @override
  ConsumerState<CardioTargetFields> createState() => _CardioTargetFieldsState();
}

class _CardioTargetFieldsState extends ConsumerState<CardioTargetFields> {
  late final TextEditingController _time;
  late final TextEditingController _distance;
  bool _hasFields = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasFields) return;
    _hasFields = true;
    final seconds = widget.set.seconds;
    final meters = widget.set.meters;
    _time = TextEditingController(
      text: seconds == null ? '' : formatStopwatch(seconds),
    );
    _distance = TextEditingController(
      text: meters == null
          ? ''
          : distanceNumber(
              meters,
              ref.read(distanceUnitProvider),
              AppLocalizations.of(context).localeName,
            ),
    );
  }

  @override
  void dispose() {
    _time.dispose();
    _distance.dispose();
    super.dispose();
  }

  void _changed() {
    final unit = ref.read(distanceUnitProvider);
    final shown = parseNumber(_distance.text);
    widget.onChanged(
      patchSet(widget.set, {
        'seconds': parseStopwatch(_time.text),
        'meters': shown == null || shown <= 0 ? null : unit.toMeters(shown),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(distanceUnitProvider);
    Widget field({
      required Key key,
      required TextEditingController controller,
      required String hint,
      required TextInputType keyboard,
      required String allowed,
      int flex = 1,
      String? suffix,
    }) => Expanded(
      flex: flex,
      child: TextField(
        key: key,
        controller: controller,
        keyboardType: keyboard,
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(allowed))],
        onChanged: (_) => _changed(),
        decoration: InputDecoration(
          hintText: hint,
          suffixText: suffix,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 12,
          ),
        ),
      ),
    );
    return Row(
      children: [
        field(
          key: const ValueKey('target-time'),
          controller: _time,
          hint: l10n.cardioTimeHint,
          keyboard: TextInputType.datetime,
          allowed: r'[0-9:.,]',
          flex: 5,
        ),
        const SizedBox(width: 6),
        field(
          key: const ValueKey('target-distance'),
          controller: _distance,
          hint: unit.shownIn(l10n.localeName),
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          allowed: r'[0-9.,]',
          flex: 4,
          suffix: unit.shownIn(l10n.localeName),
        ),
      ],
    );
  }
}
