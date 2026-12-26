import type { ReactNode } from 'react';
import { TextField } from '../../ui/Fields';
import { formatMinutes } from '../../lib/format';
import type { DistanceUnit } from '../../prefs/appPrefs';
import { SessionBuilder } from '../../cardio/SessionBuilder';
import { SessionShape } from '../../cardio/SessionShape';
import { TYPE_LABEL } from '../../cardio/labels';
import type { CardioActivity, CardioRequest, CardioSession } from '../../cardio/types';
import { useCardioSession, type SessionDraft } from '../../cardio/useCardio';
import { DurationField, DurationOfBlocks } from './PlanItemFields';
import type { BuiltSession, PlanForm } from './planItem';
import { rich } from '../../text/rich';
import { t } from '../../text/text';

/** How far and how long; the length of a session built from blocks is that of its blocks. */
export function CardioGoal({
  form,
  activity,
  built,
  unit,
  onChange,
}: {
  form: PlanForm;
  /** The activity picked; undefined for a sport of the lifter's own or a hard day. */
  activity: CardioActivity | undefined;
  built: BuiltSession | null;
  unit: DistanceUnit;
  onChange: (patch: Partial<PlanForm>) => void;
}) {
  return (
    <div className="space-y-5">
      {!activity && (
        <TextField
          label={t('Name (optional)')}
          maxLength={200}
          value={form.name}
          onChange={(event) => onChange({ name: event.target.value })}
        />
      )}
      <div className="grid grid-cols-2 gap-4 sm:max-w-sm">
        {activity?.has_distance && (
          <TextField
            label={t('Distance ({unit})', { unit })}
            inputMode="decimal"
            value={form.distance}
            onChange={(event) => onChange({ distance: event.target.value })}
          />
        )}
        {built?.minutes ? (
          <DurationOfBlocks minutes={built.minutes} />
        ) : (
          <DurationField form={form} onChange={onChange} />
        )}
      </div>
    </div>
  );
}

const inShort = ({ type, seconds }: CardioSession): string =>
  `${TYPE_LABEL[type]} · ${formatMinutes(Math.round(seconds / 60))}`;

/** What the phone starts the plan as, in a line. */
const startsAsLine = (session: CardioSession | undefined): ReactNode =>
  rich(
    'Starts on the phone as <b>{session}</b>',
    { b: (text) => <span className="tabular-nums text-tx">{text}</span> },
    { session: session ? inShort(session) : '…' },
  );

/** What the phone starts the plan as: its length, kind and shape. */
function StartsAs({ request, children }: { request: CardioRequest; children: ReactNode }) {
  const { data: session } = useCardioSession(request);
  return (
    <>
      <p className="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1 text-[13px]">
        <span className="text-mu">{startsAsLine(session)}</span>
        {children}
      </p>
      {session && <SessionShape parts={session.parts} height={40} className="mt-2" />}
    </>
  );
}

/** The session behind the plan: what it starts as, or the blocks it is built from. */
export function CardioSessionFields({
  activity,
  request,
  draft,
  building,
  onBuild,
}: {
  activity: CardioActivity | undefined;
  request: CardioRequest;
  draft: SessionDraft;
  building: boolean;
  onBuild: (built: boolean) => void;
}) {
  if (!activity || !building)
    return (
      <section className="border-t border-line pt-5" aria-label={t('Session')}>
        <StartsAs request={request}>
          {activity && (
            <button type="button" className="link" onClick={() => onBuild(true)}>
              {t('Build it from blocks')}
            </button>
          )}
        </StartsAs>
      </section>
    );
  return (
    <section className="border-t border-line pt-5" aria-label={t('Session')}>
      <SessionBuilder draft={draft} allowDistance={activity.has_distance} />
      <p className="mt-4 flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1 text-[13px]">
        <span className="text-mu">{draft.session && startsAsLine(draft.session)}</span>
        <button type="button" className="link" onClick={() => onBuild(false)}>
          {t('Remove the blocks')}
        </button>
      </p>
    </section>
  );
}
