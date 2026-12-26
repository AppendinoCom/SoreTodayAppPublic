import { StickyNote } from 'lucide-react';
import { useState } from 'react';
import { NoteDialog } from '../../../notes/NoteDialog';
import { useLivePage } from '../livePageContext';
import { t } from '../../../text/text';

/** What the routine says about the day, and the lifter's own note on the workout. */
export function WorkoutNotes() {
  const { workout, training } = useLivePage();
  const [writing, setWriting] = useState(false);
  const { note, plan_note: planned } = workout;
  return (
    <div className="pb-1 text-[13px]">
      {planned !== null && (
        <p className="max-w-3xl whitespace-pre-line pb-1" data-testid="plan-note">
          <span className="text-mu">{t('Routine note ·')} </span>
          {planned}
        </p>
      )}
      <button
        type="button"
        className="flex min-h-9 w-full max-w-3xl items-start gap-2 py-2 text-left hover:text-tx"
        data-testid="workout-note"
        onClick={() => setWriting(true)}
      >
        <StickyNote size={15} className="mt-0.5 shrink-0 text-mu" aria-hidden />
        <span className={note === null ? 'text-mu' : 'whitespace-pre-line break-words'}>
          {note ?? t('Add a note on this workout')}
        </span>
      </button>
      {writing && (
        <NoteDialog
          title={t('Workout note')}
          hint={t('How it went, what to change next time')}
          initial={note ?? ''}
          blank
          onSave={(text) => {
            training.noteWorkout(text);
            setWriting(false);
          }}
          onClose={() => setWriting(false)}
        />
      )}
    </div>
  );
}
