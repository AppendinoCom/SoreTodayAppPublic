import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import type { MuscleOverTime } from '../../../api/types';
import { MuscleFigure, StateWord } from '../../../figure/MuscleFigure';
import { useViews } from '../../../figure/useViews';
import { stateText } from '../../../figure/views';
import { useOpens } from '../../../stats/opens';
import { usePeriod } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { t } from '../../../text/text';

/**
 * Where the muscle is on the body and what every view of the figure says of it; the other muscles
 * lead to their own pages.
 */
export function MuscleStands({ data }: { data: MuscleOverTime }) {
  const { link } = usePeriod();
  const opens = useOpens();
  const { aim, period } = data;
  const views = useViews(useMemo(() => ({ aim, period, plan: null, run: null }), [aim, period]));
  const [sets] = views;
  // When it was last trained is one of the figures of the page.
  const shown = views.filter(({ key }) => key !== 'last');
  const goal = views.find(({ key }) => key === 'goal');
  if (!sets) return null;
  return (
    <Section title={t('On the body')}>
      <MuscleFigure
        muscles={[data]}
        view={sets}
        opensOf={(muscle) => (muscle === data.muscle ? undefined : opens.muscle(muscle))}
        marked={data.muscle}
        className="mx-auto max-w-[210px] pt-4"
      />
      <dl className="mt-3">
        {shown.map((view) => (
          <div
            key={view.key}
            className="flex flex-wrap items-baseline justify-between gap-x-3 border-b border-line py-2 text-sm"
          >
            <dt>
              <Link to={link(`/progress/muscles?show=${view.key}`)} className="hover:underline">
                {view.label}
              </Link>
            </dt>
            <dd>
              <StateWord color={view.stateOf(data).color}>{stateText(view, data)}</StateWord>
            </dd>
            {view.reasonOf && (
              <dd className="basis-full text-xs tabular-nums text-mu">{view.reasonOf(data)}</dd>
            )}
          </div>
        ))}
      </dl>
      {goal?.noteOf && <p className="mt-2 text-[13px] text-mu">{goal.noteOf(data)}</p>}
    </Section>
  );
}
