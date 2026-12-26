import { useSearchParams } from 'react-router-dom';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { Segmented } from '../../ui/Segmented';
import { PageHeader } from '../../ui/States';
import { DayView } from './day/DayView';
import { TrendsView } from './trends/TrendsView';
import { t } from '../../text/text';

const VIEWS = [
  { value: 'day', label: t('Day') },
  { value: 'trends', label: t('Trends') },
] as const;

type View = (typeof VIEWS)[number]['value'];

/** Which part the address asks for; without one the part the app's tab shows with that focus. */
export function viewOf(params: URLSearchParams, focus: 'workouts' | 'wellness'): View {
  const asked = params.get('view');
  if (asked === 'day' || asked === 'trends') return asked;
  if (params.has('day')) return 'day';
  return focus === 'wellness' ? 'trends' : 'day';
}

/** Wellness: a day as the phone worked it out, and the trends of up to six months. */
export function WellnessPage() {
  const { prefs } = usePreferences();
  const [params, setParams] = useSearchParams();
  const view = viewOf(params, prefs.focus);
  return (
    <>
      <PageHeader
        title={t('Wellness')}
        actions={
          <Segmented
            options={VIEWS}
            value={view}
            onChange={(next) => setParams({ view: next })}
            className="w-44 lg:w-auto"
          />
        }
      />
      {view === 'day' ? <DayView /> : <TrendsView />}
    </>
  );
}
