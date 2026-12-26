import { muscleWord } from '../../../catalog/shownWords';
import { useState } from 'react';
import type { PlanUnit } from '../../../editor/planUnit';
import { usePlanUnit } from '../../../programs/useProgramDocuments';
import type { MusclesOverTime } from '../../../api/types';
import { formatNumber } from '../../../lib/format';
import { Change } from '../../../stats/Figures';
import { musclePath, useOpens, type OpensOf } from '../../../stats/opens';
import { usePeriod } from '../../../stats/useStats';
import { amountChange } from '../../../stats/words';
import { RangeBar } from '../../../ui/charts/Small';
import { DataTable, type Column } from '../../../ui/DataTable';
import { Section } from '../../../ui/Section';
import { Segmented } from '../../../ui/Segmented';
import { Link } from 'react-router-dom';
import { rich } from '../../../text/rich';
import { t } from '../../../text/text';
import { countOfPartSets } from '../../../text/counts';

type Planned = NonNullable<MusclesOverTime['plan']>['muscles'][number];

/** The bar is what was done, the tick what the program asks for. */
function DoneBar({ entry, top, opens }: { entry: Planned; top: number; opens: OpensOf }) {
  const { muscle, planned, done } = entry;
  return (
    <RangeBar
      value={done}
      before={planned}
      top={top}
      className="min-w-24"
      tip={{
        title: muscleWord(muscle),
        rows: [
          {
            name: t('Done'),
            color: 'var(--ac)',
            value: countOfPartSets(done),
          },
          {
            name: t('Program'),
            color: '',
            value: countOfPartSets(planned),
          },
          { name: t('Difference'), color: '', value: amountChange(done - planned) },
        ],
        opens: opens.muscle(muscle),
      }}
    />
  );
}

function planColumns(top: number, opens: OpensOf): Column<Planned>[] {
  return [
    {
      key: 'muscle',
      header: t('Muscle'),
      width: 'w-32',
      className: 'font-medium',
      cell: (entry) => muscleWord(entry.muscle),
    },
    { key: 'bar', header: '', cell: (entry) => <DoneBar entry={entry} top={top} opens={opens} /> },
    {
      key: 'planned',
      header: t('Planned'),
      numeric: true,
      width: 'w-20',
      cell: (entry) => formatNumber(entry.planned),
    },
    {
      key: 'done',
      header: t('Done'),
      numeric: true,
      width: 'w-20',
      className: 'font-medium',
      cell: (entry) => formatNumber(entry.done),
    },
    {
      key: 'gap',
      header: t('Difference'),
      numeric: true,
      width: 'w-24',
      cell: (entry) => <Change>{amountChange(entry.done - entry.planned)}</Change>,
    },
  ];
}

type View = 'behind' | 'now';

/** The running week, or the mean of the weeks behind; whichever there is when only one is. */
function shownPlan({ plan, run }: MusclesOverTime, picked: View, unit: PlanUnit) {
  if (run !== null && (plan === null || picked === 'now'))
    return {
      view: 'now' as const,
      muscles: run.muscles,
      meta: t('{program}, {unit, select, Cycle{cycle} other{week}} {week} so far', {
        program: run.program_name ?? t('Program'),
        unit,
        week: run.week,
      }),
    };
  return {
    view: 'behind' as const,
    muscles: plan?.muscles ?? [],
    meta: t(
      '{count, plural, one{Average of {count} program week} other{Average of {count} program weeks}}',
      { count: plan?.weeks ?? 0 },
    ),
  };
}

/** The muscles on a phone, each with its bar. */
function MuscleLines({
  muscles,
  top,
}: Pick<ReturnType<typeof shownPlan>, 'muscles'> & { top: number }) {
  const { link } = usePeriod();
  const opens = useOpens();
  return (
    <ul className="lg:hidden">
      {muscles.map((entry) => (
        <li key={entry.muscle} className="border-b border-line">
          <Link
            to={link(musclePath(entry.muscle))}
            className="grid grid-cols-[6rem_minmax(0,1fr)_auto] items-center gap-3 py-2 text-sm"
          >
            <span className="truncate">{muscleWord(entry.muscle)}</span>
            <DoneBar entry={entry} top={top} opens={opens} />
            <span className="tabular-nums">
              {rich(
                '{done} <q>of {planned}</q>',
                { q: (text) => <span className="text-mu">{text}</span> },
                { done: formatNumber(entry.done), planned: formatNumber(entry.planned) },
              )}
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}

/** The sets the program prescribes against the ones done: the running week, or the weeks behind. */
export function PlanAgainstDone({ data }: { data: MusclesOverTime }) {
  const { link } = usePeriod();
  const opens = useOpens();
  const [picked, setPicked] = useState<View>('behind');
  const { view, muscles, meta } = shownPlan(data, picked, usePlanUnit(data.run?.program_id));
  if (muscles.length === 0) return null;
  const top = Math.max(...muscles.flatMap((entry) => [entry.planned, entry.done]));
  return (
    <Section
      title={t('Program against done')}
      meta={
        <span className="max-lg:hidden">
          {meta}. {t('The tick is the program')}
        </span>
      }
      actions={
        data.plan !== null && data.run !== null ? (
          <Segmented
            options={[
              { value: 'behind', label: t('So far') },
              { value: 'now', label: t('This week') },
            ]}
            value={view}
            onChange={setPicked}
            className="max-lg:w-44"
          />
        ) : undefined
      }
    >
      <p className="mt-2 text-[13px] text-mu lg:hidden">
        {meta}. {t('The tick is the program')}
      </p>
      <DataTable
        label={t('Program against done')}
        columns={planColumns(top, opens)}
        rows={muscles}
        rowKey={(entry) => entry.muscle}
        rowHref={(entry) => link(musclePath(entry.muscle))}
      />
      <MuscleLines {...{ muscles, top }} />
    </Section>
  );
}
