import { useState } from 'react';
import { planUnitOf, weekName as numberedWeek, type PlanUnit } from './planUnit';
import { CheckLabel } from '../ui/CheckLabel';
import { SelectField, TextAreaField, TextField } from '../ui/Fields';
import { Modal } from '../ui/Overlay';
import { looksLikeDeload } from './lightWeek';
import type { ProgramDocument, WeekKind } from './model';
import { weekKindOf, weekName, weeksOfBlock, type WeekChange } from './program';
import { weekCountOf, weekOf } from './programResolve';
import { canDuplicateWeek, canRemoveWeek, weekStays, type Trained } from './trained';
import { t } from '../text/text';

interface WeekSettingsDialogProps {
  program: ProgramDocument;
  weekNumber: number;
  trained: Trained;
  onClose: () => void;
  onSave: (change: WeekChange) => void;
  onDuplicate: () => void;
  onRemove: () => void;
  onFlatten: () => void;
}

interface WeekForm {
  label: string;
  note: string;
  kind: WeekKind;
  wholeBlock: boolean;
}

interface WeekFieldsProps {
  form: WeekForm;
  unit: PlanUnit;
  /** The weeks that share the name, this one included. */
  block: readonly number[];
  /** Its targets are lighter than the week before and nobody said why. */
  isLight: boolean;
  onForm: (form: WeekForm) => void;
}

/** What the week is for, and a question where it looks like a deload. */
function WeekKindField({ form, unit, isLight, onForm }: Omit<WeekFieldsProps, 'block'>) {
  return (
    <div>
      <SelectField
        label={t('What the {unit, select, Cycle{cycle} other{week}} is for', { unit })}
        hint={t(
          'Intro and deload {unit, select, Cycle{cycles} other{weeks}} do not chase the RIR target; their sets count neither as progress nor as regression.',
          { unit },
        )}
        value={form.kind}
        options={[
          {
            value: 'normal',
            label: t('Normal {unit, select, Cycle{cycle} other{week}}', { unit }),
          },
          {
            value: 'intro',
            label: t('Intro {unit, select, Cycle{cycle} other{week}} (lighter start)', { unit }),
          },
          {
            value: 'deload',
            label: t('Deload {unit, select, Cycle{cycle} other{week}}', { unit }),
          },
        ]}
        onChange={(event) => onForm({ ...form, kind: event.target.value as WeekKind })}
      />
      {isLight && (
        <p className="mt-1.5 text-[13px] text-tx">
          {t(
            'This {unit, select, Cycle{cycle} other{week}}’s targets are lighter than the {unit, select, Cycle{cycle} other{week}} before. Is it a deload?',
            {
              unit,
            },
          )}
        </p>
      )}
    </div>
  );
}

function WeekFields({ form, unit, block, isLight, onForm }: WeekFieldsProps) {
  return (
    <div className="space-y-4">
      <div>
        <TextField
          label={t('Block or {unit, select, Cycle{cycle} other{week}} name', { unit })}
          placeholder={t(
            '{unit, select, Cycle{e.g. Cycle 2 / Deload cycle} other{e.g. Week 2 / Deload week}}',
            { unit },
          )}
          value={form.label}
          onChange={(event) => onForm({ ...form, label: event.target.value })}
        />
        {block.length > 1 && (
          <CheckLabel
            className="mt-1"
            checked={form.wholeBlock}
            onChange={(wholeBlock) => onForm({ ...form, wholeBlock })}
          >
            {t('Rename the whole block ({unit, select, Cycle{cycles} other{weeks}} {from}–{to})', {
              unit,
              from: block[0],
              to: block.at(-1),
            })}
          </CheckLabel>
        )}
      </div>
      <WeekKindField {...{ form, unit, isLight, onForm }} />
      <TextAreaField
        label={t('Note')}
        rows={3}
        placeholder={t('What to focus on this {unit, select, Cycle{cycle} other{week}}', { unit })}
        value={form.note}
        onChange={(event) => onForm({ ...form, note: event.target.value })}
      />
    </div>
  );
}

type WeekActionsProps = Omit<WeekSettingsDialogProps, 'onClose' | 'onSave'> & { unit: PlanUnit };

function WeekActions(props: WeekActionsProps) {
  const { program, weekNumber, unit, trained, onDuplicate, onRemove, onFlatten } = props;
  const weekCount = weekCountOf(program);
  const removable = canRemoveWeek(trained, weekNumber);
  return (
    <div className="flex flex-wrap gap-2 border-t border-divider pt-4">
      <button
        type="button"
        className="btn btn-secondary btn-sm"
        disabled={!canDuplicateWeek(trained, weekNumber)}
        onClick={onDuplicate}
      >
        {t('Duplicate {unit, select, Cycle{cycle} other{week}}', { unit })}
      </button>
      {weekCount === 1 && (
        <button type="button" className="btn btn-secondary btn-sm" onClick={onFlatten}>
          {t('Flatten to plain days')}
        </button>
      )}
      <button
        type="button"
        className="btn btn-danger btn-sm"
        disabled={weekCount <= 1 || !removable}
        onClick={onRemove}
      >
        {t('Delete {unit, select, Cycle{cycle} other{week}}', { unit })}
      </button>
      {!removable && <p className="basis-full text-xs text-mu">{weekStays(unit)}</p>}
    </div>
  );
}

export function WeekSettingsDialog(props: WeekSettingsDialogProps) {
  const { program, weekNumber, onClose, onSave } = props;
  const week = weekOf(program, weekNumber);
  const unit = planUnitOf(program);
  const block = weeksOfBlock(program, weekNumber);
  const [form, setForm] = useState<WeekForm>(() => ({
    label: week.label ?? '',
    note: week.note ?? '',
    kind: weekKindOf(week),
    wholeBlock: block.length > 1,
  }));
  const [kindTouched, setKindTouched] = useState(false);

  return (
    <Modal
      open
      title={numberedWeek(unit, weekNumber)}
      subtitle={weekName(week, weekNumber, unit)}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button
            type="button"
            className="btn btn-primary"
            onClick={() => {
              const { kind, ...rest } = form;
              onSave(kindTouched ? { ...rest, kind } : rest);
              onClose();
            }}
          >
            {t('Save {unit, select, Cycle{cycle} other{week}}', { unit })}
          </button>
        </>
      }
    >
      <WeekFields
        form={form}
        unit={unit}
        block={block}
        isLight={!kindTouched && looksLikeDeload(program, weekNumber)}
        onForm={(next) => {
          if (next.kind !== form.kind) setKindTouched(true);
          setForm(next);
        }}
      />
      <div className="mt-4">
        <WeekActions {...props} unit={unit} />
      </div>
    </Modal>
  );
}
