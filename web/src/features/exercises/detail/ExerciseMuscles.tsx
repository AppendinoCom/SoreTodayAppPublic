import { muscleWord } from '../../../catalog/shownWords';
import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import type { CatalogExercise } from '../../../api/types';
import { ExerciseFigure, workedMuscles } from '../../../figure/ExerciseFigure';
import { useOpens } from '../../../stats/opens';
import { Section } from '../../../ui/Section';
import { t } from '../../../text/text';

/** What the exercise works, on the body and by name; each muscle leads to its own page. */
export function ExerciseMuscles({
  known,
  muscles,
}: {
  known: CatalogExercise | undefined;
  /** The main muscles as the log knows them, for an exercise the catalogue does not hold. */
  muscles: readonly string[];
}) {
  const opens = useOpens();
  const worked = useMemo(
    () => ({
      primary: known?.primary_muscles ?? muscles,
      secondary: known?.secondary_muscles ?? [],
    }),
    [known, muscles],
  );
  const { main, helpers } = workedMuscles(worked);
  if (main.length + helpers.length === 0) return null;
  const lines = [
    { label: t('Main'), names: main },
    { label: t('Helpers'), names: helpers },
  ].filter(({ names }) => names.length > 0);
  return (
    <Section title={t('Muscles')}>
      <ExerciseFigure
        worked={worked}
        opensOf={opens.muscle}
        className="mx-auto max-w-[220px] pt-4"
      />
      <dl className="mt-3 space-y-1 text-[13px]">
        {lines.map(({ label, names }) => (
          <div key={label} className="grid grid-cols-[4.5rem_minmax(0,1fr)] gap-3">
            <dt className="text-mu">{label}</dt>
            <dd className="flex flex-wrap gap-x-2.5">
              {names.map((name) => (
                <Link key={name} to={opens.muscle(name).to} className="link">
                  {muscleWord(name)}
                </Link>
              ))}
            </dd>
          </div>
        ))}
      </dl>
    </Section>
  );
}
