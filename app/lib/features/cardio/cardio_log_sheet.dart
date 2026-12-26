import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/cardio_providers.dart';
import '../../data/providers.dart';
import '../../domain/cardio/cardio_entry.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/formatting.dart';
import '../common/unit_text.dart';
import 'cardio_choice.dart';
import 'cardio_labels.dart';
import 'cardio_metric_fields.dart';
import '../common/notice/notice.dart';

/// Opens the sheet to log a session done without the app, [initial]
/// picked first: any modality, another activity by its name, with only
/// the fields that make sense for it. [liveElsewhere] says under the
/// title that live tracking is in Workouts focus (docs/APP_FOCUS.md part
/// 7), where *Log an activity* is the only way to add one.
Future<void> showCardioLogSheet(
  BuildContext context, {
  CardioModality initial = CardioModality.outdoorRun,
  bool liveElsewhere = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) =>
      _LogSheet(initial: initial, liveElsewhere: liveElsewhere),
);

class _LogSheet extends ConsumerStatefulWidget {
  const _LogSheet({required this.initial, required this.liveElsewhere});

  final CardioModality initial;
  final bool liveElsewhere;

  @override
  ConsumerState<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<_LogSheet> {
  late CardioModality _modality = widget.initial;
  final _name = TextEditingController();
  final _time = TextEditingController();
  final _distance = TextEditingController();
  final _fields = MetricFields();
  bool _yesterday = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _time.dispose();
    _distance.dispose();
    _fields.dispose();
    super.dispose();
  }

  /// A swim is typed in metres; anything else in the lifter's unit.
  bool get _inMetres => _modality == CardioModality.swim;

  num? get _meters {
    final typed = parseNumber(_distance.text);
    if (typed == null || typed <= 0) return null;
    return _inMetres ? typed : ref.read(distanceUnitProvider).toMeters(typed);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final seconds = parseStopwatch(_time.text);
    final name = _name.text.trim();
    final isOther = _modality == CardioModality.other;
    if (seconds == null || seconds <= 0) {
      return setState(() => _error = l10n.cardioLogMissing);
    }
    if (isOther && name.isEmpty) {
      return setState(() => _error = l10n.cardioLogNameMissing);
    }
    final now = ref.read(clockProvider)();
    final end = _yesterday ? now.subtract(const Duration(days: 1)) : now;
    final metrics = _fields.metrics;
    final entry = CardioEntry(
      modality: _modality,
      start: end.subtract(Duration(seconds: seconds)),
      seconds: seconds,
      meters: _meters,
      metrics: metrics.isEmpty ? null : metrics,
    );
    final notices = Notices.of(context);
    final title = isOther ? name : modalityLabel(l10n, _modality);
    final navigator = Navigator.of(context);
    try {
      await ref.read(logCardioEntryProvider)(entry, title);
      navigator.pop();
      notices.show(l10n.cardioLogSaved(title));
    } on Object {
      setState(() => _error = l10n.cardioLogFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = ref.watch(distanceUnitProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cardioLogTitle,
              style: AppText.section.copyWith(color: c.tx),
            ),
            if (widget.liveElsewhere)
              Text(
                l10n.wtTrackLive,
                key: const Key('cardio_log_live_elsewhere'),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            const SizedBox(height: 12),
            CardioChoice<CardioModality>(
              key: const Key('cardio_log_activity'),
              title: l10n.cardioStatsActivity,
              values: CardioModality.values,
              selected: _modality,
              labelOf: (m) => modalityLabel(l10n, m),
              iconOf: modalityIcon,
              onChanged: (m) => setState(() {
                _modality = m;
                _error = null;
              }),
            ),
            if (_modality == CardioModality.other)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(
                  key: const Key('cardio_log_name'),
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.cardioLogName,
                    hintText: l10n.cardioLogNameHint,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.cardioLogToday)),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.cardioLogYesterday),
                ),
              ],
              selected: {_yesterday},
              onSelectionChanged: (v) => setState(() => _yesterday = v.first),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('cardio_log_time'),
              controller: _time,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(labelText: l10n.cardioLogTime),
            ),
            if (_modality.hasDistance)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(
                  key: const Key('cardio_log_distance'),
                  controller: _distance,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.cardioLogDistance(
                      _inMetres
                          ? l10n.unitMeters('').trim()
                          : unit.shownIn(l10n.localeName),
                    ),
                  ),
                ),
              ),
            MetricFieldList(
              modality: _modality,
              fields: _fields,
              onStroke: (stroke) => setState(() => _fields.stroke = stroke),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  key: const Key('cardio_log_error'),
                  style: AppText.secondary.copyWith(color: c.rd),
                ),
              ),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('cardio_log_save'),
              onPressed: _save,
              child: Text(l10n.cardioSave),
            ),
          ],
        ),
      ),
    );
  }
}
