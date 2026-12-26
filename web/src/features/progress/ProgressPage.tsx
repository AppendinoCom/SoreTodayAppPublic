import type { ReactNode } from 'react';
import { useSearchParams } from 'react-router-dom';
import { PageHeader } from '../../ui/States';
import { Segmented } from '../../ui/Segmented';
import { ProgressOverview } from './ProgressOverview';
import { WorkoutHistory } from './WorkoutHistory';
import { t } from '../../text/text';

type View = 'overview' | 'history' | 'exercises';

const VIEWS = [
  { value: 'overview', label: t('Overview') },
  { value: 'history', label: t('History') },
  { value: 'exercises', label: t('Exercises') },
] as const;

/** The side panel lists the views as pages of their own. */
const DESKTOP_TITLE: Record<View, string> = {
  overview: t('Progress'),
  history: t('History'),
  exercises: t('Exercises'),
};

const viewOf = (value: string | null): View =>
  value === 'history' || value === 'exercises' ? value : 'overview';

/** `exercises`: the Exercises view, which the exercises feature owns. */
export function ProgressPage({ exercises }: { exercises: ReactNode }) {
  const [params, setParams] = useSearchParams();
  const view = viewOf(params.get('view'));
  return (
    <>
      <PageHeader title={t('Progress')} desktopTitle={DESKTOP_TITLE[view]} />
      <Segmented
        options={VIEWS}
        value={view}
        onChange={(next) =>
          setParams((old) => {
            const changed = new URLSearchParams(old);
            if (next === 'overview') changed.delete('view');
            else changed.set('view', next);
            return changed;
          })
        }
        className="mb-5 max-w-md lg:hidden"
      />
      {view === 'history' && <WorkoutHistory />}
      {view === 'exercises' && exercises}
      {view === 'overview' && <ProgressOverview />}
    </>
  );
}
