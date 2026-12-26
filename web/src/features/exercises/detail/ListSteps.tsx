import { Link } from 'react-router-dom';
import { formatDay, formatMonthDay } from '../../../lib/format';
import { dayOf } from '../../../stats/moment';
import { useOpens } from '../../../stats/opens';
import { Section } from '../../../ui/Section';
import { Swatch } from '../../../ui/Swatch';
import { stepRows, type StepAt, type Steps } from './stepRows';
import { t } from '../../../text/text';
import { countOfReps } from '../../../text/counts';

const ROW = 34;

function Dot({ at, value }: { at: StepAt; value: Steps['values'][number] }) {
  const opens = useOpens();
  const { reps, workout_id: id, started_at: started } = at.point;
  const facts = [value.label, reps !== null && countOfReps(reps), formatDay(dayOf(started))];
  const text = facts.filter(Boolean).join(' · ');
  return (
    <li className="absolute" style={{ left: `${at.left}%`, top: `${at.top}%` }}>
      <Link
        to={opens.workout(id).to}
        aria-label={text}
        title={text}
        className="absolute -left-3 -top-3 grid h-6 w-6 place-items-center rounded-full"
      >
        <span
          className="h-3 w-3 rounded-full border border-bds bg-ac"
          style={value.color ? { backgroundColor: value.color } : undefined}
        />
      </Link>
      {reps !== null && (
        <span
          className={`absolute -translate-x-1/2 text-[11px] leading-none tabular-nums text-tx ${at.isStepDown ? 'top-2.5' : '-top-[21px]'}`}
          aria-hidden
        >
          {reps}
        </span>
      )}
    </li>
  );
}

/** The hardest value of each workout as steps on the list, the reps above each dot. */
export function ListSteps({ steps }: { steps: Steps }) {
  const { values, points } = steps;
  if (points.length === 0) return null;
  const { rows, dots, line } = stepRows(steps);
  const days = [points[0]!, ...(points.length > 1 ? [points.at(-1)!] : [])];
  return (
    <Section title={t('Hardest value of each workout')} meta={t('Higher is harder')}>
      <div className="grid grid-cols-[minmax(72px,auto)_minmax(0,1fr)] gap-x-3 pt-4">
        <ul>
          {rows.map(({ label, color }) => (
            <li
              key={label}
              className="flex max-w-40 items-center gap-2 text-[13px] text-mu"
              style={{ height: ROW }}
            >
              {color && <Swatch color={color} className="h-2.5 w-2.5" />}
              <span className="truncate">{label}</span>
            </li>
          ))}
        </ul>
        <div className="relative" style={{ height: rows.length * ROW }}>
          {rows.map(({ label }, index) => (
            <span
              key={label}
              className="absolute inset-x-0 border-t border-divider"
              style={{ top: (index + 0.5) * ROW }}
            />
          ))}
          <svg
            className="absolute inset-0 h-full w-full"
            viewBox="0 0 100 100"
            preserveAspectRatio="none"
            aria-hidden
          >
            <path
              d={line}
              fill="none"
              stroke="var(--ac)"
              strokeWidth={2}
              vectorEffect="non-scaling-stroke"
            />
          </svg>
          <ul aria-label={t('Hardest value of each workout')}>
            {dots.map((dot) => (
              <Dot key={dot.point.workout_id} at={dot} value={values[dot.point.value]!} />
            ))}
          </ul>
        </div>
        <p className="col-start-2 mt-1 flex justify-between text-xs text-mu">
          {days.map(({ workout_id: id, started_at: started }) => (
            <span key={id}>{formatMonthDay(dayOf(started))}</span>
          ))}
        </p>
      </div>
    </Section>
  );
}
