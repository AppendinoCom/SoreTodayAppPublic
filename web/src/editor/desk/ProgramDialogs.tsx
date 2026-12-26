import { Plus, X } from 'lucide-react';
import { useState } from 'react';
import { TextAreaField, TextField } from '../../ui/Fields';
import { Modal } from '../../ui/Overlay';
import { TextCell } from '../../ui/TextCell';
import { EffortField } from '../EffortField';
import { describeProgram, renameProgram, setProgramEffort, setProgramVersion } from '../program';
import {
  programSchedule,
  scheduleDay,
  withDefaultSchedule,
  withoutSchedule,
  type ScheduleEntry,
} from '../schedule';
import {
  addTechnique,
  programTechniques,
  removeTechnique,
  techniqueUses,
  updateTechnique,
  type Technique,
} from '../techniques';
import { useDesk } from './useDesk';
import { countOfExercises } from '../../text/counts';
import { t, tc } from '../../text/text';

const Done = ({ onClose }: { onClose: () => void }) => (
  <button type="button" className="btn btn-secondary" onClick={onClose}>
    {t('Done')}
  </button>
);

function TechniqueRow({ technique }: { technique: Technique }) {
  const { program, edit } = useDesk();
  const { id, name } = technique;
  const uses = techniqueUses(program, id);
  return (
    <li className="border-b border-line py-3">
      <div className="flex items-center gap-2">
        <TextCell
          boxed
          className="flex-1 font-medium"
          value={name}
          label={t('Name of the technique')}
          isValid={(text) => text.trim() !== ''}
          onCommit={(text) =>
            edit(updateTechnique(program, id, { name: text.trim() }), t('rename {name}', { name }))
          }
        />
        <span className="shrink-0 text-xs text-mu">
          {uses === 0 ? t('Not used') : countOfExercises(uses)}
        </span>
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Remove {name}', { name })}
          title={t('Takes it off every exercise too')}
          onClick={() =>
            edit(removeTechnique(program, id), t('remove the technique {name}', { name }))
          }
        >
          <X size={14} />
        </button>
      </div>
      <textarea
        className="cell-field cell-field-boxed mt-1.5"
        rows={2}
        aria-label={t('What {name} means', { name })}
        placeholder={t('How it is done')}
        value={technique.description ?? ''}
        onChange={(event) =>
          edit(
            updateTechnique(program, id, { description: event.target.value }),
            t('describe {name}', { name }),
            `technique-${id}`,
          )
        }
      />
    </li>
  );
}

/** The named ways to do the last sets that the program's exercises refer to. */
export function TechniquesDialog({ onClose }: { onClose: () => void }) {
  const { program, edit } = useDesk();
  const [name, setName] = useState('');
  const techniques = programTechniques(program);
  const add = () => {
    if (name.trim() === '') return;
    edit(addTechnique(program, name.trim()), t('add the technique {name}', { name: name.trim() }));
    setName('');
  };
  return (
    <Modal open title={t('Techniques')} onClose={onClose} footer={<Done onClose={onClose} />}>
      <ul>
        {techniques.map((technique) => (
          <TechniqueRow key={technique.id} technique={technique} />
        ))}
      </ul>
      <form
        className="flex gap-2 pt-3"
        onSubmit={(event) => {
          event.preventDefault();
          add();
        }}
      >
        <input
          className="cell-field cell-field-boxed flex-1"
          aria-label={t('Name of a new technique')}
          placeholder={t('New technique, e.g. Lengthened partials')}
          value={name}
          onChange={(event) => setName(event.target.value)}
        />
        <button type="submit" className="btn btn-secondary" disabled={name.trim() === ''}>
          <Plus size={14} /> {t('Add')}
        </button>
      </form>
    </Modal>
  );
}

const WEEKDAYS = [
  t('Monday'),
  t('Tuesday'),
  t('Wednesday'),
  t('Thursday'),
  t('Friday'),
  t('Saturday'),
  t('Sunday'),
];

function ScheduleRow({
  entry,
  index,
  longer,
}: {
  entry: ScheduleEntry;
  index: number;
  /** The schedule takes more than one week, so the weekday alone does not say which. */
  longer: boolean;
}) {
  const { program, edit } = useDesk();
  const weekday = WEEKDAYS[entry.weekday - 1] ?? t('Day {number}', { number: index + 1 });
  const label = longer
    ? t('{weekday}, week {week}', { weekday, week: Math.floor(index / 7) + 1 })
    : weekday;
  return (
    <li className="grid grid-cols-[150px_minmax(0,1fr)] items-center gap-2 border-b border-line py-1.5 text-[13.5px]">
      {label}
      <select
        className="cell-field cell-field-boxed cell-select"
        aria-label={t('Day on {weekday}', { weekday: label })}
        value={entry.day ?? ''}
        onChange={(event) =>
          edit(
            scheduleDay(program, index, event.target.value),
            t('change {weekday}', { weekday: label }),
          )
        }
      >
        <option value="">{tc('day', 'Rest')}</option>
        {program.days.map((day) => (
          <option key={day.id} value={day.id}>
            {day.name}
          </option>
        ))}
      </select>
    </li>
  );
}

/** Which day of the program falls on which weekday. */
export function ScheduleDialog({ onClose }: { onClose: () => void }) {
  const { program, edit } = useDesk();
  const schedule = programSchedule(program);
  return (
    <Modal
      open
      title={t('Weekly schedule')}
      onClose={onClose}
      footer={
        <>
          {schedule.length > 0 && (
            <button
              type="button"
              className="btn btn-ghost"
              onClick={() => edit(withoutSchedule(program), t('remove the schedule'))}
            >
              {t('Remove the schedule')}
            </button>
          )}
          <Done onClose={onClose} />
        </>
      }
    >
      {schedule.length === 0 && (
        <>
          <p className="text-[13.5px] text-mu">
            {t(
              'The days follow one another, whatever the weekday. With a schedule each has its own.',
            )}
          </p>
          <button
            type="button"
            className="btn btn-secondary mt-3"
            onClick={() => edit(withDefaultSchedule(program), t('set the weekly schedule'))}
          >
            {t('Set a schedule')}
          </button>
        </>
      )}
      <ul>
        {schedule.map((entry, index) => (
          <ScheduleRow key={index} entry={entry} index={index} longer={schedule.length > 7} />
        ))}
      </ul>
    </Modal>
  );
}

/** The author's mark of the edition and whether RIR is asked for. */
function EditionFields() {
  const { program, edit } = useDesk();
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      <TextField
        label={t('Version')}
        placeholder={t('e.g. 2.1')}
        value={program.version ?? ''}
        onChange={(event) =>
          edit(
            setProgramVersion(program, event.target.value),
            t('change the version'),
            'program-version',
          )
        }
      />
      <div>
        <span className="label">{t('Effort tracking')}</span>
        <EffortField
          value={program.effort}
          onPick={(effort) => edit(setProgramEffort(program, effort), t('change effort tracking'))}
        />
      </div>
    </div>
  );
}

/** The program itself: its name, what it is about, its edition and effort tracking. */
export function ProgramSettingsDialog({ onClose }: { onClose: () => void }) {
  const { program, edit } = useDesk();
  const short = program.shortDescription ?? '';
  const description = program.description ?? '';
  return (
    <Modal open title={t('Program settings')} onClose={onClose} footer={<Done onClose={onClose} />}>
      <div className="space-y-4">
        <TextField
          label={t('Name')}
          value={program.name}
          onChange={(event) =>
            edit(
              renameProgram(program, event.target.value),
              t('rename the program'),
              'program-name',
            )
          }
        />
        <TextField
          label={t('In one line')}
          value={short}
          onChange={(event) =>
            edit(
              describeProgram(program, event.target.value, description),
              t('change the short description'),
              'program-short',
            )
          }
        />
        <TextAreaField
          label={t('Description')}
          rows={8}
          value={description}
          onChange={(event) =>
            edit(
              describeProgram(program, short, event.target.value),
              t('change the description'),
              'program-description',
            )
          }
        />
        <EditionFields />
      </div>
    </Modal>
  );
}
