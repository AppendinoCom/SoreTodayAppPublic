import { useState } from 'react';
import { todayString } from '../../../lib/format';
import type { WeightUnit } from '../../../prefs/appPrefs';
import { useUnits } from '../../../stats/useStats';
import { TextField } from '../../../ui/Fields';
import { Modal } from '../../../ui/Overlay';
import {
  isSensible,
  MEASURE_KINDS,
  measureName,
  measureUnit,
  storedMeasure,
  type MeasureKind,
} from '../../../stats/measures';
import { useBodyLog, type TypedMeasure } from '../useBodyLog';
import { t } from '../../../text/text';

type Typed = Partial<Record<MeasureKind, string>>;

const isFilled = (value: string | undefined): value is string => (value ?? '').trim() !== '';

/** What was filled in, as it is stored; null while there is nothing or a value cannot be one. */
function typedMeasures(typed: Typed, unit: WeightUnit): TypedMeasure[] | null {
  const measures: TypedMeasure[] = [];
  for (const kind of MEASURE_KINDS) {
    const value = typed[kind];
    if (!isFilled(value)) continue;
    if (!isSensible(kind, value)) return null;
    measures.push({ kind, value: storedMeasure(kind, Number(value), unit) });
  }
  return measures.length > 0 ? measures : null;
}

/** The app's form: a day and everything that was measured on it at once. */
export function LogMeasures({
  first = 'body_fat',
  onClose,
}: {
  /** The field the cursor starts in. */
  first?: MeasureKind | undefined;
  onClose: () => void;
}) {
  const unit = useUnits().weight;
  const { logMeasures } = useBodyLog();
  const [day, setDay] = useState(todayString);
  const [typed, setTyped] = useState<Typed>({});
  const measures = typedMeasures(typed, unit);
  const canSave = measures !== null && day !== '' && !logMeasures.isPending;
  return (
    <Modal
      open
      large
      title={t('New measurements')}
      subtitle={t('Fill in what you measured; leave the rest blank.')}
      onClose={onClose}
    >
      <form
        className="space-y-4"
        onSubmit={(event) => {
          event.preventDefault();
          if (canSave) logMeasures.mutate({ day, measures }, { onSuccess: onClose });
        }}
      >
        <TextField
          label={t('Day')}
          type="date"
          className="max-w-52"
          value={day}
          max={todayString()}
          hint={t('Replaces what you logged that day.')}
          onChange={(event) => setDay(event.target.value)}
        />
        <MeasureFields
          first={first}
          typed={typed}
          onType={(kind, value) => setTyped((old) => ({ ...old, [kind]: value }))}
        />
        <div className="flex justify-end gap-2">
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button type="submit" className="btn btn-primary" disabled={!canSave}>
            {logMeasures.isPending ? t('Saving…') : t('Save')}
          </button>
        </div>
      </form>
    </Modal>
  );
}

function MeasureFields({
  first,
  typed,
  onType,
}: {
  first: MeasureKind;
  typed: Typed;
  onType: (kind: MeasureKind, value: string) => void;
}) {
  const unit = useUnits().weight;
  const isWrong = (kind: MeasureKind) => {
    const value = typed[kind];
    return isFilled(value) && !isSensible(kind, value);
  };
  return (
    <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
      {MEASURE_KINDS.map((kind) => (
        <TextField
          key={kind}
          label={`${measureName(kind)} (${measureUnit(kind, unit)})`}
          type="number"
          step="any"
          min="0"
          autoFocus={kind === first}
          value={typed[kind] ?? ''}
          hint={isWrong(kind) ? t('Enter a sensible value') : undefined}
          onChange={(event) => onType(kind, event.target.value)}
        />
      ))}
    </div>
  );
}
