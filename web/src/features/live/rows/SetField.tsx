import type { KeyboardEvent } from 'react';
import { choiceNamed } from '../../../live/sets/choices';
import type { SetField as Field } from '../../../live/sets/setEntry';
import type { TypedSet } from '../../../live/outbox/typedSets';
import type { LiveExercise } from '../../../api/types';
import { cn } from '../../../ui/cn';
import { fieldMarks } from './setFocus';

interface SetFieldProps {
  field: Field;
  exercise: LiveExercise;
  row: string;
  label: string;
  value: string;
  /** What a tick logs while the field is empty. */
  hint: string;
  logged: boolean;
  onType: (part: TypedSet) => void;
  onLeave: () => void;
  onKeyDown: (event: KeyboardEvent<HTMLInputElement | HTMLSelectElement>) => void;
}

const MODE = { decimal: 'decimal', whole: 'numeric', text: 'text', clock: 'numeric' } as const;

/** A load picked from a list, with the colour of the band beside it. */
function ChoiceSelect(props: SetFieldProps) {
  const { field, exercise, row, label, value, hint, logged, onType, onLeave, onKeyDown } = props;
  const values = exercise.choices ?? [];
  const named = choiceNamed(values, value || hint);
  const shown = named?.label ?? (value || hint);
  const color = named?.color ?? null;
  const isListed = shown === '' || named !== undefined;
  return (
    <span className="set-choice">
      {color && <span aria-hidden className="set-swatch" style={{ background: color }} />}
      <select
        {...fieldMarks(row, field.id)}
        className={cn('set-field', logged && 'set-field-done', !value && 'text-li')}
        data-colored={color ? '' : undefined}
        aria-label={label}
        value={shown}
        onChange={(event) => onType({ load: event.target.value })}
        onBlur={onLeave}
        onKeyDown={onKeyDown}
      >
        <option value="">–</option>
        {!isListed && <option value={shown}>{shown}</option>}
        {values.map((each) => (
          <option key={each.label} value={each.label}>
            {each.label}
          </option>
        ))}
      </select>
    </span>
  );
}

/** One field of a set. Empty, it shows in grey what a tick would log. */
export function SetField(props: SetFieldProps) {
  const { field, row, label, value, hint, logged, onType, onLeave, onKeyDown } = props;
  if (field.kind === 'choice') return <ChoiceSelect {...props} />;
  return (
    <input
      {...fieldMarks(row, field.id)}
      type="text"
      inputMode={MODE[field.kind]}
      enterKeyHint="next"
      autoComplete="off"
      className={cn('set-field', logged && 'set-field-done')}
      aria-label={label}
      placeholder={hint}
      value={value}
      onChange={(event) => onType({ [field.id]: event.target.value })}
      onFocus={(event) => event.target.select()}
      onBlur={onLeave}
      onKeyDown={onKeyDown}
    />
  );
}
