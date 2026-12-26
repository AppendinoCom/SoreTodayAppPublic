import { formatClock } from '../../lib/format';
import { TextCell } from '../../ui/TextCell';
import { parseSeconds } from '../cells';
import { INPUT_MODES, type SlotDocument } from '../model';
import { listOf, withList } from '../choices';
import { ChoiceListEditor } from '../ChoiceListEditor';
import { slotRules } from '../rules';
import { SlotRule } from '../RuleField';
import { withInputMode } from '../sets';
import { setField, type OnSlotChange } from '../slotPatches';
import { roundRest, setRoundRest, supersetOf } from '../supersets';
import { programTechniques, withNewTechnique } from '../techniques';
import { TechniqueSelect, TechniqueText } from '../TechniqueSelect';
import { applyDayEdit } from '../programResolve';
import { changeSlot } from '../slotPatches';
import { useDesk } from './useDesk';
import { andList } from '../../text/lists';
import { t } from '../../text/text';

interface FieldProps {
  slot: SlotDocument;
  onChange: OnSlotChange;
}

/** A name on the left and its control on the right, one line. */
function Line({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="grid grid-cols-[104px_minmax(0,1fr)] items-center gap-2 py-[3px] text-[13px]">
      <span className="text-mu">{label}</span>
      {children}
    </div>
  );
}

export function Choice({
  label,
  value,
  options,
  onPick,
}: {
  label: string;
  value: string;
  options: readonly (readonly [string, string])[];
  onPick: (value: string) => void;
}) {
  return (
    <Line label={label}>
      <select
        className="cell-field cell-field-boxed cell-select"
        aria-label={label}
        value={value}
        onChange={(event) => onPick(event.target.value)}
      >
        {options.map(([option, text]) => (
          <option key={option} value={option}>
            {text}
          </option>
        ))}
      </select>
    </Line>
  );
}

/** The named technique of the last sets, picked from the program's own or added to it. */
export function TechniqueField({ slot, onChange }: FieldProps) {
  const desk = useDesk();
  if (desk.kind === 'routine') return null;
  const techniques = programTechniques(desk.program);
  const create = (name: string) => {
    const { program, use } = withNewTechnique(desk.program, name);
    desk.edit(
      applyDayEdit(program, desk.dayId, desk.reachWeeks, changeSlot(slot.id, use)),
      t('add the technique {name}', { name: name.trim() }),
    );
  };
  return (
    <>
      <Line label={t('Technique')}>
        <TechniqueSelect
          techniques={techniques}
          value={slot.technique ?? ''}
          selectClass="cell-field cell-field-boxed cell-select"
          fieldClass="cell-field cell-field-boxed"
          onPick={(id) => onChange(setField('technique', id), t('change the technique'))}
          onCreate={create}
        />
      </Line>
      <TechniqueText techniques={techniques} id={slot.technique ?? ''} />
    </>
  );
}

const MODE_NAMES: Record<string, string> = {
  numeric: t('Weight and reps'),
  time: t('Time'),
  text: t('Load in words'),
  distance: t('Time and distance'),
  choice: t('Pick from a list'),
};

/** How sets are logged, and the list to pick from for that mode. */
export function InputModeField({ slot, onChange }: FieldProps) {
  const mode = slot.input ?? 'numeric';
  return (
    <>
      <Choice
        label={t('Logged as')}
        value={mode}
        options={INPUT_MODES.map((value) => [value, MODE_NAMES[value] ?? value] as const)}
        onPick={(value) =>
          onChange((entry) => withInputMode(entry, value), t('change how sets are logged'))
        }
      />
      {mode === 'choice' && (
        <ChoiceListEditor
          list={listOf(slot.choices)}
          field="cell-field cell-field-boxed"
          onChange={(list) => onChange((entry) => withList(entry, list), t('change the list'))}
        />
      )}
    </>
  );
}

/** The rule of this exercise; without one it follows its day or routine. */
export function ProgressionField({ slot, onChange }: FieldProps) {
  const { day, kind } = useDesk();
  const whole = { what: kind === 'routine' ? 'routine' : 'day', rule: day.progression } as const;
  if (slotRules(slot, whole).length === 0) return null;
  return (
    <>
      <span className="mt-1.5 block pb-1 text-[13px] text-mu">{t('Progression')}</span>
      <SlotRule
        slot={slot}
        whole={whole}
        className="cell-field cell-field-boxed"
        onChange={(change) => onChange(change, t('change the progression'))}
      />
    </>
  );
}

/** The superset an exercise is in: who else, one rest after each round, and the way to them all. */
export function SupersetFields({ slot, onRounds }: { slot: SlotDocument; onRounds: () => void }) {
  const desk = useDesk();
  const members = supersetOf(desk.day, slot.id);
  if (members.length === 0) return null;
  const others = members.filter((member) => member.id !== slot.id).map(desk.nameOf);
  const rest = roundRest(members);
  return (
    <>
      <h3 className="desk-label">
        {t('Superset')}
        <button
          type="button"
          className="btn btn-ghost btn-sm ml-auto px-1.5 py-0.5"
          onClick={onRounds}
        >
          {t('Edit by round')}
        </button>
      </h3>
      <p className="py-[3px] text-[13px]">{t('With {names}', { names: andList(others) })}</p>
      <Line label={t('Round rest')}>
        <TextCell
          boxed
          value={rest === null ? '' : formatClock(rest)}
          label={t('Rest after a round of the superset')}
          placeholder={t('None')}
          isValid={(text) => text.trim() === '' || parseSeconds(text) !== undefined}
          onCommit={(text) =>
            desk.editDay(
              setRoundRest(slot.id, text.trim() === '' ? null : (parseSeconds(text) ?? null)),
              t('change the rest of the superset'),
            )
          }
        />
      </Line>
    </>
  );
}

/** The note for this exercise and its rest in words. */
export function NoteFields({ slot, onChange }: FieldProps) {
  const { exerciseOf } = useDesk();
  return (
    <>
      <h3 className="desk-label">{t('Note')}</h3>
      <textarea
        className="cell-field cell-field-boxed"
        rows={3}
        aria-label={t('Note for this exercise')}
        placeholder={exerciseOf(slot)?.note ?? t('What to watch for')}
        value={slot.note ?? ''}
        onChange={(event) =>
          onChange(setField('note', event.target.value), t('change the note'), `note-${slot.id}`)
        }
      />
      {slot.input !== 'distance' && (
        <Line label={t('Rest in words')}>
          <TextCell
            boxed
            value={slot.restNote ?? ''}
            label={t('Rest in words')}
            placeholder={t('2-3 min')}
            onCommit={(text) =>
              onChange(setField('restNote', text.trim()), t('change the rest note'))
            }
          />
        </Line>
      )}
    </>
  );
}
