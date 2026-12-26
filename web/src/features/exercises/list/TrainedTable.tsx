import { muscleWord } from '../../../catalog/shownWords';
import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import type { CatalogExercise, ExerciseRow, StatsPeriod } from '../../../api/types';
import { UNKNOWN_EXERCISE } from '../../../catalog/exerciseName';
import { ExerciseThumb } from '../../../catalog/ExercisePicture';
import { MusclesWord } from '../../../figure/ExerciseFigure';
import { formatDay, formatMonthDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { Change, growthTone } from '../../../stats/Figures';
import { isComparable } from '../../../stats/period';
import { exercisePath, useOpens, type OpensOf } from '../../../stats/opens';
import { usePeriod, useUnits } from '../../../stats/useStats';
import { paceText, percentChange, type Units } from '../../../stats/words';
import { Sparkline } from '../../../ui/charts/Small';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { useSorting } from '../../../ui/sorting';
import { sessionPoints, topSetRank, topSetText } from '../exerciseView';
import { dayOf } from '../../../stats/moment';
import { t, tc } from '../../../text/text';
import { countOfSessions } from '../../../text/counts';

type Pictures = ReadonlyMap<string, CatalogExercise>;

const nameOf = (row: ExerciseRow) => row.name ?? UNKNOWN_EXERCISE;
/** As the catalogue names them: "Back" rather than each muscle of it. */
const musclesOf = (row: ExerciseRow, pictures: Pictures) => {
  const own = pictures.get(row.exercise_id)?.primary_muscles ?? row.muscles;
  return own.map(muscleWord).join(', ');
};
const none = <span className="text-mu">–</span>;

/** The estimated max, or the best pace of a cardio exercise. */
const bestText = (row: ExerciseRow, units: Units) => {
  if (row.one_rep_max !== null) return formatWeightOf(row.one_rep_max, units.weight);
  return row.is_cardio && row.pace !== null ? paceText(row.pace, units.distance) : null;
};

interface MusclesCellProps {
  row: ExerciseRow;
  pictures: Pictures;
  opens: OpensOf;
}

function MusclesCell({ row, pictures, opens }: MusclesCellProps) {
  const known = pictures.get(row.exercise_id);
  return (
    <MusclesWord
      worked={{
        primary: known?.primary_muscles ?? row.muscles,
        secondary: known?.secondary_muscles ?? [],
      }}
      name={nameOf(row)}
      opens={opens.exercise(row.exercise_id)}
    >
      {musclesOf(row, pictures)}
    </MusclesWord>
  );
}

/** What the exercise is and how often it is done. */
function identityColumns(
  period: StatsPeriod,
  pictures: Pictures,
  opens: OpensOf,
): Column<ExerciseRow>[] {
  return [
    {
      key: 'name',
      header: t('Exercise'),
      className: 'max-w-0 w-[30%] font-medium',
      sortBy: nameOf,
      cell: (row) => (
        <span className="flex items-center gap-2.5">
          <ExerciseThumb exercise={pictures.get(row.exercise_id)} />
          <span className="truncate">{nameOf(row)}</span>
        </span>
      ),
    },
    {
      key: 'muscles',
      header: t('Muscle'),
      width: 'hidden wide:table-cell',
      className: 'max-w-0 w-[16%] truncate text-mu',
      sortBy: (row) => musclesOf(row, pictures),
      cell: (row) => <MusclesCell row={row} pictures={pictures} opens={opens} />,
    },
    {
      key: 'last',
      header: t('Last trained'),
      numeric: true,
      className: 'whitespace-nowrap text-mu',
      sortBy: (row) => row.last_at,
      cell: (row) => formatDay(dayOf(row.last_at)),
    },
    {
      key: 'sessions',
      header: t('Sessions'),
      numeric: true,
      className: 'whitespace-nowrap',
      sortBy: (row) => row.sessions,
      cell: (row) => (
        <>
          {row.sessions}
          {isComparable(period) && row.sessions_before !== null && (
            <span className="text-mu"> / {row.sessions_before}</span>
          )}
        </>
      ),
    },
  ];
}

/** How it goes. */
function performanceColumns(units: Units, opens: OpensOf): Column<ExerciseRow>[] {
  return [
    {
      key: 'top',
      header: t('Best set'),
      numeric: true,
      className: 'whitespace-nowrap',
      sortBy: topSetRank,
      cell: (row) => topSetText(row, units) ?? none,
    },
    {
      key: 'max',
      header: t('Est. 1RM'),
      numeric: true,
      className: 'whitespace-nowrap font-medium',
      sortBy: (row) => row.one_rep_max,
      cell: (row) => bestText(row, units) ?? none,
    },
    {
      key: 'change',
      header: tc('amount', 'Change'),
      numeric: true,
      sortBy: (row) => row.change,
      cell: (row) =>
        row.change === null ? (
          none
        ) : (
          <Change tone={growthTone(row.change)}>{percentChange(row.change)}</Change>
        ),
    },
    {
      key: 'series',
      header: t('Each session'),
      width: 'pl-3 w-24',
      cell: (row) => <Sparkline of={nameOf(row)} {...sessionPoints(row, units, opens)} />,
    },
  ];
}

function PhoneRow({
  row,
  units,
  picture,
  to,
}: {
  row: ExerciseRow;
  units: Units;
  picture: ReturnType<Pictures['get']>;
  to: string;
}) {
  return (
    <li className="border-b border-line">
      <Link to={to} className="flex items-center gap-3 py-2.5 text-sm">
        <ExerciseThumb exercise={picture} />
        <span className="min-w-0 flex-1">
          <span className="block truncate font-medium">{nameOf(row)}</span>
          <span className="block truncate text-xs text-mu">
            {formatMonthDay(dayOf(row.last_at))} · {countOfSessions(row.sessions)}
          </span>
        </span>
        <span className="shrink-0 text-right tabular-nums">
          <span className="block font-medium">{topSetText(row, units) ?? '–'}</span>
          <span className="block text-xs">
            {row.change === null ? (
              <span className="text-mu">{bestText(row, units)}</span>
            ) : (
              <Change tone={growthTone(row.change)}>{percentChange(row.change)}</Change>
            )}
          </span>
        </span>
      </Link>
    </li>
  );
}

/** Every exercise ever logged, with how it went over the period; any column sorts it. */
export function TrainedTable({
  rows,
  period,
  pictures,
}: {
  rows: readonly ExerciseRow[];
  period: StatsPeriod;
  pictures: Pictures;
}) {
  const units = useUnits();
  const { link } = usePeriod();
  const opens = useOpens();
  const columns = useMemo(
    () => [...identityColumns(period, pictures, opens), ...performanceColumns(units, opens)],
    [units, period, pictures, opens],
  );
  const { rows: sorted, sort } = useSorting(rows, columns, { key: 'last', isDescending: true });
  return (
    <Section
      title={t('Trained')}
      meta={t(
        '{count, plural, one{{count} exercise} other{{count} exercises}}. Change: estimated strength between the halves of the period',
        {
          count: rows.length,
        },
      )}
    >
      <DataTable
        label={t('Trained exercises')}
        columns={columns}
        rows={sorted}
        rowKey={(row) => row.exercise_id}
        rowHref={(row) => link(exercisePath(row.exercise_id))}
        sort={sort}
      />
      <ul className="lg:hidden">
        {sorted.map((row) => (
          <PhoneRow
            key={row.exercise_id}
            row={row}
            units={units}
            picture={pictures.get(row.exercise_id)}
            to={link(exercisePath(row.exercise_id))}
          />
        ))}
      </ul>
    </Section>
  );
}
