import { activityName } from '../cardio/activityName';
import type { PlannedSessionDocument } from '../api/types';
import { OTHER_NAME, plannedActivityOf } from '../cardio/plannedActivity';
import type { CardioCatalogue } from '../cardio/types';
import { FOCUS_LABEL } from '../smart/smartPath';
import { routineText } from '../text/planTexts';
import { t } from '../text/text';

/** What names the items of the week: the routines, and the activities of the catalogue. */
export interface PlanNames {
  catalogue: CardioCatalogue | undefined;
  routineName: (id: string) => string | undefined;
}

/** What a Smart workout is for; `auto` goes without saying. */
const focusName = (focus: string | undefined): string | undefined =>
  (FOCUS_LABEL as Record<string, string>)[focus ?? ''];

/** An activity by its id: "jump-rope" as "Jump rope". */
const idWords = (id: string): string =>
  id.charAt(0).toUpperCase() + id.slice(1).replaceAll('-', ' ');

type Strength = NonNullable<PlannedSessionDocument['strength']>;

/** `Smart workout · Upper`, or the routine's name. */
function liftingName(
  { source, focus, routineId }: Strength,
  routineName: PlanNames['routineName'],
): string | undefined {
  if (source === 'smart') return [t('Smart workout'), focusName(focus)].filter(Boolean).join(' · ');
  return routineId ? routineName(routineId) : undefined;
}

/** What an item of the plan is called, on every page alike; null for one that has no name. */
export function plannedName(
  document: PlannedSessionDocument,
  { catalogue, routineName }: PlanNames,
): string | null {
  const { title, strength, activity, cardio } = document;
  const lifting = title || (strength && liftingName(strength, routineName));
  if (lifting) return routineText(lifting);
  const picked = catalogue && plannedActivityOf(document, catalogue);
  if (picked) return activityName(picked);
  if (activity?.type === 'sport' || activity?.type === 'hardDay') return OTHER_NAME[activity.type];
  return cardio?.modality ? idWords(String(cardio.modality)) : null;
}
