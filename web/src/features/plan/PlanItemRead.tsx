import { ArrowLeft } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { PlannedSession } from '../../api/types';
import { PartsTable } from '../../cardio/PartsTable';
import { SessionShape } from '../../cardio/SessionShape';
import { plannedActivityOf } from '../../cardio/plannedActivity';
import type { CardioRequest } from '../../cardio/types';
import { useCardioSession } from '../../cardio/useCardio';
import { useZoneBounds } from '../../cardio/useZoneBounds';
import { ManagedBanner } from '../../coaching/CoachBanner';
import type { useManagedByCoach } from '../../coaching/useCoaching';
import { formatLongDay, todayString } from '../../lib/format';
import { StartButton } from '../../live/start/StartButton';
import type { DistanceUnit } from '../../prefs/appPrefs';
import { ErrorState, PageHeader, Spinner } from '../../ui/States';
import type { PlanContext } from './planItem';
import { itemStart, itemText } from './planText';
import { requestOfItem, sessionRows } from './readPlan';
import { t } from '../../text/text';

const STATE = { done: t('Done'), skipped: t('Skipped') } as const;

/** The session the item starts as: its shape and what each part asks for. */
function ReadSession({ request, unit }: { request: CardioRequest; unit: DistanceUnit }) {
  const session = useCardioSession(request);
  const bounds = useZoneBounds();
  if (session.isError)
    return <ErrorState error={session.error} onRetry={() => void session.refetch()} />;
  if (!session.data) return <Spinner className="h-5 w-5 text-mu" />;
  const rows = sessionRows(session.data, { bounds, unit });
  return (
    <section aria-label={t('Session')} className="max-w-3xl">
      <SessionShape parts={session.data.parts} className="mb-2" />
      <PartsTable rows={rows} />
    </section>
  );
}

/** A cardio item of the plan for who only reads it: what it is, its session and its start. */
export function PlanItemRead({
  item,
  coach,
  context,
  unit,
}: {
  item: PlannedSession;
  coach: ReturnType<typeof useManagedByCoach>['coach'];
  context: PlanContext;
  unit: DistanceUnit;
}) {
  const words = { ...context, unit };
  const { what, how, state } = itemText(item, words);
  const start = itemStart(item, words, todayString());
  const facts = [state && STATE[state], how].filter(Boolean).join(' · ');
  const isKnown = plannedActivityOf(item.document, context.catalogue) !== undefined;
  const request = isKnown ? requestOfItem(item, context) : null;
  return (
    <>
      <ManagedBanner coach={coach} />
      <PageHeader
        back={
          <Link
            to="/workouts/plan"
            state={{ day: item.day }}
            className="link inline-flex items-center gap-1 text-sm"
          >
            <ArrowLeft size={14} aria-hidden /> {t('Weekly plan')}
          </Link>
        }
        title={what || t('Cardio')}
        overline={formatLongDay(item.day)}
        actions={start && <StartButton request={start} />}
      />
      {facts && <p className="mb-4 text-[13.5px] text-mu">{facts}</p>}
      {request && <ReadSession {...{ request, unit }} />}
    </>
  );
}
