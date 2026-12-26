import { Trash2 } from 'lucide-react';
import { useState } from 'react';
import type { LiveExercise, LiveSet } from '../../../api/types';
import { PART_COLOR } from '../../../cardio/labels';
import { doneSessionText } from '../../../live/cardio/doneSession';
import { partLabel, placeText } from '../../../live/cardio/guideText';
import { resultForm } from '../../../live/cardio/resultForm';
import { cn } from '../../../ui/cn';
import { useLivePage } from '../livePageContext';
import { SessionDialog } from './SessionDialog';
import { useActivity } from './useActivity';
import { t } from '../../../text/text';

type Logged = LiveSet & { logged: NonNullable<LiveSet['logged']> };

const loggedOf = ({ lines }: LiveExercise): Logged[] =>
  lines.filter((line): line is Logged => line.logged !== null);

/** What a finished part is called: its kind and its place; one added beside the plan has neither. */
function nameOf({ guide, lines }: LiveExercise, line: LiveSet) {
  const part = guide?.parts[lines.indexOf(line)];
  if (!part || line.extra) return { kind: null, label: t('Added segment'), place: '' };
  return {
    ...{ kind: part.kind, place: placeText(part) },
    label: partLabel(part.kind, guide?.run_walk === true),
  };
}

function Segment({ exercise, line }: { exercise: LiveExercise; line: Logged }) {
  const { cardio, units } = useLivePage();
  const activity = useActivity(exercise);
  const [asks, setAsks] = useState(false);
  const { kind, label, place } = nameOf(exercise, line);
  const { seconds, meters, cardio: details } = line.logged;
  const done = { seconds: seconds ?? 0, meters };
  const name = [label, place].filter(Boolean).join(', ');
  return (
    <li className="flex min-h-10 items-center gap-x-2.5 border-b border-line py-1 text-[13px]">
      <span
        aria-hidden
        className={cn('h-2 w-2 shrink-0 rounded-full', kind ? PART_COLOR[kind] : 'bg-li')}
      />
      <span className="flex min-w-0 flex-1 flex-wrap gap-x-4 tabular-nums">
        <span className="w-44">
          {label} <span className="text-mu">{place}</span>
        </span>
        <span>{doneSessionText({ ...done, details, parts: 1 }, activity, units.distance)}</span>
      </span>
      <button
        type="button"
        className="link"
        aria-label={t('Edit {name}', { name })}
        onClick={() => setAsks(true)}
      >
        {t('Edit')}
      </button>
      <button
        type="button"
        className="btn-icon text-mu hover:text-rd"
        aria-label={t('Delete {name}', { name })}
        title={t('Delete segment')}
        onClick={() => cardio.removePart(exercise, line)}
      >
        <Trash2 size={15} aria-hidden />
      </button>
      {asks && (
        <SessionDialog
          title={name}
          activity={activity}
          initial={resultForm(done, details, activity, units.distance)}
          onSave={(result) => cardio.correctPart(exercise, line, result)}
          onClose={() => setAsks(false)}
        />
      )}
    </li>
  );
}

/** The finished parts of a session, each to correct or to delete. */
export const Segments = ({ exercise }: { exercise: LiveExercise }) => (
  <ul className="mt-1 max-w-2xl border-t border-line" aria-label={t('Finished segments')}>
    {loggedOf(exercise).map((line) => (
      <Segment key={`${line.type}-${line.set_index}`} {...{ exercise, line }} />
    ))}
  </ul>
);

/** `3 segments done`, which opens them; nothing before the first one is. */
export function SegmentsToggle({
  exercise,
  shows,
  onToggle,
}: {
  exercise: LiveExercise;
  shows: boolean;
  onToggle: () => void;
}) {
  const count = loggedOf(exercise).length;
  if (count === 0) return null;
  return (
    <button
      type="button"
      className="link min-h-9 text-[13px]"
      aria-expanded={shows}
      onClick={onToggle}
    >
      {shows
        ? t('Hide segments')
        : t('{count, plural, one{{count} segment done} other{{count} segments done}}', { count })}
    </button>
  );
}
