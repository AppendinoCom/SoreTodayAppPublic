import type { PlanCheck, PlanCheckWeek } from '../api/types';
import { formatNumber } from '../lib/format';
import { muscleName } from '../stats/words';
import { SectionCard } from '../ui/States';
import { Status } from '../ui/Status';
import { useDesktop } from '../ui/useDesktop';
import { dayLabels, setsText, STATUS_WORD } from './checkText';
import { gradedOf } from './MuscleSets';
import { planText } from '../text/planTexts';
import { t } from '../text/text';

/** So many days still have room for their names over them on a computer. */
const NAMED_DAYS = 7;

type Trained = PlanCheckWeek['days'][number]['muscles'][number];

/** The sets of a muscle on a day; a dot says that it works hard on the day beside it too. */
function Cell({ trained }: { trained: Trained | undefined }) {
  if (trained === undefined || trained.sets === 0) return <span className="text-li">–</span>;
  const { sets, in_a_row: inARow } = trained;
  if (inARow === null) return formatNumber(sets);
  return (
    <span
      className="relative"
      title={t('{sets}, hard on two days in a row', { sets: setsText(sets) })}
    >
      <Status tone={STATUS_WORD[inARow].tone} className="absolute -left-3 top-0 h-full">
        <span className="sr-only">{t('Hard on two days in a row')}</span>
      </Status>
      {formatNumber(sets)}
    </span>
  );
}

type Days = PlanCheckWeek['days'];

const DayHeads = ({ days, labels }: { days: Days; labels: readonly string[] }) => (
  <thead className="text-xs text-mu">
    <tr className="border-b border-line">
      <th className="w-24 py-2 text-left font-normal lg:w-36">{t('Muscle')}</th>
      {days.map((day, index) => (
        <th
          key={day.position}
          scope="col"
          title={planText(day.name)}
          className="truncate px-1 py-2 text-center font-normal"
        >
          {labels[index]}
        </th>
      ))}
    </tr>
  </thead>
);

/** What the numbers over the muscles stand for. */
const DayNames = ({ days }: { days: Days }) => (
  <ol className="mt-2 flex flex-wrap gap-x-4 gap-y-0.5 text-xs text-mu">
    {days.map((day, index) => (
      <li key={day.position}>
        {index + 1} {planText(day.name)}
      </li>
    ))}
  </ol>
);

/** The graded muscles down and the training days across. */
export function MusclesByDay({
  week,
  check,
  about,
}: {
  week: PlanCheckWeek;
  check: PlanCheck;
  about: string | undefined;
}) {
  const isDesktop = useDesktop();
  const { days } = week;
  const { kind } = check.subject;
  if (days.length < 2) return null;
  const hasNames = isDesktop && days.length <= NAMED_DAYS;
  const on = (dayIndex: number, muscle: string) =>
    days[dayIndex]?.muscles.find((each) => each.muscle === muscle);
  const muscles = gradedOf(week)
    .map(({ muscle }) => muscle)
    .filter((muscle) => days.some((_, index) => (on(index, muscle)?.sets ?? 0) > 0));
  const isFlagged = days.some((day) => day.muscles.some((each) => each.in_a_row !== null));
  return (
    <SectionCard title={about ? t('Muscles by day, {week}', { week: about }) : t('Muscles by day')}>
      <div className="scrollbar-thin overflow-x-auto lg:-mt-3">
        <table className="w-full table-fixed text-[13.5px]" aria-label={t('Muscles by day')}>
          <DayHeads days={days} labels={dayLabels(kind, days, hasNames)} />
          <tbody>
            {muscles.map((muscle) => (
              <tr key={muscle} className="border-b border-line">
                <th scope="row" className="truncate py-1.5 pr-2 text-left font-normal">
                  {muscleName(muscle)}
                </th>
                {days.map((day, index) => (
                  <td key={day.position} className="px-1 py-1.5 text-center tabular-nums">
                    <Cell trained={on(index, muscle)} />
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {!hasNames && kind === 'program' && <DayNames days={days} />}
      {isFlagged && <p className="mt-2 text-xs text-mu">{t('Dot: hard on two days in a row.')}</p>}
    </SectionCard>
  );
}
