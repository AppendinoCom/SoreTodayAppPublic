import type { CardioToday, SuggestedCardio } from '../../../api/types';
import { SessionShape } from '../../../cardio/SessionShape';
import type { ActivityId, CardioActivity } from '../../../cardio/types';
import { StartButton } from '../../../live/start/StartButton';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { GymChoice, Row } from '../SmartOptions';
import { lengthText, pacesText, reasonText, sessionName } from './cardioTodayText';
import { SessionParts } from './SessionParts';
import { t } from '../../../text/text';

/** What the session is done on: the one suggested, or another the gym allows. */
function ActivityPick({
  offered,
  activities,
  picked,
  onPick,
}: {
  offered: CardioToday['activities'];
  activities: readonly CardioActivity[];
  picked: ActivityId | null;
  onPick: (activity: ActivityId | null) => void;
}) {
  return (
    <select
      className="field max-w-64"
      aria-label={t('Activity')}
      value={picked ?? ''}
      onChange={(event) => onPick((event.target.value || null) as ActivityId | null)}
    >
      <option value="">{t('Suggested')}</option>
      {offered
        .filter(({ can_suggest: can }) => can)
        .map(({ activity: id }) => (
          <option key={id} value={id}>
            {activities.find((each) => each.id === id)?.name ?? id}
          </option>
        ))}
    </select>
  );
}

/** A session of cardio: what it is, why, its parts with their paces, and today its start. */
export function SuggestedSession({
  session,
  activities,
  offered,
  picked,
  onPick,
  unit,
  today,
  busy,
}: {
  session: SuggestedCardio;
  activities: readonly CardioActivity[];
  offered: CardioToday['activities'];
  picked: ActivityId | null;
  onPick: (activity: ActivityId | null) => void;
  unit: DistanceUnit;
  today: string;
  /** Another session is on its way. */
  busy: boolean;
}) {
  const activity = activities.find(({ id }) => id === session.activity);
  if (!activity) return null;
  const name = sessionName(session, activity);
  const paces = pacesText(session);
  return (
    <section aria-label={name}>
      <div className="mb-5 space-y-2.5 border-b border-line pb-4 lg:space-y-2">
        <Row label={t('Activity')}>
          <ActivityPick {...{ offered, activities, picked, onPick }} />
        </Row>
        <Row label={t('Gym')}>
          <GymChoice />
        </Row>
      </div>
      <h2 className="text-[22px] font-semibold leading-tight tracking-[-0.02em]">{name}</h2>
      <p className="mt-1 text-[13.5px]">{lengthText(session, today)}</p>
      <p className="mt-0.5 text-[13.5px] text-mu">{reasonText(session)}</p>
      <SessionShape parts={session.parts.map(shown)} className="mb-2 mt-4" />
      <SessionParts {...{ session, activity, unit }} />
      {paces && <p className="mt-2 text-[13px] text-mu">{paces}</p>}
      {session.day === today && (
        <div className="mt-4">
          <StartButton
            request={{
              ...{ from: 'cardio', name },
              cardio: { activity: activity.id, segments: session.segments },
            }}
            label={t('Start this session')}
            disabled={busy}
          />
        </div>
      )}
    </section>
  );
}

const shown = ({
  kind,
  estimated_seconds,
  zone_from,
  zone_to,
}: SuggestedCardio['parts'][number]) => ({
  ...{ kind, seconds: estimated_seconds, zone_from, zone_to },
});
