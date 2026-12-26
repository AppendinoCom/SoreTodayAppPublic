import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/cardio/cardio_metrics.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/choices/choice_group.dart';
import '../common/choices/value_row.dart';
import '../common/option_sheet.dart';
import 'cardio_metric_fields.dart';

/// Saves details for one logged segment (its index among the sets) or,
/// with `null`, for the whole session.
typedef SaveCardioDetails = Future<void> Function(
  int? segment,
  CardioMetrics metrics,
);

/// Opens the sheet for what a machine or a watch shows: incline, level,
/// cadence or stroke rate, average heart rate and calories, and for a
/// swim, a ride or a hike the pool, lengths, stroke or climb; for the
/// whole session or one of its logged sets ([logged], by index).
Future<void> showCardioDetailsSheet(
  BuildContext context, {
  required CardioModality modality,
  required List<int> logged,
  required SaveCardioDetails onSave,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) =>
      _DetailsSheet(modality: modality, logged: logged, onSave: onSave),
);

class _DetailsSheet extends StatefulWidget {
  const _DetailsSheet({
    required this.modality,
    required this.logged,
    required this.onSave,
  });

  final CardioModality modality;
  final List<int> logged;
  final SaveCardioDetails onSave;

  @override
  State<_DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<_DetailsSheet> {
  final _fields = MetricFields();
  int? _segment;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final metrics = _fields.metrics;
    if (!metrics.isEmpty) await widget.onSave(_segment, metrics);
    if (mounted) Navigator.of(context).pop();
  }

  // A sheet cannot hand out `null`, so the whole session travels as -1.
  static const _whole = -1;

  String _segmentName(AppLocalizations l10n, int? segment) => segment == null
      ? l10n.cardioWholeSession
      : l10n.cardioSegmentNumber(segment + 1);

  Future<void> _pickSegment() async {
    final l10n = AppLocalizations.of(context);
    final picked = await pickOne<int>(
      context,
      title: l10n.cardioDetailsFor,
      selected: _segment ?? _whole,
      options: [
        SheetOption(_whole, _segmentName(l10n, null)),
        for (final i in widget.logged) SheetOption(i, _segmentName(l10n, i)),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() => _segment = picked == _whole ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cardioDetailsTitle,
              style: AppText.section.copyWith(color: c.tx),
            ),
            const SizedBox(height: 12),
            if (widget.logged.length > 1)
              ChoiceGroup(
                children: [
                  ValueRow(
                    key: const Key('cardio_details_for'),
                    label: l10n.cardioDetailsFor,
                    value: _segmentName(l10n, _segment),
                    onTap: _pickSegment,
                  ),
                ],
              ),
            MetricFieldList(
              modality: widget.modality,
              fields: _fields,
              onStroke: (stroke) => setState(() => _fields.stroke = stroke),
            ),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('cardio_details_save'),
              onPressed: _save,
              child: Text(l10n.cardioSave),
            ),
          ],
        ),
      ),
    );
  }
}
