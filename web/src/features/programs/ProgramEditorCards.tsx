import { ArrowLeft, CalendarCog, Copy, Download, Plus, Save, Trash2 } from 'lucide-react';
import { lowerUnit, planUnitOf, unitsName, weekName as numberedWeek } from '../../editor/planUnit';
import { AddWeeks } from '../../editor/AddWeeks';
import { EffortField } from '../../editor/EffortField';
import { UndoRedo, type Steps } from '../../editor/UndoRedo';
import { reachChoices, reachLabel } from '../../editor/reach';
import type { ProgramDocument } from '../../editor/model';
import { DAY_STAYS } from '../../editor/trained';
import { weekCountOf, type WeekScope } from '../../editor/programResolve';
import {
  describeProgram,
  renameProgram,
  setProgramEffort,
  weekKindOf,
  weekName,
} from '../../editor/program';
import type { DraftHistory } from '../../editor/useDraftHistory';
import { TextField } from '../../ui/Fields';
import { Segmented } from '../../ui/Segmented';
import { PageHeader, SectionCard } from '../../ui/States';
import { Status } from '../../ui/Status';
import { cn } from '../../ui/cn';
import { t } from '../../text/text';

const KIND = {
  intro: { name: t('intro'), tone: 'bl' },
  deload: { name: t('deload'), tone: 'warn' },
} as const;

interface HeaderProps {
  isNew: boolean;
  title: string;
  dirty: boolean;
  steps: Steps;
  saving: boolean;
  onBack: () => void;
  onExport: () => void;
  onSave: () => void;
}

export function ProgramEditorHeader(props: HeaderProps) {
  const back = (
    <button
      type="button"
      className="link inline-flex items-center gap-1 text-sm"
      onClick={props.onBack}
    >
      <ArrowLeft size={14} /> {t('All programs')}
    </button>
  );
  return (
    <PageHeader
      overline={props.isNew ? t('New program') : t('Edit program')}
      title={props.title.trim() || t('Untitled program')}
      back={back}
      actions={
        <>
          <button type="button" className="btn btn-secondary" onClick={props.onExport}>
            <Download size={15} /> {t('Export')}
          </button>
          <UndoRedo steps={props.steps} />
          <button
            type="button"
            className="btn btn-primary"
            disabled={!props.dirty || props.saving || !props.title.trim()}
            onClick={props.onSave}
          >
            <Save size={15} /> {props.saving ? t('Saving…') : t('Save')}
          </button>
        </>
      }
    />
  );
}

export function ProgramMetaCard({
  program,
  onEdit,
}: {
  program: ProgramDocument;
  onEdit: DraftHistory<ProgramDocument>['edit'];
}) {
  const short = program.shortDescription ?? '';
  const description = program.description ?? '';
  return (
    <SectionCard title={t('Program details')}>
      <div className="grid gap-3 sm:grid-cols-2 wide:grid-cols-4">
        <TextField
          label={t('Name')}
          value={program.name}
          onChange={(event) =>
            onEdit(
              renameProgram(program, event.target.value),
              t('rename the program'),
              'program-name',
            )
          }
        />
        <TextField
          label={t('Short description')}
          value={short}
          onChange={(event) =>
            onEdit(
              describeProgram(program, event.target.value, description),
              t('change the short description'),
              'program-short',
            )
          }
        />
        <div>
          <span className="label">{t('Effort tracking')}</span>
          <EffortField
            value={program.effort}
            onPick={(effort) =>
              onEdit(setProgramEffort(program, effort), t('change effort tracking'))
            }
          />
        </div>
        <TextField
          label={t('Description')}
          value={description}
          onChange={(event) =>
            onEdit(
              describeProgram(program, short, event.target.value),
              t('change the description'),
              'program-description',
            )
          }
        />
      </div>
    </SectionCard>
  );
}

interface ProgramWeeksCardProps {
  program: ProgramDocument;
  scope: WeekScope;
  onScope: (scope: WeekScope) => void;
  /** The later weeks change with the picked one. */
  onwards: boolean;
  onOnwards: (onwards: boolean) => void;
  onAddWeeks: (count: number) => void;
  onOpenSettings: () => void;
}

function WeekChips({
  program,
  scope,
  onScope,
}: {
  program: ProgramDocument;
  scope: WeekScope;
  onScope: (scope: WeekScope) => void;
}) {
  const unit = planUnitOf(program);
  return (
    <div className="flex flex-wrap gap-2">
      {program.weeks?.map((week, index) => {
        const number = index + 1;
        const kind = weekKindOf(week);
        return (
          <button
            key={number}
            type="button"
            className={cn('chip', scope === number && 'chip-active')}
            title={weekName(week, number, unit)}
            aria-pressed={scope === number}
            onClick={() => onScope(number)}
          >
            {numberedWeek(unit, number)}
            {kind !== 'normal' && <Status tone={KIND[kind].tone}>{KIND[kind].name}</Status>}
          </button>
        );
      })}
      <button
        type="button"
        className={cn('chip', scope === 'all' && 'chip-active')}
        aria-pressed={scope === 'all'}
        onClick={() => onScope('all')}
      >
        {t('All {word, select, cycle{cycles} other{weeks}}', { word: lowerUnit(unit) })}
      </button>
    </div>
  );
}

/** Whether a change stays in the picked week or goes on to the later ones. */
function WeekReach({ program, scope, onwards, onOnwards }: ProgramWeeksCardProps) {
  if (scope === 'all' || !reachChoices(scope, weekCountOf(program)).includes('from')) return null;
  const unit = planUnitOf(program);
  return (
    <div className="mt-3">
      <span className="label">{t('Changes go to')}</span>
      <Segmented
        options={(['this', 'from'] as const).map((value) => ({
          value,
          label: reachLabel(value, scope, unit),
        }))}
        value={onwards ? 'from' : 'this'}
        onChange={(value) => onOnwards(value === 'from')}
      />
    </div>
  );
}

export function ProgramWeeksCard(props: ProgramWeeksCardProps) {
  const { program, scope, onScope, onAddWeeks, onOpenSettings } = props;
  const count = weekCountOf(program);
  const picked = typeof scope === 'number' ? program.weeks?.[scope - 1] : undefined;
  // The label of the week being edited, as the app's picker shows it under "Week 6".
  const description =
    count === 0
      ? undefined
      : scope === 'all'
        ? t('Changes reach every {word, select, cycle{cycle} other{week}}.', {
            word: lowerUnit(planUnitOf(program)),
          })
        : picked?.label?.trim() || undefined;
  return (
    <SectionCard
      title={unitsName(planUnitOf(program))}
      description={description}
      actions={
        <>
          <AddWeeks
            unit={planUnitOf(program)}
            weekCount={count}
            onAdd={onAddWeeks}
            className="btn btn-secondary btn-sm"
          />
          {count > 0 && scope !== 'all' && (
            <button type="button" className="btn btn-secondary btn-sm" onClick={onOpenSettings}>
              <CalendarCog size={14} />{' '}
              {t('{unit, select, Cycle{Cycle} other{Week}} settings', {
                unit: planUnitOf(program),
              })}
            </button>
          )}
        </>
      }
    >
      {count === 0 ? (
        <p className="text-sm text-mu">
          {t('This program has no weeks; day changes apply to every cycle.')}
        </p>
      ) : (
        <>
          <WeekChips program={program} scope={scope} onScope={onScope} />
          <WeekReach {...props} />
        </>
      )}
    </SectionCard>
  );
}

export function ProgramDaysBar({
  days,
  selectedId,
  onSelect,
  onAdd,
  onDuplicate,
  onRemove,
}: {
  days: Array<{ id: string; name: string }>;
  selectedId: string;
  onSelect: (id: string) => void;
  onAdd: () => void;
  onDuplicate: () => void;
  /** False for a day the log holds in place. */
  onRemove: false | (() => void);
}) {
  return (
    <div className="flex flex-wrap items-center justify-between gap-2">
      <div className="flex flex-wrap items-center gap-2">
        {days.map((day) => (
          <button
            key={day.id}
            type="button"
            className={cn('chip', selectedId === day.id && 'chip-active')}
            onClick={() => onSelect(day.id)}
          >
            {day.name}
          </button>
        ))}
        <button type="button" className="btn btn-secondary btn-sm" onClick={onAdd}>
          <Plus size={14} /> {t('Add day')}
        </button>
      </div>
      <div className="flex items-center gap-1">
        <button
          type="button"
          className="btn btn-ghost btn-sm"
          disabled={!selectedId}
          onClick={onDuplicate}
        >
          <Copy size={14} /> {t('Duplicate day')}
        </button>
        <button
          type="button"
          className="btn btn-ghost btn-sm text-rd"
          disabled={!selectedId || days.length <= 1 || !onRemove}
          onClick={onRemove || undefined}
        >
          <Trash2 size={14} /> {t('Delete day')}
        </button>
      </div>
      {!onRemove && <p className="basis-full text-xs text-mu">{DAY_STAYS}</p>}
    </div>
  );
}
