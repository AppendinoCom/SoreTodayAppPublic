import { useState } from 'react';
import type { CardioRequest, CardioSession } from '../../cardio/types';
import { useSessionDraft } from '../../cardio/useCardio';
import { newId } from '../../editor/model';
import { todayString } from '../../lib/format';
import type { PlannedSession } from '../../api/types';
import {
  builtOf,
  isBuilt,
  isCardioPick,
  onlyMoved,
  sessionRequestOf,
  type BuiltSession,
  type PlanContext,
  type PlanForm,
} from './planItem';
import type { PlanSave } from './planSave';

const USUAL: CardioRequest = { template: 'easy', minutes: 30 };

const builtIn = ({ type, segments, seconds }: CardioSession): BuiltSession => ({
  type,
  segments,
  minutes: Math.max(1, Math.round(seconds / 60)),
});

/** The form of an item with the session built for it, and what saving it needs. */
export function usePlanForm(
  first: PlanForm,
  existing: PlannedSession | null,
  context: PlanContext,
) {
  const [form, setForm] = useState(first);
  const stored = existing && builtOf(existing.document);
  const [opened] = useState<CardioRequest>(() =>
    stored ? { slot: { sets: stored.segments } } : (sessionRequestOf(first, context) ?? USUAL),
  );
  const draft = useSessionDraft(opened);
  const change = (patch: Partial<PlanForm>) => setForm((now) => ({ ...now, ...patch }));
  const request = sessionRequestOf(form, context);
  const building = isBuilt(form);
  const rebuilt = building && (stored === null || draft.request !== opened);
  const worked = building && draft.session ? builtIn(draft.session) : null;
  return {
    form,
    change,
    draft,
    activity: isCardioPick(form.pick)
      ? context.catalogue.activities.find(({ id }) => id === form.pick)
      : undefined,
    request,
    /** The session built here as far as the API has worked it out; null without blocks. */
    built: worked,
    /** Blocks start as what the plan starts as without them. */
    setBuilt: (built: boolean) => {
      if (built) draft.start(request ?? USUAL);
      change({ built });
    },
    dirty: !onlyMoved(form, first) || form.day !== first.day || (building && rebuilt),
    ready: !building || (draft.settled && draft.session?.can_run === true),
    saved: (sessions: readonly PlannedSession[]): PlanSave => ({
      form,
      before: first,
      existing,
      // Blocks nobody touched stay as they are stored, whoever wrote them.
      built: worked && !rebuilt ? { ...worked, ...stored } : worked,
      rebuilt,
      context,
      sameDay: sessions.filter(({ day }) => day === form.day),
      today: todayString(),
      newId,
    }),
  };
}
