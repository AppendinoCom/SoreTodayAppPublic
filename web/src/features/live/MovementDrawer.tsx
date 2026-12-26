import { Play } from 'lucide-react';
import type { LiveExercise } from '../../api/types';
import { ExerciseImage } from '../../catalog/ExercisePicture';
import { useMove } from '../../catalog/moves/useMove';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { detailText, setTag, targetText } from '../../live/sets/setText';
import { isWarmup, rowKey } from '../../live/types';
import { Drawer } from '../../ui/Overlay';
import { useLivePage } from './livePageContext';
import { planText } from '../../text/planTexts';
import { t } from '../../text/text';

/** What the named technique is, and what its sets ask for. */
function Technique({ exercise }: { exercise: LiveExercise }) {
  const { units } = useLivePage();
  const { technique, lines } = exercise;
  if (technique === null) return null;
  const asked = lines.filter(
    (line) => !isWarmup(line) && line.type !== 'working' && line.planned !== null,
  );
  return (
    <section className="space-y-2">
      <h3 className="text-[13px] font-semibold">{planText(technique.name)}</h3>
      {technique.description && (
        <p className="whitespace-pre-line text-sm">{planText(technique.description)}</p>
      )}
      {asked.length > 0 && (
        <ul className="divide-y divide-line border-t border-line text-[13px]">
          {asked.map((line) => (
            <li key={rowKey(exercise.key, line)} className="flex gap-3 py-2">
              <span className="w-7 shrink-0 font-semibold">{setTag(line, lines)}</span>
              <span className="tabular-nums text-mu">
                {[targetText(line, units), detailText(line)].filter(Boolean).join(' · ')}
              </span>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}

/** How the exercise is done: the movement, its video and the technique the plan asks for. */
export function MovementDrawer({
  exercise,
  onClose,
}: {
  exercise: LiveExercise;
  onClose: () => void;
}) {
  const known = useExerciseCatalog().byId.get(exercise.exercise_id);
  const isDrawn = Boolean(useMove(known));
  return (
    <Drawer open title={exercise.name ?? t('Exercise')} onClose={onClose}>
      <div className="space-y-5">
        <ExerciseImage exercise={known} />
        {/* Where the movement is not drawn, the still of the video opens it itself. */}
        {isDrawn && known?.video_url && (
          <a
            className="btn btn-secondary"
            href={known.video_url}
            target="_blank"
            rel="noreferrer noopener"
          >
            <Play size={15} aria-hidden /> {t('Video')}
          </a>
        )}
        <Technique exercise={exercise} />
      </div>
    </Drawer>
  );
}
