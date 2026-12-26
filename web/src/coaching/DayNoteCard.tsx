import { Check, MessageSquareText } from 'lucide-react';
import type { DayNote } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { formatDateTime } from '../lib/format';
import { useNotice } from '../ui/Notice';
import { cn } from '../ui/cn';
import { useMarkNoteRead } from './useDayNotes';
import { t } from '../text/text';

/** Who wrote the note, as the client sees it. */
export const noteAuthor = (note: DayNote) => note.author_name ?? t('Your coach');

/** "Read 21 Dec, 09:14" for the coach, or that the client has not opened it yet. */
export const readLabel = (note: DayNote) =>
  note.read_at === null
    ? t('Not read yet')
    : t('Read {dateTime}', { dateTime: formatDateTime(note.read_at) });

export function MarkRead({ note }: { note: DayNote }) {
  const notice = useNotice();
  const mark = useMarkNoteRead();
  return (
    <button
      type="button"
      className="btn btn-secondary btn-sm"
      disabled={mark.isPending}
      onClick={() => mark.mutate(note.id, { onError: (error) => notice.error(error) })}
    >
      <Check size={14} /> {t('Mark as read')}
    </button>
  );
}

/**
 * A coach's note for a day, on Today. The client marks it read; a coach acting for the client
 * sees whether they have.
 */
export function DayNoteCard({ note, sessionTitle }: { note: DayNote; sessionTitle?: string }) {
  const { activeClient } = useAuth();
  const isClient = activeClient === null;
  return (
    <article
      className="card p-4"
      aria-label={t('Note from {author}', { author: noteAuthor(note) })}
    >
      <header className="flex items-center gap-2">
        <MessageSquareText size={18} className="shrink-0 text-acd" aria-hidden />
        <p className="eyebrow min-w-0 flex-1 truncate">
          {noteAuthor(note)}
          {sessionTitle ? ` · ${sessionTitle}` : ''}
        </p>
        {!isClient && <span className="text-xs text-mu">{readLabel(note)}</span>}
      </header>
      <p className="mt-2 whitespace-pre-line text-body-lg">{note.body}</p>
      {isClient && note.read_at === null && (
        <div className="mt-3">
          <MarkRead note={note} />
        </div>
      )}
    </article>
  );
}

/** The same note, small, in a day of the weekly plan. */
export function DayNoteLine({ note }: { note: DayNote }) {
  const unread = note.read_at === null;
  return (
    <div className="text-xs" title={`${noteAuthor(note)} · ${readLabel(note)}`}>
      <p className={cn('flex items-center gap-1.5', unread ? 'font-medium text-acd' : 'text-mu')}>
        <MessageSquareText size={13} aria-hidden /> {noteAuthor(note)}
      </p>
      <p className="mt-0.5 line-clamp-4 whitespace-pre-line text-tx">{note.body}</p>
    </div>
  );
}
