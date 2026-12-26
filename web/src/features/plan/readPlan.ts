import type { PlannedSession } from '../../api/types';
import { zoneTarget } from '../../cardio/labels';
import type { PartsRow } from '../../cardio/PartsTable';
import type { CardioRequest, CardioSession } from '../../cardio/types';
import { amountText, partLabel } from '../../live/cardio/guideText';
import type { DistanceUnit } from '../../prefs/appPrefs';
import { programPlanPath, routinePlanPath } from '../../programs/paths';
import { builtOf, formOf, sessionRequestOf, type PlanContext } from './planItem';
import { itemPagePath } from './planWeek';

/** The plan for who only reads it: a client whose coach makes it. */

type Item = Pick<PlannedSession, 'id' | 'day' | 'kind' | 'document'>;

/** Where an item is read: its routine, its program day or its cardio; null where there is no more. */
export function readPathOf(item: Item): string | null {
  if (item.kind === 'cardio') return itemPagePath(item);
  const { programId, weekNumber, dayId, routineId } = item.document.strength ?? {};
  if (item.kind !== 'strength') return null;
  if (programId && weekNumber && dayId) return programPlanPath(programId, weekNumber, dayId);
  return routineId ? routinePlanPath(routineId) : null;
}

/** The session an item starts as: the blocks it was built from, or what its activity comes to. */
export function requestOfItem(item: PlannedSession, context: PlanContext): CardioRequest | null {
  const built = builtOf(item.document);
  return built
    ? { slot: { sets: built.segments } }
    : sessionRequestOf(formOf(item, context), context);
}

/** The parts of a session, those of one kind in a block on one line: `6 × 1:00`. */
export function sessionRows(
  { parts, segments, type }: Pick<CardioSession, 'parts' | 'segments' | 'type'>,
  of: { bounds: readonly number[] | null; unit: DistanceUnit },
): PartsRow[] {
  const rows = new Map<string, { at: number; count: number }>();
  parts.forEach(({ block, kind }, at) => {
    const key = `${block}-${kind}`;
    const row = rows.get(key);
    if (row) row.count += 1;
    else rows.set(key, { at, count: 1 });
  });
  return [...rows].map(([key, { at, count }]) => {
    const { kind, seconds, zone_from: from, zone_to: to } = parts[at]!;
    const amount = amountText({ seconds, meters: segments[at]?.meters ?? null }, of.unit);
    return {
      ...{ key, kind, label: partLabel(kind, type === 'runWalk') },
      target: zoneTarget(from, to, of.bounds),
      amount: `${count > 1 ? `${count} × ` : ''}${amount}`,
    };
  });
}
