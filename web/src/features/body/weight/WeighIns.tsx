import type { BodyWeightTrend } from '../../../api/types';
import { formatWeightOf, fromDisplayedWeight } from '../../../prefs/appPrefs';
import { shownWeight } from '../../../stats/metrics';
import { useUnits } from '../../../stats/useStats';
import { LogHistory } from '../LogHistory';
import { useBodyLog } from '../useBodyLog';
import { isWeight, weightChange } from '../weightText';
import { t } from '../../../text/text';

/** Every weigh-in of the period. */
export function WeighIns({ data }: { data: BodyWeightTrend }) {
  const unit = useUnits().weight;
  const { logWeight, removeWeight } = useBodyLog();
  return (
    <LogHistory
      title={t('Weigh-ins')}
      meta={t('{count} in this period', { count: data.points.length })}
      values={data.points.map(({ kilograms, ...point }) => ({ ...point, value: kilograms }))}
      kind={{
        name: t('Weight'),
        entry: 'weighIn',
        unit,
        show: (value) => formatWeightOf(value, unit),
        showChange: (change) => weightChange(change, unit),
        typedOf: (value) => shownWeight(value, unit),
        isValid: isWeight,
        isBusy: logWeight.isPending || removeWeight.isPending,
        onSave: (day, typed, done) =>
          logWeight.mutate(
            { day, kilograms: fromDisplayedWeight(typed, unit) },
            { onSuccess: done },
          ),
        onRemove: (id, done) => removeWeight.mutate(id, { onSettled: done }),
      }}
    />
  );
}
