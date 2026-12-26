import { Link } from 'react-router-dom';
import type { ExerciseProgress } from '../../../api/types';
import { formatDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { dayOf } from '../../../stats/moment';
import { useOpens } from '../../../stats/opens';
import { useUnits } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { Swatch } from '../../../ui/Swatch';
import { t } from '../../../text/text';
import { countOfReps } from '../../../text/counts';

type Records = NonNullable<ExerciseProgress['list_records']>;

/** A value of the list, with the colour of the band beside it. */
function Value({ label, color }: { label: string; color: string | null }) {
  return (
    <span className="inline-flex min-w-0 items-center gap-2">
      {color && <Swatch color={color} className="h-2.5 w-2.5" />}
      <span className="truncate font-medium">{label}</span>
    </span>
  );
}

function RecordRow({ set, below }: { set: Records['most_reps'][number]; below?: string | null }) {
  const opens = useOpens();
  return (
    <li className="border-b border-line">
      <Link
        to={opens.workout(set.workout_id).to}
        className="flex items-baseline justify-between gap-3 py-2 text-sm hover:bg-hover"
      >
        <span className="min-w-0">
          <Value label={set.label} color={set.color} />
          <span className="block text-xs tabular-nums text-mu">
            {[below, formatDay(dayOf(set.started_at))].filter(Boolean).join(' · ')}
          </span>
        </span>
        {set.reps !== null && (
          <span className="shrink-0 font-medium tabular-nums">{countOfReps(set.reps)}</span>
        )}
      </Link>
    </li>
  );
}

/**
 * The bests of an exercise whose load is picked from a list, such as a band: the hardest value used,
 * with what it is estimated to load, and the most reps at each (the app's `ExerciseChoiceRecords`).
 */
export function ListRecords({ records }: { records: Records }) {
  const { weight: unit } = useUnits();
  const { hardest, most_reps: mostReps } = records;
  const estimate = hardest.estimated_weight;
  return (
    <>
      <Section title={t('Hardest value')} meta={t('Of the whole log')}>
        <ul data-testid="hardest-value">
          <RecordRow
            set={hardest}
            below={
              estimate === null
                ? null
                : t('≈ {weight} estimated', { weight: formatWeightOf(estimate, unit) })
            }
          />
        </ul>
      </Section>
      <Section title={t('Most reps by value')}>
        <ul>
          {mostReps.map((set) => (
            <RecordRow key={set.label} set={set} />
          ))}
        </ul>
      </Section>
    </>
  );
}
