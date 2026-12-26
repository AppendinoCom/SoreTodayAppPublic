import { useState } from 'react';
import type { CardioToday } from '../../../api/types';
import type { ActivityId, CardioActivity } from '../../../cardio/types';
import { StartButton } from '../../../live/start/StartButton';
import { formatClock } from '../../../lib/format';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { Section } from '../../../ui/Section';
import { Choose, Row } from '../SmartOptions';
import { BuiltSession } from './BuiltSession';
import {
  distanceGoals,
  distanceGoalText,
  freeStart,
  goalLine,
  goalUnit,
  TIME_GOALS,
  timeGoalText,
  typedGoal,
  type FreeCardio,
  type GoalKind,
} from './freeCardio';
import { LAST_STARTS, lastStartOf, withFreeStart, type Goal, type LastStart } from './lastStart';
import { t } from '../../../text/text';

const GROUPS: Record<CardioToday['activities'][number]['group'], string> = {
  at_gym: t('Machines'),
  no_equipment: t('No equipment needed'),
  elsewhere: t('Not at this gym'),
  skipped: t('Not in your activities'),
};

const OWN = 'own';

function ActivityField({
  offered,
  activities,
  value,
  onChange,
}: {
  offered: CardioToday['activities'];
  activities: readonly CardioActivity[];
  value: ActivityId;
  onChange: (activity: ActivityId) => void;
}) {
  const groups = Object.entries(GROUPS).flatMap(([group, label]) => {
    const own = offered.filter((each) => each.group === group);
    return own.length > 0 ? [{ label, own }] : [];
  });
  return (
    <select
      className="field max-w-64"
      aria-label={t('Activity to start')}
      value={value}
      onChange={(event) => onChange(event.target.value as ActivityId)}
    >
      {groups.map(({ label, own }) => (
        <optgroup key={label} label={label}>
          {own.map(({ activity: id }) => (
            <option key={id} value={id}>
              {activities.find((each) => each.id === id)?.name ?? id}
            </option>
          ))}
        </optgroup>
      ))}
    </select>
  );
}

/** The last goal as it would be typed, when it is none of the usual ones. */
function typedAtFirst({ kind, value }: FreeCardio, goals: readonly number[]): string | null {
  if (value === null || goals.includes(value)) return null;
  if (kind === 'distance') return String(value);
  return value % 60 === 0 ? String(value / 60) : formatClock(value);
}

/** How long or how far: a few usual ones, or a number typed. */
function GoalValue({
  free,
  goals,
  text,
  unit,
  onChange,
}: {
  free: FreeCardio;
  goals: readonly number[];
  text: (value: number) => string;
  unit: string;
  onChange: (value: number | null) => void;
}) {
  const [typed, setTyped] = useState(() => typedAtFirst(free, goals));
  const isWrong = Boolean(typed?.trim()) && free.value === null;
  return (
    <>
      <Choose
        label={free.kind === 'time' ? t('Time') : t('Distance')}
        options={[
          ...goals.map((goal) => ({ value: String(goal), label: text(goal) })),
          { value: OWN, label: t('Custom') },
        ]}
        value={typed === null ? String(free.value) : OWN}
        onChange={(next) => {
          setTyped(next === OWN ? '' : null);
          onChange(next === OWN ? null : Number(next));
        }}
      />
      {typed !== null && (
        <div className="mt-2.5">
          <label className="flex items-center gap-2">
            <input
              className="field w-32"
              inputMode="decimal"
              autoFocus
              aria-label={free.kind === 'time' ? t('Minutes') : t('Distance ({unit})', { unit })}
              value={typed}
              aria-invalid={isWrong}
              onChange={({ target }) => {
                setTyped(target.value);
                onChange(typedGoal(free.kind, target.value));
              }}
            />
            <span className="text-mu">{unit}</span>
          </label>
          {isWrong && (
            <span className="mt-1 block text-xs text-rd">{t('Enter a number above zero.')}</span>
          )}
        </div>
      )}
    </>
  );
}

interface FreeSessionProps {
  /** Picked to begin with; else the first on offer. */
  usual: ActivityId | undefined;
  offered: CardioToday['activities'];
  activities: readonly CardioActivity[];
  unit: DistanceUnit;
}

/** What it runs towards, or a session of its own. */
type Kind = GoalKind | 'build';

const NO_GOAL = { kind: 'none', value: null } as const;

/** The way an activity was last started. */
const kindOf = ({ way, goal }: LastStart): Kind =>
  way === 'guided' ? 'build' : way === 'goal' && goal ? goal.kind : 'none';

/** What is picked: the activity and how it is started, as it last was. */
function useFreeCardio({ usual, offered, activities, unit }: FreeSessionProps) {
  const { raw } = usePreferences();
  const lastOf = (id: ActivityId | undefined) =>
    id === undefined ? null : lastStartOf(raw[LAST_STARTS], id, unit);
  const [picked, setPicked] = useState(usual ?? offered[0]?.activity);
  const [last, setLast] = useState(() => lastOf(picked));
  const [kind, setKind] = useState<Kind>(last ? kindOf(last) : 'none');
  const [goal, setGoal] = useState<Goal>(last?.goal ?? NO_GOAL);
  const activity = activities.find((each) => each.id === picked);
  /** Its last goal of that kind, else the second of the usual values. */
  const pickKind = (next: Kind) => {
    setKind(next);
    if (next === 'none' || next === 'build') return;
    if (last?.goal?.kind === next) return setGoal(last.goal);
    const goals = next === 'time' ? TIME_GOALS : activity ? distanceGoals(activity, unit) : [];
    setGoal({ kind: next, value: goals[1] ?? null });
  };
  const pickActivity = (id: ActivityId) => {
    const before = lastOf(id);
    setPicked(id);
    setLast(before);
    setKind(before ? kindOf(before) : 'none');
    setGoal(before?.goal ?? NO_GOAL);
  };
  const setValue = (value: number | null) => setGoal((now) => ({ ...now, value }));
  return { activity, last, kind, goal, pickKind, pickActivity, setValue };
}

/** Just going, or towards a goal: what it does here, and its start. */
function FreeStart({
  free,
  activity,
  unit,
}: {
  free: FreeCardio;
  activity: CardioActivity;
  unit: DistanceUnit;
}) {
  const { raw, update } = usePreferences();
  return (
    <>
      <p className="text-[13px] text-mu">{goalLine(free)}</p>
      <StartButton
        request={freeStart(free, activity, unit)}
        label={t('Start')}
        className="btn btn-secondary"
        disabled={free.kind !== 'none' && free.value === null}
        onStart={() => void update({ [LAST_STARTS]: withFreeStart(raw[LAST_STARTS], free, unit) })}
      />
    </>
  );
}

const kindsOf = (
  activity: CardioActivity,
  unit: DistanceUnit,
): { value: Kind; label: string }[] => [
  { value: 'none', label: t('Just go') },
  { value: 'time', label: t('Time') },
  ...(distanceGoals(activity, unit).length > 0
    ? [{ value: 'distance' as const, label: t('Distance') }]
    : []),
  { value: 'build', label: t('Build') },
];

/** Any activity without a plan: just go, towards a time or a distance, or a session of blocks. */
export function FreeSession(props: FreeSessionProps) {
  const { offered, activities, unit } = props;
  const { activity, last, kind, goal, pickKind, pickActivity, setValue } = useFreeCardio(props);
  if (!activity) return null;
  const free: FreeCardio = {
    ...(kind === 'none' || kind === 'build' ? NO_GOAL : goal),
    activity: activity.id,
  };
  const own = goalUnit(activity.id, unit);
  const isTime = kind === 'time';
  return (
    <Section title={t('Start an activity')}>
      <div className="space-y-2.5 pt-3">
        <Row label={t('Activity')}>
          <ActivityField {...{ offered, activities }} value={activity.id} onChange={pickActivity} />
        </Row>
        <Row label={t('Session')}>
          <Choose
            label={t('Session')}
            options={kindsOf(activity, unit)}
            value={kind}
            onChange={pickKind}
          />
        </Row>
        {free.kind !== 'none' && (
          <Row label={isTime ? t('Time') : t('Distance')} tall>
            <GoalValue
              // The usual values and the last one are each activity's own.
              key={`${activity.id} ${free.kind}`}
              free={free}
              goals={isTime ? TIME_GOALS : distanceGoals(activity, unit)}
              text={isTime ? timeGoalText : (value) => distanceGoalText(value, own)}
              unit={isTime ? t('min') : own}
              onChange={setValue}
            />
          </Row>
        )}
        {kind === 'build' && last ? (
          <BuiltSession key={activity.id} activity={activity} last={last} />
        ) : (
          <FreeStart {...{ free, activity, unit }} />
        )}
      </div>
    </Section>
  );
}
