import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { lowerWeekName, weekName, type PlanUnit } from '../../../editor/planUnit';
import { usePlanUnits } from '../../../programs/useProgramDocuments';
import type { ExerciseProgress, ExerciseSession } from '../../../api/types';
import { formatDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { useUnits } from '../../../stats/useStats';
import { distanceText, paceText, recordLabel, type Units } from '../../../stats/words';
import { DataTable, type Column } from '../../../ui/DataTable';
import { SelectField } from '../../../ui/Fields';
import { Section } from '../../../ui/Section';
import { Status } from '../../../ui/Status';
import { filterOptions, matchesHistory, type HistoryFilter } from './historyFilter';
import { RecordMark } from '../../../stats/RecordMark';
import { recordSetsOf } from '../../../stats/recordSets';
import { isWarmup, setRuns, setType } from '../../../stats/setText';
import { dayOf } from '../../../stats/moment';
import { t } from '../../../text/text';

const STEP = 20;

/** The workout and where in a program it was. */
const placeOf = (
  { name, program, week_kind: kind }: ExerciseSession,
  unitOf: (programId: string | undefined) => PlanUnit,
): string =>
  program === null
    ? (name ?? t('Free workout'))
    : [
        name ?? t('Workout'),
        lowerWeekName(unitOf(program.program_id), program.week_number),
        kind === 'deload' && t('deload'),
        kind === 'intro' && t('intro'),
      ]
        .filter(Boolean)
        .join(', ');

/** The sets of a session in one line; a warm-up is quiet, another kind of set says what it is. */
function Sets({ session }: { session: ExerciseSession }) {
  const units = useUnits();
  const records = recordSetsOf(session.sets, session.records);
  return (
    <span className="flex flex-wrap gap-x-4 gap-y-0.5 tabular-nums">
      {setRuns(session.sets, units, records).map((run, index) => {
        const type = setType(run.type);
        return (
          <span key={index} className={isWarmup(run) ? 'text-li' : undefined}>
            {run.text} {run.isRecord && <RecordMark short />}
            {type && <span className="text-xs text-mu"> {type}</span>}
          </span>
        );
      })}
    </span>
  );
}

const recordsText = (session: ExerciseSession) => session.records.map(recordLabel).join(', ');

const numberColumn = (
  key: string,
  header: string,
  text: (session: ExerciseSession) => string | null,
  width = '',
): Column<ExerciseSession> => ({
  key,
  header,
  numeric: true,
  width,
  className: 'whitespace-nowrap align-top',
  cell: (session) => text(session) ?? <span className="text-mu">–</span>,
});

function columnsOf(
  units: Units,
  isCardio: boolean,
  placed: (session: ExerciseSession) => string,
): Column<ExerciseSession>[] {
  return [
    {
      key: 'day',
      header: t('Workout'),
      className: 'align-top w-44 max-w-44',
      cell: (session) => (
        <>
          <span className="block font-medium">{formatDay(dayOf(session.started_at))}</span>
          <span className="block truncate text-xs text-mu">{placed(session)}</span>
        </>
      ),
    },
    {
      key: 'sets',
      header: t('Sets'),
      className: 'align-top',
      cell: (session) => (
        <>
          <Sets session={session} />
          {session.records.length > 0 && (
            <Status tone="ac">{t('Record: {records}', { records: recordsText(session) })}</Status>
          )}
        </>
      ),
    },
    ...(isCardio
      ? [
          numberColumn('distance', t('Distance'), ({ meters }) =>
            meters === null ? null : distanceText(meters, units.distance),
          ),
          numberColumn('pace', t('Pace'), ({ pace }) =>
            pace === null ? null : paceText(pace, units.distance),
          ),
        ]
      : [
          numberColumn('max', t('Est. 1RM'), ({ best_one_rep_max: max }) =>
            max === null ? null : formatWeightOf(max, units.weight),
          ),
          numberColumn(
            'volume',
            t('Volume'),
            ({ volume }) => (volume > 0 ? formatWeightOf(volume, units.weight, 0) : null),
            'hidden wide:table-cell',
          ),
        ]),
  ];
}

/** Every session of the exercise with its sets, the latest first. */
export function SessionHistory({ data }: { data: ExerciseProgress }) {
  const units = useUnits();
  const [filter, setFilter] = useState<HistoryFilter>({ kind: 'all' });
  const [shown, setShown] = useState(STEP);
  const found = useMemo(
    () => data.sessions.filter((session) => matchesHistory(session, filter)),
    [data.sessions, filter],
  );
  const rows = found.slice(0, shown);
  const unitOf = usePlanUnits(data.sessions.map(({ program }) => program?.program_id));
  const placed = (session: ExerciseSession) => placeOf(session, unitOf);
  return (
    <Section
      title={t('History')}
      meta={t('{count, plural, one{{count} session} other{{count} sessions}}, all time', {
        count: found.length,
      })}
    >
      <HistoryFilters
        sessions={data.sessions}
        unitOf={unitOf}
        filter={filter}
        onChange={setFilter}
      />
      <DataTable
        label={t('Sessions')}
        columns={columnsOf(units, data.is_cardio, placed)}
        rows={rows}
        rowKey={(session) => session.workout_id}
        rowHref={(session) => `/progress/history/${session.workout_id}`}
      />
      <ul className="lg:hidden">
        {rows.map((session) => (
          <li key={session.workout_id} className="border-b border-line">
            <Link to={`/progress/history/${session.workout_id}`} className="block py-2.5 text-sm">
              <span className="block font-medium">{formatDay(dayOf(session.started_at))}</span>
              <span className="mb-1 block truncate text-xs text-mu">{placed(session)}</span>
              <Sets session={session} />
              {session.records.length > 0 && (
                <Status tone="ac">
                  {t('Record: {records}', { records: recordsText(session) })}
                </Status>
              )}
            </Link>
          </li>
        ))}
      </ul>
      {rows.length < found.length && (
        <button
          type="button"
          className="btn btn-secondary mt-4"
          onClick={() => setShown((old) => old + STEP)}
        >
          {t('Show {count} more', { count: Math.min(STEP, found.length - rows.length) })}
        </button>
      )}
    </Section>
  );
}

const runLabel = (program: string, run: number) =>
  run > 1 ? t('{program}, run {run}', { program, run }) : program;

/** The app's filter of the history: a run through a program, a week of it, or free workouts. */
function HistoryFilters({
  sessions,
  unitOf,
  filter,
  onChange,
}: {
  sessions: readonly ExerciseSession[];
  unitOf: (programId: string | undefined) => PlanUnit;
  filter: HistoryFilter;
  onChange: (filter: HistoryFilter) => void;
}) {
  const { cycles, hasOutside, canNarrow } = useMemo(() => filterOptions(sessions), [sessions]);
  if (!canNarrow) return null;
  const picked = filter.kind === 'cycle' ? cycles.find(({ key }) => key === filter.cycle) : null;
  const unit = unitOf(picked?.programId);
  return (
    <div className="grid grid-cols-2 gap-3 py-3 sm:max-w-lg">
      <SelectField
        label={t('Program')}
        value={filter.kind === 'cycle' ? filter.cycle : filter.kind}
        options={[
          { value: 'all', label: t('All workouts') },
          ...cycles.map(({ key, programName, cycle }) => ({
            value: key,
            label: runLabel(programName ?? t('Program'), cycle),
          })),
          ...(hasOutside ? [{ value: 'outside', label: t('Outside a program') }] : []),
        ]}
        onChange={({ target: { value } }) =>
          onChange(
            value === 'all' || value === 'outside'
              ? { kind: value }
              : { kind: 'cycle', cycle: value, week: null },
          )
        }
      />
      {picked && picked.weeks.length > 1 && (
        <SelectField
          label={t('{unit, select, Cycle{Cycle} other{Week}}', { unit })}
          value={filter.kind === 'cycle' ? String(filter.week ?? '') : ''}
          options={[
            { value: '', label: t('{unit, select, Cycle{All cycles} other{All weeks}}', { unit }) },
            ...picked.weeks.map((week) => ({ value: String(week), label: weekName(unit, week) })),
          ]}
          onChange={({ target: { value } }) =>
            onChange({
              kind: 'cycle',
              cycle: picked.key,
              week: value === '' ? null : Number(value),
            })
          }
        />
      )}
    </div>
  );
}
