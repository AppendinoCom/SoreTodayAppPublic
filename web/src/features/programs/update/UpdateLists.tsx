import type { ReactNode } from 'react';
import type { ProgramUpdate } from '../../../api/types';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { cn } from '../../../ui/cn';
import { SectionCard } from '../../../ui/States';
import { asideLines, changedDays, changeText, weeksText, type ChangedDay } from './updateText';
import type { useSlots } from './useProgramUpdatePage';
import { t } from '../../../text/text';

type Slots = ReturnType<typeof useSlots>;

/** One exercise with a tick; without `onChange` there is nothing to choose. */
function ExerciseRow({
  name,
  isOn,
  onChange,
  children,
}: {
  name: string;
  isOn: boolean;
  onChange?: ((isOn: boolean) => void) | undefined;
  children: ReactNode;
}) {
  const content = (
    <span
      className={cn(
        'grid min-w-0 flex-1 gap-x-6 gap-y-0.5 lg:grid-cols-[minmax(0,240px)_minmax(0,1fr)]',
        !isOn && 'text-mu',
      )}
    >
      <span className="text-card-title-sm lg:text-[13.5px] lg:font-medium">{name}</span>
      <span className="block text-body-sm lg:text-[13.5px]">{children}</span>
    </span>
  );
  return (
    <li className="border-t border-bd first:border-t-0 lg:border-line">
      {onChange ? (
        <label className="flex cursor-pointer items-start gap-3 py-2.5 lg:py-2">
          <input
            type="checkbox"
            className="mt-0.5 h-4 w-4 shrink-0 accent-[var(--ac)]"
            checked={isOn}
            onChange={(event) => onChange(event.target.checked)}
          />
          {content}
        </label>
      ) : (
        <div className="py-2.5 lg:py-2">{content}</div>
      )}
    </li>
  );
}

/** What changes and in which weeks; the weeks are a column of their own where there is room. */
const Line = ({ weeks, children }: { weeks: string | null; children: ReactNode }) => (
  <span className={cn('block', weeks !== null && 'sm:grid sm:grid-cols-[120px_minmax(0,1fr)]')}>
    {weeks !== null && (
      <span className="text-mu">
        {weeks}
        <span className="sm:hidden"> · </span>
      </span>
    )}
    <span>{children}</span>
  </span>
);

function DayChanges({
  day,
  weekCount,
  left,
  canChoose,
}: {
  day: ChangedDay;
  weekCount: number;
  left: Slots;
  canChoose: boolean;
}) {
  const scale = usePreferences().prefs.effortScale;
  return (
    <section aria-label={day.name}>
      <h3 className="mb-1 text-secondary text-mu">{day.name}</h3>
      <ul>
        {day.exercises.map(({ slotId, name, changes }) => (
          <ExerciseRow
            key={slotId}
            name={name}
            isOn={!left.has(slotId)}
            onChange={canChoose ? (isOn) => left.put(slotId, !isOn) : undefined}
          >
            {changes.map((change) => {
              const text = changeText(change, scale);
              const when = weeksText(change.weeks, weekCount);
              return (
                <Line key={`${when} ${text}`} weeks={when}>
                  {text}
                </Line>
              );
            })}
          </ExerciseRow>
        ))}
      </ul>
    </section>
  );
}

/** What the new version changes, by day and exercise, each to be taken or left. */
export function WhatChanges({ update, left }: { update: ProgramUpdate; left: Slots }) {
  const { weeks } = update;
  const days = changedDays(update.changes);
  const aside = asideLines(update, left.slots);
  const slots = days.flatMap(({ exercises }) => exercises.map(({ slotId }) => slotId));
  const canChoose = update.can_choose && slots.length > 0;
  const isAllOn = left.slots.size === 0;
  const isSame = slots.length === 0 && aside.length === 0 && weeks.from === weeks.to;
  return (
    <SectionCard
      title={t('What changes')}
      description={canChoose ? t('Untick an exercise to leave it as it is.') : undefined}
      actions={
        canChoose && (
          <button
            type="button"
            className="link text-body-sm lg:text-[13px]"
            onClick={() => left.set(isAllOn ? slots : [])}
          >
            {isAllOn ? t('Select none') : t('Select all')}
          </button>
        )
      }
    >
      <div className="space-y-5 text-body-sm lg:text-[13.5px]">
        {isSame && <p className="text-mu">{t('No exercise, set or note reads differently.')}</p>}
        {weeks.from !== weeks.to && (
          <p>{t('Weeks {from} → {to}', { from: weeks.from, to: weeks.to })}</p>
        )}
        {days.map((day) => (
          <DayChanges
            key={day.name}
            day={day}
            weekCount={weeks.to}
            left={left}
            canChoose={canChoose}
          />
        ))}
        {aside.length > 0 && (
          <div className="space-y-1 text-mu">
            {aside.map((text) => (
              <p key={text}>{text}</p>
            ))}
          </div>
        )}
      </div>
    </SectionCard>
  );
}

/** The exercises the new version lacks, each with a tick to keep it. */
export function OwnExercises({ update, removed }: { update: ProgramUpdate; removed: Slots }) {
  return (
    <SectionCard
      title={t('Not in the new version')}
      description={t('Ticked exercises stay in your plan.')}
    >
      <ul>
        {update.own.map(({ slot_id: slotId, name, day_name: day, weeks }) => (
          <li key={slotId} className="border-t border-bd first:border-t-0 lg:border-line">
            <label
              className={cn(
                'flex cursor-pointer items-start gap-3 py-2.5 lg:py-2',
                removed.has(slotId) && 'text-mu',
              )}
            >
              <input
                type="checkbox"
                className="mt-0.5 h-4 w-4 shrink-0 accent-[var(--ac)]"
                checked={!removed.has(slotId)}
                onChange={(event) => removed.put(slotId, !event.target.checked)}
              />
              <span className="min-w-0">
                <span className="block text-card-title-sm lg:text-[13.5px] lg:font-medium">
                  {name}
                </span>
                <span className="block text-body-sm text-mu lg:text-[13px]">
                  {[day, weeksText(weeks, update.weeks.from)].filter(Boolean).join(' · ')}
                </span>
              </span>
            </label>
          </li>
        ))}
      </ul>
    </SectionCard>
  );
}
