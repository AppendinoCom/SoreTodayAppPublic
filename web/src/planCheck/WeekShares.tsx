import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { PlanCheck, PlanCheckWeek } from '../api/types';
import { formatNumber } from '../lib/format';
import { RangeBar } from '../ui/charts/Small';
import { SectionCard } from '../ui/States';
import { Status } from '../ui/Status';
import { minutesText, STATUS_WORD, weekdayOf } from './checkText';
import { andList } from '../text/lists';
import { planText } from '../text/planTexts';
import { inSentence, t, tc } from '../text/text';

/** What else the numbers of a week say: balance, movements, reps and the time of its days. */

interface Amount {
  name: string;
  value: number;
  range?: readonly [number, number];
}

function AmountRows({ label, rows }: { label: string; rows: readonly Amount[] }) {
  const top = Math.max(1, ...rows.map(({ value, range }) => Math.max(value, range?.[1] ?? 0)));
  return (
    <ul aria-label={label}>
      {rows.map(({ name, value, range }) => (
        <li
          key={name}
          className="grid grid-cols-[7.5rem_minmax(0,1fr)_2.75rem] items-center gap-2 py-1 text-[13px]"
        >
          <span className="truncate" title={name}>
            {name}
          </span>
          <RangeBar
            value={value}
            range={range}
            top={top}
            tip={{
              title: name,
              rows: [
                { name: t('Sets'), color: 'var(--ac)', value: formatNumber(value) },
                ...(range
                  ? [
                      {
                        name: t('Guideline'),
                        color: '',
                        value: `${formatNumber(range[0])}–${formatNumber(range[1])}`,
                      },
                    ]
                  : []),
              ],
            }}
          />
          <span className="text-right tabular-nums">
            {value > 0 ? formatNumber(value) : <span className="text-mu">{t('None')}</span>}
          </span>
        </li>
      ))}
    </ul>
  );
}

const SIDE: Record<PlanCheckWeek['balances'][number]['first']['side'], string> = {
  ...{
    push: tc('balance', 'Push'),
    pull: tc('balance', 'Pull'),
    quad: t('Knees'),
    hinge: t('Hips'),
  },
};

export function Balance({ week }: { week: PlanCheckWeek }) {
  return (
    <SectionCard title={t('Balance')}>
      <div className="space-y-4">
        {week.balances.map(({ check, first, second, min, max }) => {
          const names = [SIDE[first.side], SIDE[second.side]] as const;
          return (
            <div key={check}>
              <AmountRows
                label={andList([names[0], inSentence(names[1])])}
                rows={[
                  { name: names[0], value: first.sets },
                  {
                    name: names[1],
                    value: second.sets,
                    range: [first.sets * min, first.sets * max],
                  },
                ]}
              />
              <p className="mt-0.5 text-xs text-mu">
                {t('Guideline: {second} at {min}–{max} times {first}', {
                  second: inSentence(names[1]),
                  min: formatNumber(min),
                  max: formatNumber(max),
                  first: inSentence(names[0]),
                })}
              </p>
            </div>
          );
        })}
      </div>
    </SectionCard>
  );
}

export function Movements({ week }: { week: PlanCheckWeek }) {
  const missing = week.not_classified.map(({ name }) => name).join(', ');
  return (
    <SectionCard title={t('Movement patterns')}>
      <AmountRows
        label={t('Movement patterns')}
        rows={week.movements.map(({ name, sets }) => ({ name, value: sets }))}
      />
      {missing && (
        <p className="mt-1.5 text-xs text-mu">
          {t(
            'Not sorted by movement yet: {missing}. They count toward muscles, not toward patterns or balance.',
            { missing },
          )}
        </p>
      )}
    </SectionCard>
  );
}

export function RepRanges({ week: { reps } }: { week: PlanCheckWeek }) {
  return (
    <SectionCard title={t('Rep ranges')}>
      <AmountRows
        label={t('Rep ranges')}
        rows={[
          { name: t('Heavy 1–5'), value: reps.heavy },
          { name: t('Moderate 6–12'), value: reps.moderate },
          { name: t('Light 13+'), value: reps.light },
        ]}
      />
    </SectionCard>
  );
}

const Quiet = ({ children }: { children: ReactNode }) => (
  <p className="mt-1.5 text-xs text-mu">{children}</p>
);

/** How long each day takes, against the time the lifter has. */
export function SessionTimes({ week, check }: { week: PlanCheckWeek; check: PlanCheck }) {
  const { session_minutes: budget } = check.checked_for;
  return (
    <SectionCard title={t('Session time')}>
      <ul className="lg:-mt-3">
        {week.days.map((day) => {
          const status = day.minutes_status;
          return (
            <li
              key={day.position}
              className="flex flex-wrap items-baseline gap-x-3 border-b border-line py-1.5 text-[13px]"
            >
              <span className="min-w-0 flex-1 truncate" title={planText(day.name)}>
                {[weekdayOf(check.subject.kind, day), planText(day.name)]
                  .filter(Boolean)
                  .join(' · ')}
              </span>
              {status !== null && status !== 'on_target' && (
                <Status tone={STATUS_WORD[status].tone}>{STATUS_WORD[status].word}</Status>
              )}
              <span className="shrink-0 tabular-nums">{minutesText(day.minutes)}</span>
            </li>
          );
        })}
      </ul>
      <Quiet>
        {budget === null ? (
          <Link to="/profile/profile" className="link">
            {t('Save your training profile to check sessions against your time.')}
          </Link>
        ) : (
          t('Your sessions: {length}', { length: minutesText(budget) })
        )}
      </Quiet>
    </SectionCard>
  );
}
