import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import type { DayNote, RecentTraining } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { MarkRead, noteAuthor, readLabel } from '../../coaching/DayNoteCard';
import { useDayNotes } from '../../coaching/useDayNotes';
import { dayString, formatDay, formatNumber, formatTime, todayString } from '../../lib/format';
import type { WeightUnit } from '../../prefs/appPrefs';
import { Section } from '../../ui/Section';
import { Status } from '../../ui/Status';
import { recordKinds, recordValue } from './homeView';
import { t } from '../../text/text';

function Figure({ value, label }: { value: number; label: string }) {
  return (
    <div>
      <dd className="text-figure tabular-nums">{formatNumber(value, 0)}</dd>
      <dt className="text-xs text-mu">{label}</dt>
    </div>
  );
}

function RecentRecords({
  records,
  unit,
}: {
  records: RecentTraining['latest_records'];
  unit: WeightUnit;
}) {
  if (records.length === 0) return null;
  return (
    <Section
      title={t('Recent records')}
      actions={
        <Link to="/progress/records" className="text-[13px] text-mu hover:text-tx hover:underline">
          {t('All')}
        </Link>
      }
    >
      <ul>
        {records.map((record) => (
          <li
            key={`${record.workout_id}:${record.exercise_id}`}
            className="flex items-baseline gap-3 border-b border-line py-2 text-[13.5px]"
          >
            <span className="min-w-0 flex-1">
              <Link
                to={`/progress/exercises/${encodeURIComponent(record.exercise_id)}`}
                className="block truncate hover:underline"
              >
                {record.exercise_name ?? record.exercise_id}
              </Link>
              <span className="block truncate text-xs text-mu" title={recordKinds(record)}>
                {formatDay(dayString(new Date(record.started_at)))} · {recordKinds(record)}
              </span>
            </span>
            <span className="shrink-0 tabular-nums">{recordValue(record, unit)}</span>
          </li>
        ))}
      </ul>
    </Section>
  );
}

/** The last seven days in three numbers and the newest records, both counted by the API. */
export function RecentSections({ unit }: { unit: WeightUnit }) {
  const { api } = useAuth();
  const today = todayString();
  const recent = useQuery({
    // Under ['workouts'], so a workout logged or changed here counts at once.
    queryKey: ['workouts', 'recent-summary', today],
    queryFn: () => api.get<RecentTraining>('/v1/stats/recent', { days: 7, day: today }),
  });
  if (recent.isError)
    return (
      <Section title={t('Last 7 days')}>
        <p className="py-2.5 text-[13px] text-mu">
          {t('Could not load the numbers.')}{' '}
          <button type="button" className="link" onClick={() => void recent.refetch()}>
            {t('Try again')}
          </button>
        </p>
      </Section>
    );
  if (!recent.data) return null;
  const { workouts, work_sets: sets, records, latest_records: latest } = recent.data;
  return (
    <>
      <Section title={t('Last 7 days')}>
        <dl className="flex flex-wrap gap-x-7 gap-y-3 pt-3 [&>div]:flex [&>div]:flex-col">
          <Figure
            value={workouts}
            label={t('{count, plural, one{workout} other{workouts}}', { count: workouts })}
          />
          <Figure
            value={sets}
            label={t('{count, plural, one{working set} other{working sets}}', { count: sets })}
          />
          <Figure
            value={records}
            label={t('{count, plural, one{record} other{records}}', { count: records })}
          />
        </dl>
      </Section>
      <RecentRecords records={latest} unit={unit} />
    </>
  );
}

function CoachNote({ note, isClient }: { note: DayNote; isClient: boolean }) {
  return (
    <li className="border-b border-line py-2.5">
      <p className="whitespace-pre-line">{note.body}</p>
      <div className="mt-1.5 flex flex-wrap items-center gap-x-3 gap-y-1.5 text-xs text-mu">
        <span>
          {noteAuthor(note)} · {formatTime(note.updated_at)}
        </span>
        {!isClient && <span>{readLabel(note)}</span>}
        {isClient && note.read_at === null && <MarkRead note={note} />}
      </div>
    </li>
  );
}

/** The coach's notes for today; nothing without one. */
export function CoachNotesSection() {
  const { activeClient } = useAuth();
  const today = todayString();
  const notes = useDayNotes(today, today).data?.notes ?? [];
  if (notes.length === 0) return null;
  const isClient = activeClient === null;
  const unread = isClient && notes.some((note) => note.read_at === null);
  return (
    <Section
      title={isClient ? t('From your coach') : t("Coach's notes today")}
      actions={unread && <Status tone="ac">{t('New')}</Status>}
    >
      <ul>
        {notes.map((note) => (
          <CoachNote key={note.id} note={note} isClient={isClient} />
        ))}
      </ul>
    </Section>
  );
}
