import { Link } from 'react-router-dom';
import type { CatalogExercise } from '../../api/types';
import { ExerciseThumb } from '../../catalog/ExercisePicture';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import {
  EXERCISE_MARKS,
  NO_MARK,
  useExerciseMarks,
  type ExerciseMark,
} from '../../prefs/exerciseMarks';
import { exercisePath } from '../../stats/opens';
import { SelectField } from '../../ui/Fields';
import { SectionCard } from '../../ui/States';
import { t } from '../../text/text';

const OPTIONS = [
  ...EXERCISE_MARKS.map(({ mark, label }) => ({ value: mark, label })),
  { value: '', label: NO_MARK },
];

export interface Marked {
  exercise: CatalogExercise;
  mark: ExerciseMark;
}

/** The marked exercises by name; one the catalogue does not hold any more is left out. */
export const markedExercises = (
  marks: ReadonlyMap<string, ExerciseMark>,
  byId: ReadonlyMap<string, CatalogExercise>,
): Marked[] =>
  [...marks]
    .flatMap(([id, mark]) => {
      const exercise = byId.get(id);
      return exercise ? [{ exercise, mark }] : [];
    })
    .sort((a, b) => a.exercise.name.localeCompare(b.exercise.name));

/** The exercises the Smart workout offers more, less or never, and the way to change each. */
export function ExercisePreferencesCard() {
  const { marks, setMark } = useExerciseMarks();
  const { byId } = useExerciseCatalog();
  const marked = markedExercises(marks, byId);
  return (
    <SectionCard title={t('Exercise preferences')}>
      {marked.length === 0 ? (
        <p className="text-sm text-mu">
          {t(
            'Mark exercises in the Smart workout or on their page: favourite, less often or never.',
          )}
        </p>
      ) : (
        <ul className="lg:-mt-3">
          {marked.map(({ exercise, mark }) => (
            <li
              key={exercise.id}
              className="flex items-center gap-3 border-b border-line py-2 last:border-b-0 lg:last:border-b"
            >
              <Link
                to={exercisePath(exercise.id)}
                className="flex min-w-0 flex-1 items-center gap-3 text-sm font-medium hover:text-acd lg:text-[13.5px]"
              >
                <ExerciseThumb exercise={exercise} />
                <span className="line-clamp-2">{exercise.name}</span>
              </Link>
              <SelectField
                label={t('How often {name} is offered', { name: exercise.name })}
                isLabelHidden
                className="w-36 shrink-0"
                options={OPTIONS}
                value={mark}
                onChange={({ target }) =>
                  void setMark(
                    exercise.id,
                    target.value === '' ? null : (target.value as ExerciseMark),
                  )
                }
              />
            </li>
          ))}
        </ul>
      )}
    </SectionCard>
  );
}
