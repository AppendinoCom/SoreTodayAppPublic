import { Link } from 'react-router-dom';
import { weekName, type PlanUnit } from '../../../editor/planUnit';
import { usePlanUnits } from '../../../programs/useProgramDocuments';
import type { TrainingOverTime } from '../../../api/types';
import { formatMonthDay } from '../../../lib/format';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { Status, type StatusTone } from '../../../ui/Status';
import { t } from '../../../text/text';

type ProgramWeek = TrainingOverTime['program_weeks'][number];

const KINDS: Record<ProgramWeek['kind'], string> = {
  normal: '',
  intro: t('Intro week'),
  deload: t('Deload'),
};

/** The state of a week in one word. */
function stateOf(week: ProgramWeek): { label: string; tone: StatusTone } {
  const open = week.planned - week.done - week.skipped;
  if (open <= 0 && week.skipped === 0) return { label: t('All done'), tone: 'ok' };
  if (week.is_last) return { label: t('Going on'), tone: 'ac' };
  if (open > 0) return { label: t('{count} missed', { count: open }), tone: 'warn' };
  return { label: t('{count} skipped', { count: week.skipped }), tone: 'quiet' };
}

const keyOf = (week: ProgramWeek) => `${week.program_id}:${week.cycle}:${week.week_number}`;
type UnitOf = (programId: string) => PlanUnit;

const nameOf = (week: ProgramWeek, unitOf: UnitOf) => {
  const name = weekName(unitOf(week.program_id), week.week_number);
  return week.cycle > 1 ? t('{week}, run {run}', { week: name, run: week.cycle }) : name;
};

const columnsOf = (unitOf: UnitOf): Column<ProgramWeek>[] => [
  {
    key: 'week',
    header: t('Week'),
    width: 'w-32',
    className: 'whitespace-nowrap font-medium',
    cell: (week) => nameOf(week, unitOf),
  },
  {
    key: 'program',
    header: t('Program'),
    className: 'max-w-0 w-full truncate',
    cell: (week) => week.program_name,
  },
  {
    key: 'kind',
    header: '',
    className: 'whitespace-nowrap text-mu',
    cell: (week) => KINDS[week.kind],
  },
  {
    key: 'started',
    header: t('Begun'),
    numeric: true,
    width: 'w-24',
    className: 'whitespace-nowrap text-mu',
    cell: (week) => formatMonthDay(week.started_on),
  },
  {
    key: 'done',
    header: t('Days done'),
    numeric: true,
    width: 'w-24',
    className: 'whitespace-nowrap',
    cell: (week) => t('{done} of {planned}', { done: week.done, planned: week.planned }),
  },
  {
    key: 'state',
    header: t('State'),
    width: 'w-32 pl-4',
    cell: (week) => {
      const { label, tone } = stateOf(week);
      return <Status tone={tone}>{label}</Status>;
    },
  },
];

/** How much of each program week was done, the latest first. */
export function ProgramWeeks({ weeks }: { weeks: readonly ProgramWeek[] }) {
  const unitOf = usePlanUnits(weeks.map(({ program_id: id }) => id));
  if (weeks.length === 0) return null;
  const rows = [...weeks].reverse();
  return (
    <Section title={t('Program weeks')}>
      <DataTable
        label={t('Program weeks')}
        columns={columnsOf(unitOf)}
        rows={rows}
        rowKey={keyOf}
        rowHref={(week) => `/workouts/programs/${encodeURIComponent(week.program_id)}`}
      />
      <ul className="lg:hidden">
        {rows.map((week) => {
          const { label, tone } = stateOf(week);
          return (
            <li key={keyOf(week)} className="border-b border-line">
              <Link
                to={`/workouts/programs/${encodeURIComponent(week.program_id)}`}
                className="flex items-center justify-between gap-3 py-2.5 text-sm"
              >
                <span className="min-w-0">
                  <span className="block font-medium">
                    {nameOf(week, unitOf)}
                    {week.kind !== 'normal' && (
                      <span className="font-normal text-mu"> · {KINDS[week.kind]}</span>
                    )}
                  </span>
                  <span className="block truncate text-xs text-mu">{week.program_name}</span>
                </span>
                <span className="shrink-0 text-right">
                  <span className="block tabular-nums">
                    {t('{done} of {planned}', { done: week.done, planned: week.planned })}
                  </span>
                  <Status tone={tone}>{label}</Status>
                </span>
              </Link>
            </li>
          );
        })}
      </ul>
    </Section>
  );
}
