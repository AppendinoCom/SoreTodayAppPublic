import { ArrowLeft, SkipForward } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import type { PlannedSession, Routine } from '../../api/types';
import { CardioWeekPanel } from '../../cardio/CardioWeek';
import type { CardioSettings } from '../../cardio/types';
import { useCardioWeek } from '../../cardio/useCardio';
import { useClientPlace } from '../../coaching/clientPlace';
import { useWhose } from '../../coaching/useWhose';
import { formatLongDay, formatWeekday, startOfWeek, todayString } from '../../lib/format';
import { useUnsavedWarning } from '../../lib/useUnsavedWarning';
import { StartButton } from '../../live/start/StartButton';
import type { StartRequest } from '../../live/start/startRequest';
import type { DistanceUnit } from '../../prefs/appPrefs';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { Menu, type MenuItem } from '../../ui/Menu';
import { NoticeLine } from '../../ui/NoticeLine';
import { PageHeader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { ActivityList, useChoiceGroups } from './ActivityList';
import { CardioGoal, CardioSessionFields } from './PlanCardio';
import { EffortField, ImportanceField, LiftingFields, WhenFields } from './PlanItemFields';
import type { PlanContext, PlanForm } from './planItem';
import { itemStart } from './planText';
import { cardioDayOf, withSuggestion } from './planWeek';
import { usePlanForm } from './usePlanForm';
import { usePlanItemActions, useWeekSessions } from './usePlanItem';
import { t } from '../../text/text';

interface EditorProps {
  first: PlanForm;
  existing: PlannedSession | null;
  context: PlanContext;
  settings: CardioSettings | undefined;
  unit: DistanceUnit;
  sessions: readonly PlannedSession[];
  onClose: () => void;
}

type Actions = ReturnType<typeof usePlanItemActions>;

/** Done, skipped or off the plan: what else can happen to an item. */
function itemActions(
  item: PlannedSession,
  actions: Actions,
  confirmSeries: () => void,
): MenuItem[] {
  const { activity, seriesId } = item.document;
  const { done, skipped } = activity ?? {};
  const own: MenuItem[] = activity
    ? [
        {
          label: done ? t('Not done yet') : t('Mark as done'),
          onSelect: () => actions.mark.mutate({ item, done: !done }),
        },
        ...(skipped || seriesId
          ? []
          : [
              { label: t('Skip it'), onSelect: () => actions.mark.mutate({ item, skipped: true }) },
            ]),
      ]
    : [];
  return [
    ...own,
    {
      label: seriesId ? t('Remove just this one') : t('Remove from the plan'),
      danger: true,
      ruled: own.length > 0,
      disabled: skipped === true && seriesId !== undefined,
      onSelect: () => actions.remove.mutate({ item, following: false }),
    },
    ...(seriesId
      ? [{ label: t('Remove this and all following'), danger: true, onSelect: confirmSeries }]
      : []),
  ];
}

function EditorHeader({
  existing,
  day,
  actions,
  onClose,
}: {
  existing: PlannedSession | null;
  day: string;
  actions: ReactNode;
  onClose: () => void;
}) {
  const place = useClientPlace();
  const whose = useWhose();
  return (
    <PageHeader
      back={
        <button
          type="button"
          className="link inline-flex items-center gap-1 text-sm"
          onClick={onClose}
        >
          <ArrowLeft size={14} /> {place?.label ?? t('Weekly plan')}
        </button>
      }
      title={
        !existing
          ? t('Plan an activity')
          : whose === 'their'
            ? t('Edit their plan')
            : t('Edit your plan')
      }
      overline={formatLongDay(day)}
      actions={actions}
    />
  );
}

/** The fields of what is picked: a workout, a cardio session or nothing for a rest day. */
function ItemFields({
  state,
  existing,
  context,
  unit,
}: Pick<EditorProps, 'existing' | 'context' | 'unit'> & {
  state: ReturnType<typeof usePlanForm>;
}) {
  const { form, change } = state;
  const whose = useWhose();
  if (form.pick === 'rest') return null;
  const program = existing?.document.strength?.source === 'program';
  return (
    <>
      {form.pick === 'strength' ? (
        <LiftingFields
          form={form}
          routines={context.routines as Routine[]}
          plannedTitle={
            program
              ? (existing.document.title ??
                (whose === 'your' ? t('Your program') : t('Their program')))
              : undefined
          }
          onChange={change}
        />
      ) : (
        <CardioGoal
          form={form}
          activity={state.activity}
          built={state.built}
          unit={unit}
          onChange={change}
        />
      )}
      <EffortField form={form} onChange={change} />
      <ImportanceField form={form} onChange={change} />
      {state.request && (
        <CardioSessionFields
          activity={state.activity}
          request={state.request}
          draft={state.draft}
          building={form.built}
          onBuild={state.setBuilt}
        />
      )}
    </>
  );
}

function SaveButtons({
  start,
  existing,
  actions,
  dirty,
  disabled,
  onSave,
  onEndSeries,
}: {
  /** Trains the item as it is saved; null when it cannot be started. */
  start: StartRequest | null;
  existing: PlannedSession | null;
  actions: Actions;
  dirty: boolean;
  disabled: boolean;
  onSave: () => void;
  onEndSeries: () => void;
}) {
  return (
    <>
      {existing && (
        <Menu label={t('More actions')} items={itemActions(existing, actions, onEndSeries)} />
      )}
      {start && (
        <StartButton
          request={start}
          className="btn btn-secondary"
          disabled={dirty}
          title={dirty ? t('Save your changes first') : undefined}
        />
      )}
      <button type="button" className="btn btn-primary" disabled={disabled} onClick={onSave}>
        {actions.save.isPending ? t('Saving…') : existing ? t('Save') : t('Add to plan')}
      </button>
    </>
  );
}

function SkippedLine({ onUndo }: { onUndo: () => void }) {
  return (
    <NoticeLine
      icon={SkipForward}
      ruled
      actions={
        <button type="button" className="btn btn-secondary btn-sm" onClick={onUndo}>
          {t('Plan it again')}
        </button>
      }
    >
      {t('Skipped this time.')}
    </NoticeLine>
  );
}

/** The week the item goes to, as far as its cardio is concerned. */
function WeekAside({
  form,
  context,
  onUse,
}: {
  form: PlanForm;
  context: PlanContext;
  onUse: ((form: PlanForm) => void) | undefined;
}) {
  const week = useCardioWeek(cardioDayOf(startOfWeek(form.day), todayString()));
  if (!week.data) return null;
  return (
    <aside className="min-w-0 lg:col-start-2 wide:col-start-auto wide:border-l wide:border-line wide:pl-8">
      <CardioWeekPanel
        week={week.data}
        activities={context.catalogue.activities}
        onUse={onUse && ((suggestion) => onUse(withSuggestion(form, suggestion)))}
      />
    </aside>
  );
}

/** What an activity is, on which day and how: the page behind "Plan an activity". */
export function PlanItemEditor(props: EditorProps) {
  const { first, existing, context, settings, onClose } = props;
  const desktop = useDesktop();
  const choices = useChoiceGroups(context.catalogue, settings);
  const state = usePlanForm(first, existing, context);
  const { form, change } = state;
  const actions = usePlanItemActions(onClose);
  const [ending, setEnding] = useState(false);
  const dayItems = useWeekSessions(form.day);
  const busy = Object.values(actions).some((action) => action.isPending || action.isSuccess);
  useUnsavedWarning(state.dirty && !busy);
  const buttons = (
    <SaveButtons
      start={existing && itemStart(existing, { ...context, unit: props.unit }, todayString())}
      existing={existing}
      actions={actions}
      dirty={state.dirty}
      disabled={busy || !state.ready || dayItems.isPending}
      onSave={() => actions.save.mutate(state.saved(dayItems.data?.sessions ?? []))}
      onEndSeries={() => setEnding(true)}
    />
  );
  return (
    <>
      <EditorHeader
        existing={existing}
        day={form.day}
        actions={desktop && buttons}
        onClose={onClose}
      />
      <div className="grid gap-y-6 lg:grid-cols-[190px_minmax(0,1fr)] lg:gap-x-8 wide:grid-cols-[200px_minmax(0,1fr)_260px] wide:gap-x-10">
        <ActivityList groups={choices} value={form.pick} onChange={(pick) => change({ pick })} />
        <div className="min-w-0 max-w-3xl space-y-6">
          {existing?.document.activity?.skipped && (
            <SkippedLine onUndo={() => actions.mark.mutate({ item: existing })} />
          )}
          <WhenFields
            form={form}
            isNew={!existing}
            ofSeries={existing?.document.seriesId !== undefined}
            onChange={change}
          />
          <ItemFields state={state} {...props} />
          {!desktop && <div className="flex items-center justify-end gap-2">{buttons}</div>}
        </div>
        <WeekAside form={form} context={context} onUse={existing ? undefined : change} />
      </div>
      <EndSeriesDialog
        open={ending}
        day={form.day}
        busy={actions.remove.isPending}
        onCancel={() => setEnding(false)}
        onConfirm={() => existing && actions.remove.mutate({ item: existing, following: true })}
      />
    </>
  );
}

function EndSeriesDialog({
  day,
  ...dialog
}: {
  open: boolean;
  day: string;
  busy: boolean;
  onCancel: () => void;
  onConfirm: () => void;
}) {
  return (
    <ConfirmDialog
      {...dialog}
      title={t('End every {weekday}?', { weekday: formatWeekday(day) })}
      body={t('This one and all the following leave the plan. Those before it stay.')}
      confirmLabel={t('Remove')}
      danger
    />
  );
}
