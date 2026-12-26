import { ArrowLeftRight, HeartPulse, X } from 'lucide-react';
import type { ReactNode } from 'react';
import type { SmartLift, SmartWorkout } from '../../api/types';
import { ExerciseThumb } from '../../catalog/ExercisePicture';
import { muscleWord } from '../../catalog/filterWords';
import { restText } from '../../live/sets/setText';
import type { WeightUnit } from '../../prefs/appPrefs';
import { effortName, showEffort, type EffortShown } from '../../prefs/effort';
import { CountStepper } from '../../ui/CountStepper';
import { DataTable, type Column } from '../../ui/DataTable';
import { Menu, type MenuItem } from '../../ui/Menu';
import { CARDIO_CHOICES, MOST_SETS, smartRows, type SmartRow } from './smartRows';
import { cardioText, loadText, setsText, warmupsText } from './smartText';
import type { SmartActions } from './useSmartActions';
import { t } from '../../text/text';

interface SmartTableProps {
  workout: SmartWorkout;
  actions: SmartActions;
  onReplace: (lift: SmartLift) => void;
  unit: WeightUnit;
  effort: EffortShown;
}

function liftMenu(
  row: Extract<SmartRow, { kind: 'lift' }>,
  count: number,
  { actions, onReplace }: Pick<SmartTableProps, 'actions' | 'onReplace'>,
): MenuItem[] {
  const { lift, index } = row;
  return [
    { label: t('Replace'), onSelect: () => onReplace(lift) },
    ...(index > 0 ? [{ label: t('Move up'), onSelect: () => actions.move(lift, -1) }] : []),
    ...(index < count - 1
      ? [{ label: t('Move down'), onSelect: () => actions.move(lift, 1) }]
      : []),
    { label: t('Recommend less'), ruled: true, onSelect: () => actions.less(lift) },
    { label: t("Don't recommend again"), onSelect: () => actions.never(lift) },
    { label: t('Remove'), ruled: true, danger: true, onSelect: () => actions.remove(lift) },
  ];
}

export const cardioMenu = (actions: SmartActions): MenuItem[] =>
  CARDIO_CHOICES.map(({ choice, label }, index) => ({
    label,
    ...(index === 0 && { heading: t('Cardio in this workout') }),
    onSelect: () => actions.cardio(choice),
  }));

function Named({ picture, name, more }: { picture: ReactNode; name: string; more: string }) {
  return (
    <span className="flex min-w-0 items-center gap-3">
      {picture}
      <span className="min-w-0">
        <span className="block font-medium [overflow-wrap:anywhere]">{name}</span>
        <span className="block text-xs text-mu">{more}</span>
      </span>
    </span>
  );
}

const cardioPicture = (
  <span className="grid h-9 w-9 shrink-0 place-items-center text-mu">
    <HeartPulse size={18} aria-hidden />
  </span>
);

const muscleText = ({ muscle, superset }: SmartLift): string =>
  [muscleWord(muscle), superset && t('Superset {superset}', { superset })]
    .filter(Boolean)
    .join(' · ');

function NameCell({ row }: { row: SmartRow }) {
  if (row.kind === 'lift')
    return (
      <Named
        picture={<ExerciseThumb exercise={row.lift} />}
        name={row.lift.name}
        more={muscleText(row.lift)}
      />
    );
  const { title, name, line } = cardioText(row.cardio);
  return <Named picture={cardioPicture} name={title} more={`${name} · ${line}`} />;
}

function WeightCell({ lift, unit }: { lift: SmartLift; unit: WeightUnit }) {
  const load = loadText(lift, unit);
  if (load === null) return <span className="text-mu">–</span>;
  return (
    <>
      <span className="block">{load.weight}</span>
      <span className="block text-xs text-mu">{load.source}</span>
    </>
  );
}

const wasSets = ({ work_sets: now, work_sets_before: before }: SmartLift): string | null =>
  before > now ? t('was {before}', { before }) : null;

function SetsCell({ lift, actions }: { lift: SmartLift; actions: SmartActions }) {
  const more = [wasSets(lift), warmupsText(lift)].filter(Boolean).join(' · ');
  return (
    <>
      <span className="-ml-1.5 block">
        <SetsStepper lift={lift} actions={actions} />
      </span>
      {more && <span className="block whitespace-nowrap text-xs text-mu">{more}</span>}
    </>
  );
}

const ofLift =
  (cell: (lift: SmartLift) => ReactNode) =>
  (row: SmartRow): ReactNode =>
    row.kind === 'lift' ? cell(row.lift) : null;

function columnsOf({ workout, actions, onReplace, unit, effort }: SmartTableProps) {
  const icon = 'btn btn-ghost btn-icon';
  const columns: (Column<SmartRow> | null)[] = [
    { key: 'name', header: t('Exercise'), cell: (row) => <NameCell row={row} /> },
    {
      ...{ key: 'sets', header: t('Sets'), width: 'w-28' },
      cell: ofLift((lift) => <SetsCell lift={lift} actions={actions} />),
    },
    {
      ...{ key: 'reps', header: t('Reps'), numeric: true, className: 'whitespace-nowrap' },
      cell: ofLift(({ reps }) => reps ?? '–'),
    },
    effort && workout.lifts.some(({ rir }) => rir !== null)
      ? {
          ...{ key: 'effort', header: effortName(effort), numeric: true },
          cell: ofLift(({ rir }) => (rir === null ? '–' : showEffort(rir, effort))),
        }
      : null,
    {
      ...{ key: 'rest', header: t('Rest'), numeric: true, className: 'text-mu whitespace-nowrap' },
      cell: ofLift(({ rest_seconds: rest }) => (rest === null ? '–' : restText(rest))),
    },
    {
      ...{ key: 'weight', header: t('Weight'), numeric: true, className: 'whitespace-nowrap' },
      cell: ofLift((lift) => <WeightCell lift={lift} unit={unit} />),
    },
    {
      ...{ key: 'change', header: '', width: 'w-32' },
      cell: (row) => (
        <span className="flex justify-end">
          {row.kind === 'lift' && (
            <>
              <button
                type="button"
                className={icon}
                title={t('Replace')}
                aria-label={t('Replace {name}', { name: row.lift.name })}
                onClick={() => onReplace(row.lift)}
              >
                <ArrowLeftRight size={16} />
              </button>
              <button
                type="button"
                className={icon}
                title={t('Remove')}
                aria-label={t('Remove {name}', { name: row.lift.name })}
                onClick={() => actions.remove(row.lift)}
              >
                <X size={16} />
              </button>
            </>
          )}
          <RowMenu {...{ row, workout, actions, onReplace }} />
        </span>
      ),
    },
  ];
  return columns.filter((column) => column !== null);
}

function RowMenu({
  row,
  workout,
  actions,
  onReplace,
}: Pick<SmartTableProps, 'workout' | 'actions' | 'onReplace'> & { row: SmartRow }) {
  if (row.kind === 'cardio') return <Menu label={t('Change cardio')} items={cardioMenu(actions)} />;
  const items = liftMenu(row, workout.lifts.length, { actions, onReplace });
  return <Menu label={t('More for {name}', { name: row.lift.name })} items={items} />;
}

/** An exercise on a phone's width: the same facts in lines under its name. */
function PhoneRow({ row, ...props }: SmartTableProps & { row: SmartRow }) {
  const { actions, unit, effort } = props;
  const lift = row.kind === 'lift' ? row.lift : null;
  const load = lift && loadText(lift, unit);
  return (
    <li className="flex items-start gap-2 border-b border-divider py-3 last:border-b-0">
      <div className="min-w-0 flex-1 space-y-1.5">
        <NameCell row={row} />
        {lift && (
          <div className="pl-12 text-[13px]">
            <p>
              {setsText(lift, effort)}
              {wasSets(lift) && <span className="text-mu"> ({wasSets(lift)})</span>}
            </p>
            {load && (
              <p>
                {load.weight} <span className="text-mu">· {load.source}</span>
              </p>
            )}
            <span className="-ml-2.5 block">
              <SetsStepper lift={lift} actions={actions} />
            </span>
          </div>
        )}
      </div>
      <RowMenu row={row} {...props} />
    </li>
  );
}

function SetsStepper({ lift, actions }: { lift: SmartLift; actions: SmartActions }) {
  return (
    <CountStepper
      value={lift.work_sets}
      max={MOST_SETS}
      label={t('Sets of {name}', { name: lift.name })}
      onChange={(next) => actions.sets(lift, next - lift.work_sets)}
    />
  );
}

/** The exercises of the workout, each changed in its own row. */
export function SmartTable(props: SmartTableProps) {
  const rows = smartRows(props.workout);
  return (
    <>
      <DataTable
        label={t('Exercises of the workout')}
        columns={columnsOf(props)}
        rows={rows}
        rowKey={({ key }) => key}
      />
      <ul className="lg:hidden">
        {rows.map((row) => (
          <PhoneRow key={row.key} row={row} {...props} />
        ))}
      </ul>
    </>
  );
}
