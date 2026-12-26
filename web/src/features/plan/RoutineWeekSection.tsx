import { ArrowUpDown, Undo2 } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { Routine, RoutineWeek, RoutineWeekDay } from '../../api/types';
import { formatLongDay, formatWeekday } from '../../lib/format';
import { useRoutineChoices } from '../../routines/useRoutineChoices';
import { Menu, type MenuItem } from '../../ui/Menu';
import { Section } from '../../ui/Section';
import type { RoutineWeekChange } from './useRoutineWeek';
import { t } from '../../text/text';

type OnChange = (change: RoutineWeekChange) => void;

/** `Friday · Pull`: a day and what it holds now. */
const dayLine = ({ day, routine_name }: RoutineWeekDay): string =>
  `${formatLongDay(day)} · ${routine_name ?? t('Rest day')}`;

const moveHeading = ({ routine_id: id, routine_name: routine }: RoutineWeekDay): string => {
  if (id === null) return t('Move a workout here');
  return routine === null ? t('Move it to') : t('Move {routine} to', { routine });
};

/** Where the workout of a day may go, or for a rest day which workout may come to it. */
export function moveMenu(day: RoutineWeekDay, week: RoutineWeek, onChange: OnChange): MenuItem[] {
  const isRest = day.routine_id === null;
  const others = isRest
    ? week.days.filter((other) => other.can_move_to.includes(day.day))
    : week.days.filter((other) => day.can_move_to.includes(other.day));
  return others.map((other, index) => {
    const [from, to] = isRest ? [other.day, day.day] : [day.day, other.day];
    return {
      label: dayLine(other),
      onSelect: () => onChange({ type: 'move', from, to }),
      ...(index === 0 && {
        heading: moveHeading(day),
      }),
    };
  });
}

/** `Moved from Wednesday`, `Moved to Saturday`, `Done`: what is different about the day this week. */
export function dayRemark(day: RoutineWeekDay): string | null {
  if (day.is_trained && day.routine_id !== null) return t('Done');
  if (day.moved_from) return t('Moved from {weekday}', { weekday: formatWeekday(day.moved_from) });
  return day.moved_to ? t('Moved to {weekday}', { weekday: formatWeekday(day.moved_to) }) : null;
}

function WeekdayPick({
  weekday,
  name,
  routines,
  value,
  disabled,
  onChange,
}: {
  weekday: number;
  name: string;
  routines: readonly Routine[];
  value: string | null;
  disabled: boolean;
  onChange: OnChange;
}) {
  const choices = useRoutineChoices(routines);
  return (
    <select
      className="field w-full max-w-72"
      aria-label={t('Every {weekday}', { weekday: name })}
      value={value ?? ''}
      disabled={disabled}
      onChange={(event) =>
        onChange({ type: 'weekday', weekday, routineId: event.target.value || null })
      }
    >
      <option value="">{t('Rest day')}</option>
      {choices.map((choice) => (
        <option key={choice.value} value={choice.value}>
          {choice.label}
        </option>
      ))}
    </select>
  );
}

type RoutineDayRowProps = RoutineWeekProps & { day: RoutineWeekDay; index: number };

function RoutineDayRow(props: RoutineDayRowProps) {
  const { week, day, index, routines, readOnly, isBusy, onChange } = props;
  const name = formatWeekday(day.day);
  const every = week.weekdays[index];
  const remark = dayRemark(day);
  const moves = readOnly ? [] : moveMenu(day, week, onChange);
  return (
    <tr className="border-b border-line">
      <th scope="row" className="w-28 py-1.5 pr-4 text-left font-normal">
        {name}
      </th>
      <td className="py-1.5 pr-6">
        {readOnly ? (
          (every?.routine_name ?? t('Rest day'))
        ) : (
          <WeekdayPick
            weekday={index + 1}
            name={name}
            routines={routines}
            value={every?.routine_id ?? null}
            disabled={isBusy}
            onChange={onChange}
          />
        )}
        {remark && (
          <p className="mt-1 text-xs text-mu lg:hidden">
            {t('This week: {routine} · {remark}', {
              routine: day.routine_name ?? t('Rest day'),
              remark,
            })}
          </p>
        )}
      </td>
      <td className="hidden py-1.5 pr-2 lg:table-cell">
        <span className={day.routine_id === null ? 'text-mu' : undefined}>
          {day.routine_name ?? t('Rest day')}
        </span>
        {remark && <span className="text-mu"> · {remark}</span>}
      </td>
      <td className="w-9 py-1.5 text-right">
        {moves.length > 0 && (
          <Menu label={t('Move {weekday} this week', { weekday: name })} items={moves}>
            <ArrowUpDown size={15} />
          </Menu>
        )}
      </td>
    </tr>
  );
}

const trainingDays = (count: number): string =>
  count === 0
    ? t('No training days yet')
    : t('{count, plural, one{{count} training day} other{{count} training days}} a week', {
        count,
      });

export interface RoutineWeekProps {
  week: RoutineWeek;
  routines: readonly Routine[];
  /** Whether the week above is planned already and so does not follow a change here. */
  isAccepted: boolean;
  readOnly: boolean;
  isBusy: boolean;
  onChange: OnChange;
  /** The plan check of the week, under its days. */
  check?: ReactNode;
}

/**
 * The lifter's own week for training without a program: a routine for each weekday, and this week
 * with its moves beside it.
 */
export function RoutineWeekSection(props: RoutineWeekProps) {
  const { week, readOnly, isBusy, onChange } = props;
  // While a program runs its days are trained: this week waits, so it is folded away.
  const [open, setOpen] = useState(!week.follows_program);
  const days = week.weekdays.filter(({ routine_id }) => routine_id !== null).length;
  const canUndo = open && week.has_moves && !readOnly;
  return (
    <Section
      title={t('Routines by day')}
      meta={trainingDays(days)}
      className="mt-8 lg:mt-10"
      actions={
        <>
          {canUndo && (
            <button
              type="button"
              className="btn btn-ghost btn-sm"
              disabled={isBusy}
              onClick={() => onChange({ type: 'undo' })}
            >
              <Undo2 size={14} /> {t("Undo this week's moves")}
            </button>
          )}
          {week.follows_program && (
            <button
              type="button"
              className="btn btn-ghost btn-sm"
              aria-expanded={open}
              onClick={() => setOpen(!open)}
            >
              {open ? t('Hide') : t('Show')}
            </button>
          )}
        </>
      }
    >
      {open && <RoutineWeekBody {...props} />}
      {open && days > 0 && props.check}
    </Section>
  );
}

const hintOf = (week: RoutineWeek, isAccepted: boolean): string =>
  week.follows_program
    ? t(
        'You follow a program now, so its days are planned. Your routines take over when no program runs or yours is paused.',
      )
    : [
        t(
          'Pick a routine for each day you train; the other days are rest days. Moving a workout changes only this week.',
        ),
        isAccepted && t('The plan above takes a change in once you plan the rest again.'),
      ]
        .filter(Boolean)
        .join(' ');

function RoutineWeekBody(props: RoutineWeekProps) {
  const { week, routines, readOnly } = props;
  if (routines.length === 0)
    return (
      <p className="py-3 text-[13px] text-mu">
        {t('Make a routine first; the week is built from your routines.')}{' '}
        {!readOnly && (
          <Link className="link" to="/workouts/routines/new">
            {t('New routine')}
          </Link>
        )}
      </p>
    );
  return (
    <>
      <p className="py-2.5 text-[13px] text-mu">{hintOf(week, props.isAccepted)}</p>
      <table className="w-full text-[13.5px]">
        <thead className="text-left text-xs text-mu">
          <tr className="border-b border-line">
            <th className="py-1.5 font-normal">
              <span className="sr-only">{t('Day')}</span>
            </th>
            <th className="py-1.5 font-normal">{t('Every week')}</th>
            <th className="hidden py-1.5 font-normal lg:table-cell">{t('This week')}</th>
            <th>
              <span className="sr-only">{t('Move')}</span>
            </th>
          </tr>
        </thead>
        <tbody>
          {week.days.map((day, index) => (
            <RoutineDayRow key={day.day} {...props} day={day} index={index} />
          ))}
        </tbody>
      </table>
    </>
  );
}
