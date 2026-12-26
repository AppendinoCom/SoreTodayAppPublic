import { Link } from 'react-router-dom';
import type { BodyMeasurementTrend } from '../../../api/types';
import { usePeriod, useUnits } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { measureChange, measureGroups, measurePath } from '../../../stats/measures';
import { MeasureChart } from './MeasureChart';
import { t } from '../../../text/text';

/** Every measurement's own chart, so that they can be read against each other. */
export function MeasureCharts({ data }: { data: BodyMeasurementTrend }) {
  const unit = useUnits().weight;
  const { link } = usePeriod();
  return (
    <Section title={t('Side by side')} meta={t('Each on its own scale')}>
      <div className="grid gap-x-10 gap-y-8 pt-4 sm:grid-cols-2 wide:grid-cols-3 [&>*]:min-w-0">
        {measureGroups(data.series).map(({ key, title, series }) => {
          const first = series[0];
          const change = series.length === 1 ? first?.over_period : null;
          return (
            <div key={key}>
              <p className="mb-1 flex items-baseline justify-between gap-3 text-[13px]">
                {first && (
                  <Link
                    to={link(measurePath(first.kind))}
                    className="truncate font-medium hover:underline"
                  >
                    {title}
                  </Link>
                )}
                {first && change && (
                  <span className="shrink-0 tabular-nums text-mu">
                    {measureChange(first.kind, change.change, unit)}
                  </span>
                )}
              </p>
              <MeasureChart title={title} series={series} from={data.period.from} />
            </div>
          );
        })}
      </div>
    </Section>
  );
}
