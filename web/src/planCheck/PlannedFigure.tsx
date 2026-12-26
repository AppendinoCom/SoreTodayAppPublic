import type { PlanCheck, PlanCheckWeek } from '../api/types';
import { BodyFigure } from '../figure/BodyFigure';
import { formatNumber } from '../lib/format';
import { muscleName } from '../stats/words';
import type { TipText } from '../ui/charts/ChartParts';
import { SectionCard } from '../ui/States';
import { t } from '../text/text';

/** Sets a week at which a muscle takes the full colour, as in the app. */
const FULL_COLOUR = 20;
/** The box beside the pointer names the exercises that give the most. */
const NAMED = 4;

/** The body, each muscle the deeper the more sets the week gives it. */
export function PlannedFigure({ week, check }: { week: PlanCheckWeek; check: PlanCheck }) {
  const byName = new Map(week.muscles.map((entry) => [entry.muscle, entry]));
  const colorOf = (muscle: string): string => {
    const sets = byName.get(muscle)?.sets ?? 0;
    if (sets <= 0) return 'var(--figure-body)';
    const share = 25 + 75 * Math.min(1, sets / FULL_COLOUR);
    return `color-mix(in srgb, var(--ac) ${Math.round(share)}%, var(--figure-body))`;
  };
  const tipOf = (muscle: string): TipText => {
    const entry = byName.get(muscle);
    const causes = entry?.causes.slice(0, NAMED) ?? [];
    return {
      title: muscleName(muscle),
      rows: [
        { name: t('Sets a week'), color: 'var(--ac)', value: formatNumber(entry?.sets ?? 0) },
        ...causes.map(({ exercise_id: id, sets }) => ({
          name: check.exercise_names[id] ?? '',
          color: '',
          value: formatNumber(sets),
        })),
      ],
    };
  };
  return (
    <SectionCard title={t('Sets on the body')}>
      <BodyFigure
        label={t('Sets a week on the body')}
        colorOf={colorOf}
        tipOf={tipOf}
        className="mx-auto max-w-[280px]"
      />
      <p className="mt-2 text-xs text-mu">
        {t('Full colour from {sets} sets a week.', { sets: FULL_COLOUR })}
      </p>
    </SectionCard>
  );
}
