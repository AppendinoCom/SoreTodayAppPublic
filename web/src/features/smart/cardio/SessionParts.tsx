import type { SuggestedCardio } from '../../../api/types';
import { PartsTable } from '../../../cardio/PartsTable';
import type { CardioActivity } from '../../../cardio/types';
import { useZoneBounds } from '../../../cardio/useZoneBounds';
import { targetText } from '../../../live/cardio/guideText';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { partRows } from './cardioTodayText';

/** What the session asks for, a line for each kind of part of its blocks. */
export function SessionParts({
  session,
  activity,
  unit,
}: {
  session: SuggestedCardio;
  activity: CardioActivity;
  unit: DistanceUnit;
}) {
  const bounds = useZoneBounds();
  const of = { bounds, style: activity.pace_style, unit };
  const rows = partRows(session, unit);
  return <PartsTable rows={rows.map((row) => ({ ...row, target: targetText(row.part, of) }))} />;
}
