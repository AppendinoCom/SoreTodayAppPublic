import { useMemo } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useAuth } from '../auth/AuthProvider';
import type { BodyMeasurementTrend, MusclesOverTime } from '../api/types';
import { periodQuery } from '../stats/period';
import { usePeriod, useStats, useUnits } from '../stats/useStats';
import { girthsOf } from './girths';
import type { FigureView, ViewFacts } from './viewParts';
import { viewsOf } from './views';

/** The lifter's circumferences by muscle; a coach does not see a client's. */
export function useGirths() {
  const { period } = usePeriod();
  const isOwn = useAuth().activeClient === null;
  const { data } = useStats<BodyMeasurementTrend>(
    '/v1/body-measurements/trend',
    periodQuery(period),
    isOwn,
  );
  return useMemo(() => girthsOf(isOwn ? data : undefined), [isOwn, data]);
}

/** The views of the figure over the statistics of the muscles. */
export function useViews(data: ViewFacts['data']): FigureView[] {
  const girths = useGirths();
  const { weight, distance, effort } = useUnits();
  return useMemo(
    () => viewsOf({ data, girths, units: { weight, distance, effort } }),
    [data, girths, weight, distance, effort],
  );
}

/** The picked view, kept in the address so that a link opens the same picture. */
export function usePickedView(data: MusclesOverTime) {
  const [params, setParams] = useSearchParams();
  const views = useViews(data);
  const view = views.find(({ key }) => key === params.get('show')) ?? views[0];
  const pick = (key: string) =>
    setParams(
      (old) => {
        const next = new URLSearchParams(old);
        if (key === views[0]?.key) next.delete('show');
        else next.set('show', key);
        return next;
      },
      { replace: true },
    );
  return { views, view, pick };
}
