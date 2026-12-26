import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../data/body_providers.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/body/measurement.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import 'body_weight_text.dart';
import 'measurement_text.dart';

/// Opens the sheet that logs measurements of a day (every kind, the blank
/// ones skipped) or, given [measurement], changes or deletes that one.
/// Gives back `true` when it was deleted.
Future<bool?> showMeasurementSheet(
  BuildContext context, {
  Measurement? measurement,
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) => _MeasurementSheet(measurement),
);

class _MeasurementSheet extends ConsumerStatefulWidget {
  const _MeasurementSheet(this.measurement);

  final Measurement? measurement;

  @override
  ConsumerState<_MeasurementSheet> createState() => _MeasurementSheetState();
}

class _MeasurementSheetState extends ConsumerState<_MeasurementSheet> {
  late final CalendarDay _today = CalendarDay.of(ref.read(clockProvider)());
  late CalendarDay _day = widget.measurement?.day ?? _today;
  late final WeightUnit _unit =
      (ref.read(prefsProvider).value ?? const AppPrefs()).weightUnit;
  late final Map<MeasurementKind, TextEditingController> _fields = {
    for (final kind in _kinds) kind: TextEditingController(text: _start(kind)),
  };
  final _invalid = <MeasurementKind>{};

  List<MeasurementKind> get _kinds => switch (widget.measurement) {
    final measurement? => [measurement.kind],
    null => MeasurementKind.values,
  };

  String _start(MeasurementKind kind) {
    final measurement = widget.measurement;
    if (measurement == null) return '';
    return NumberFormat(
      '0.0',
      'en',
    ).format(shownValue(kind, _unit, measurement.value));
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day.at(12, 0),
      firstDate: DateTime(1990),
      lastDate: _today.at(12, 0),
    );
    if (picked != null) setState(() => _day = CalendarDay.of(picked));
  }

  Future<void> _save() async {
    final newId = ref.read(bodyIdProvider);
    final toSave = <Measurement>[];
    _invalid.clear();
    for (final MapEntry(key: kind, value: field) in _fields.entries) {
      if (field.text.trim().isEmpty) continue;
      final value = parseMeasurement(field.text, kind, _unit);
      if (value == null) {
        _invalid.add(kind);
        continue;
      }
      toSave.add(
        Measurement(
          id: widget.measurement?.id ?? newId('bm'),
          day: _day,
          kind: kind,
          value: value,
        ),
      );
    }
    if (_invalid.isNotEmpty || toSave.isEmpty) {
      if (toSave.isEmpty) _invalid.addAll(_kinds.take(1));
      setState(() {});
      return;
    }
    await ref.read(bodyMeasurementRepositoryProvider).saveAll(toSave);
    if (mounted) Navigator.of(context).pop(false);
  }

  Future<void> _delete() async {
    await ref
        .read(bodyMeasurementRepositoryProvider)
        .delete(widget.measurement!.id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final editing = widget.measurement != null;
    final all = ref.watch(measurementsProvider).value ?? const [];
    final replaces = all.any(
      (other) =>
          other.day == _day &&
          _kinds.contains(other.kind) &&
          other.id != widget.measurement?.id,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                editing ? l10n.measureEditTitle : l10n.measureNewTitle,
                style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 22),
              ),
              if (!editing) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.measureNewHint,
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ],
              ListTile(
                key: const Key('measure_day'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.event_rounded, color: c.mu),
                title: Text(
                  l10n.bodyDate,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
                subtitle: Text(
                  weighInDay(l10n, _day, _today),
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                trailing: Icon(Icons.chevron_right_rounded, color: c.li),
                onTap: _pickDay,
              ),
              if (replaces)
                Text(
                  l10n.measureReplaces,
                  style: AppText.caption.copyWith(color: c.am),
                ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final kind in _kinds) _field(l10n, kind, editing),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('measure_save'),
                onPressed: _save,
                child: Text(l10n.bodySave),
              ),
              if (editing)
                TextButton(
                  key: const Key('measure_delete'),
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: c.rd),
                  child: Text(l10n.measureDelete),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(AppLocalizations l10n, MeasurementKind kind, bool editing) =>
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: TextField(
          key: Key('measure_field_${kind.wire}'),
          controller: _fields[kind],
          autofocus: editing,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: measurementName(l10n, kind),
            suffixText: measurementUnit(kind, _unit),
            errorText: _invalid.contains(kind) ? l10n.measureInvalid : null,
          ),
        ),
      );
}
