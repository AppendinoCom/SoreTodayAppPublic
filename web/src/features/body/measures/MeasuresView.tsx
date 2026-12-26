import { Ruler } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import type { BodyMeasurementTrend } from '../../../api/types';
import { periodQuery } from '../../../stats/period';
import { StatsBar } from '../../../stats/StatsBar';
import { usePeriod, useStats } from '../../../stats/useStats';
import { EmptyState, ErrorState, PageLoader } from '../../../ui/States';
import type { MeasureKind } from '../../../stats/measures';
import { LogMeasures } from './LogMeasures';
import { MeasureCharts } from './MeasureCharts';
import { MeasureDetail } from './MeasureDetail';
import { MeasureTable } from './MeasureTable';
import { t } from '../../../text/text';

/** The measurements side by side, or one of them with its history. */
export function MeasuresView({
  tabs,
  measure,
}: {
  tabs: ReactNode;
  measure: MeasureKind | undefined;
}) {
  const { period } = usePeriod();
  const query = useStats<BodyMeasurementTrend>('/v1/body-measurements/trend', periodQuery(period));
  const [isLogging, setLogging] = useState(false);
  const log = (
    <button type="button" className="btn btn-primary" onClick={() => setLogging(true)}>
      {t('Log measurements')}
    </button>
  );
  return (
    <>
      <StatsBar
        dates={query.data?.period}
        isLoading={query.isPlaceholderData}
        tabs="none"
        start={tabs}
      />
      {query.isPending ? (
        <PageLoader label={t('Loading measurements…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : query.data.series.length === 0 ? (
        <EmptyState
          icon={<Ruler />}
          title={t('No measurements yet')}
          body={t('Measure now and then to see how your body changes.')}
          action={log}
        />
      ) : measure ? (
        <MeasureDetail data={query.data} kind={measure} action={log} />
      ) : (
        <div className="space-y-8 lg:space-y-10">
          <MeasureTable data={query.data} action={log} />
          <MeasureCharts data={query.data} />
        </div>
      )}
      {isLogging && <LogMeasures first={measure} onClose={() => setLogging(false)} />}
    </>
  );
}
