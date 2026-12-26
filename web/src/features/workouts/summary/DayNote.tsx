import { StickyNote } from 'lucide-react';
import { t } from '../../../text/text';

/** The note written on an exercise during the workout, under what was done in it. */
export const DayNote = ({ text }: { text: string | undefined }) =>
  text === undefined ? null : (
    <p className="mt-2 flex items-start gap-1.5 text-[13px]" data-testid="day-note">
      <StickyNote size={14} className="mt-0.5 shrink-0 text-mu" aria-label={t('Note that day')} />
      <span className="whitespace-pre-line break-words">{text}</span>
    </p>
  );
