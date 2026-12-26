import { useState } from 'react';
import { Navigate, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import type { PlannedSession, Routine } from '../../api/types';
import { fromMeters, toMeters } from '../../cardio/amounts';
import { useCardioCatalogue, useCardioSettings } from '../../cardio/useCardio';
import { useClientPlace } from '../../coaching/clientPlace';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { newId } from '../../editor/model';
import { todayString } from '../../lib/format';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { ErrorState, PageLoader } from '../../ui/States';
import { PlanItemEditor } from './PlanItemEditor';
import { PlanItemRead } from './PlanItemRead';
import { formOf, type PlanContext } from './planItem';
import { formOfLink } from './planWeek';
import { readPathOf } from './readPlan';
import { useRoutines, useWeekSessions } from './usePlanItem';
import { t } from '../../text/text';

const DAY = /^\d{4}-\d{2}-\d{2}$/;
const NO_ROUTINES: Routine[] = [];
const NO_SESSIONS: PlannedSession[] = [];

/** Everything the editor reads before it opens. */
function usePlanItemData(id: string | undefined, day: string) {
  const { prefs } = usePreferences();
  const unit = prefs.distanceUnit;
  const catalogue = useCardioCatalogue();
  const settings = useCardioSettings();
  const routines = useRoutines();
  const week = useWeekSessions(day);
  const queries = [catalogue, routines, week];
  const existing = week.data?.sessions.find((item) => item.id === id);
  const context: PlanContext | null = catalogue.data
    ? {
        catalogue: catalogue.data,
        routines: routines.data?.routines ?? NO_ROUTINES,
        fromKm: (km) => fromMeters(km * 1000, unit),
        toKm: (distance) => Math.round(toMeters(distance, unit)) / 1000,
      }
    : null;
  return {
    context,
    unit,
    existing,
    settings: settings.data,
    sessions: week.data?.sessions ?? NO_SESSIONS,
    pending: queries.some((query) => query.isPending) || settings.isPending,
    failed: queries.find((query) => query.isError),
  };
}

/** An item for who has a coach: its cardio here, its routine or program day where it is read. */
function ReadItem({
  item,
  ...props
}: Omit<Parameters<typeof PlanItemRead>[0], 'item'> & { item: PlannedSession | undefined }) {
  if (item?.kind === 'cardio') return <PlanItemRead {...{ item, ...props }} />;
  return <Navigate to={(item && readPathOf(item)) ?? '/workouts/plan'} replace />;
}

/** Where the plan is looked at: in the lifter's week, or on the page of the coach's client. */
function usePlanHome(day: string) {
  const place = useClientPlace();
  return { path: place ? `${place.path}?day=${day}` : '/workouts/plan' };
}

/** Planning an activity, or changing one of the plan; who has a coach reads it instead. */
export function PlanItemPage() {
  const { id } = useParams();
  const [query] = useSearchParams();
  const navigate = useNavigate();
  const managed = useManagedByCoach();
  const [fresh] = useState(newId);
  const asked = query.get('day') ?? '';
  const day = DAY.test(asked) ? asked : todayString();
  const home = usePlanHome(day);
  const { context, existing, pending, failed, ...data } = usePlanItemData(id, day);
  if (failed) return <ErrorState error={failed.error} onRetry={() => void failed.refetch()} />;
  if (pending || !context || managed.loading) return <PageLoader label={t('Loading the plan…')} />;
  if (managed.managed)
    return <ReadItem {...{ item: existing, coach: managed.coach, context, ...data }} />;
  if (id && !existing) return <Navigate to={home.path} replace />;
  const form = existing ? formOf(existing, context) : formOfLink(query, day, context.catalogue);
  return (
    <PlanItemEditor
      key={existing?.id ?? fresh}
      {...data}
      context={context}
      first={form}
      existing={existing ?? null}
      onClose={() => navigate(home.path, { state: { day } })}
    />
  );
}
