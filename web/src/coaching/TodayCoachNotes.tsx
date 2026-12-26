import { todayString } from '../lib/format';
import { DayNoteCard } from './DayNoteCard';
import { useDayNotes } from './useDayNotes';

/** The coach's notes for today, above the rest of Today; nothing when there are none. */
export function TodayCoachNotes() {
  const today = todayString();
  const notes = useDayNotes(today, today);
  const list = notes.data?.notes ?? [];
  if (list.length === 0) return null;
  return (
    <div className="mb-4 space-y-3">
      {list.map((note) => (
        <DayNoteCard key={note.id} note={note} />
      ))}
    </div>
  );
}
