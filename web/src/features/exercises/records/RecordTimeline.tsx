import { useState, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { ExerciseThumb } from '../../../catalog/ExercisePicture';
import { useExerciseCatalog } from '../../../catalog/useExerciseCatalog';
import { formatDateTime, formatDay, formatTime } from '../../../lib/format';
import { groupsByWorkout, type RecordGroup } from '../../../stats/recordGroups';
import { recordText } from '../../../stats/recordText';
import { usePeriod, useUnits } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { dayOf } from '../../../stats/moment';
import { t } from '../../../text/text';
import { countOfRecords } from '../../../text/counts';

/** How many exercises the timeline shows at first, and more with each press. */
const STEP = 25;

/** What fell when, newest first: a day, its exercises and what each beat. */
export function RecordTimeline({
  groups,
  filters,
}: {
  groups: readonly RecordGroup[];
  filters: ReactNode;
}) {
  const [shown, setShown] = useState(STEP);
  const count = groups.reduce((sum, group) => sum + group.events.length, 0);
  return (
    <Section title={t('Timeline')} meta={countOfRecords(count)}>
      {filters}
      {groups.length === 0 && (
        <p className="border-t border-line py-3 text-sm text-mu">
          {t('No record of this kind in this period.')}
        </p>
      )}
      {groupsByWorkout(groups.slice(0, shown)).map(({ workoutId, startedAt, groups: own }) => (
        <section key={workoutId} aria-label={formatDateTime(startedAt)}>
          <h3 className="flex items-baseline justify-between gap-3 border-b border-line pb-1.5 pt-4 text-[13px] font-medium">
            <span>
              {formatDay(dayOf(startedAt))}
              <span className="font-normal text-mu"> {formatTime(startedAt)}</span>
            </span>
            <Link to={`/progress/history/${workoutId}`} className="link text-[13px] font-normal">
              {t('Open workout')}
            </Link>
          </h3>
          <ul>
            {own.map((group) => (
              <GroupRow key={group.key} group={group} />
            ))}
          </ul>
        </section>
      ))}
      {shown < groups.length && (
        <button
          type="button"
          className="btn btn-secondary mt-4"
          onClick={() => setShown((old) => old + STEP)}
        >
          {t(
            '{count, plural, one{Show {count} more exercise} other{Show {count} more exercises}}',
            { count: Math.min(STEP, groups.length - shown) },
          )}
        </button>
      )}
    </Section>
  );
}

function GroupRow({ group }: { group: RecordGroup }) {
  const units = useUnits();
  const { link } = usePeriod();
  const catalog = useExerciseCatalog();
  return (
    <li className="flex gap-3 border-b border-line py-2.5">
      <ExerciseThumb exercise={catalog.byId.get(group.exerciseId)} />
      <div className="min-w-0 flex-1 gap-x-6 lg:grid lg:grid-cols-[minmax(0,15rem)_minmax(0,1fr)]">
        <Link
          to={link(`/progress/exercises/${encodeURIComponent(group.exerciseId)}`)}
          className="block truncate text-sm font-medium hover:underline"
        >
          {group.name}
        </Link>
        <ul className="min-w-0 text-[13px] tabular-nums max-lg:mt-0.5">
          {group.events.map((event) => {
            const text = recordText(event, units);
            return (
              <li key={event.kind} className="flex flex-wrap gap-x-2">
                <span className="w-20 shrink-0 text-mu">{text.label}</span>
                <span className="font-medium">
                  {text.value}
                  {text.from && <span className="font-normal text-mu"> {text.from}</span>}
                </span>
                <span className="text-mu">{t('before {before}', { before: text.before })}</span>
              </li>
            );
          })}
        </ul>
      </div>
    </li>
  );
}
