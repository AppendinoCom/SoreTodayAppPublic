import { useState } from 'react';
import { countIn } from '../../editor/counts';
import { TextField } from '../../ui/Fields';
import { Modal } from '../../ui/Overlay';
import { Toggle } from '../../ui/SettingsKit';
import { t } from '../../text/text';

export interface NewProgramPlan {
  name: string;
  days: number;
  /** 0 for a plain set of days. */
  weeks: number;
}

interface Typed {
  name: string;
  days: string;
  byWeeks: boolean;
  weeks: string;
}

/** What is typed as a plan, null until all of it holds; the limits are the app's. */
export function planOf({ name, days, byWeeks, weeks }: Typed): NewProgramPlan | null {
  const dayCount = countIn(days, 1, 7);
  const weekCount = byWeeks ? countIn(weeks, 2, 52) : 0;
  if (name.trim() === '' || dayCount === null || weekCount === null) return null;
  return { name: name.trim(), days: dayCount, weeks: weekCount };
}

function PlanFields({
  typed,
  onChange,
}: {
  typed: Typed;
  onChange: (part: Partial<Typed>) => void;
}) {
  return (
    <div className="space-y-4">
      <TextField
        label={t('Program name')}
        autoFocus
        maxLength={200}
        placeholder={t('e.g. Upper / Lower')}
        value={typed.name}
        onChange={(event) => onChange({ name: event.target.value })}
      />
      <TextField
        label={t('Days')}
        type="number"
        min={1}
        max={7}
        value={typed.days}
        onChange={(event) => onChange({ days: event.target.value })}
      />
      <div className="flex items-center gap-4">
        <div className="min-w-0 flex-1">
          <p className="label mb-0">{t('Plan by weeks')}</p>
          <p className="mt-0.5 text-xs text-mu">
            {t('For a plan that changes from week to week: blocks, deloads, progression.')}
          </p>
        </div>
        <Toggle
          label={t('Plan by weeks')}
          checked={typed.byWeeks}
          onChange={(byWeeks) => onChange({ byWeeks })}
        />
      </div>
      {typed.byWeeks && (
        <TextField
          label={t('Weeks')}
          type="number"
          min={2}
          max={52}
          value={typed.weeks}
          onChange={(event) => onChange({ weeks: event.target.value })}
        />
      )}
    </div>
  );
}

/** Asks what a new program starts as, as in the app; its days are empty until they are filled. */
export function NewProgramDialog({
  busy,
  onCreate,
  onClose,
}: {
  busy: boolean;
  onCreate: (plan: NewProgramPlan) => void;
  onClose: () => void;
}) {
  const [typed, setTyped] = useState<Typed>({ name: '', days: '3', byWeeks: false, weeks: '8' });
  const plan = planOf(typed);
  const create = () => plan && !busy && onCreate(plan);
  return (
    <Modal
      open
      title={t('New program')}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button
            type="button"
            className="btn btn-primary"
            disabled={plan === null || busy}
            onClick={create}
          >
            {t('Create program')}
          </button>
        </>
      }
    >
      <form
        onSubmit={(event) => {
          event.preventDefault();
          create();
        }}
      >
        <PlanFields typed={typed} onChange={(part) => setTyped({ ...typed, ...part })} />
        {/* Enter in a field creates it. */}
        <button type="submit" className="hidden" />
      </form>
    </Modal>
  );
}
