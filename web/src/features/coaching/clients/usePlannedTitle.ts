import { useCardioCatalogue } from '../../../cardio/useCardio';
import { plannedTitle, type CalendarSession } from './calendarDay';

/** What a planned session of the client is called, as in the plan itself. */
export function usePlannedTitle(): (session: CalendarSession) => string {
  const { data: catalogue } = useCardioCatalogue();
  return (session) => plannedTitle(session, catalogue);
}
