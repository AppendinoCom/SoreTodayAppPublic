import { describe, expect, it } from 'vitest';
import type { CardioOverTime } from '../../../api/types';
import { activityColors, activitySeries, withoutZones } from './cardioSeries';

const activity = (modality: string) =>
  ({ modality, name: modality.toUpperCase() }) as CardioOverTime['modalities'][number];
const part = (modality: string, seconds: number) => ({
  modality,
  seconds,
  meters: seconds * 3,
  sessions: 1,
  zone_seconds: [0, 0, 0, 0, 0],
});

describe('activities as parts of a column', () => {
  it('keep their place in every week', () => {
    const { series, valuesOf } = activitySeries({ modalities: ['run', 'bike'].map(activity) });
    expect(series.map(({ name }) => name)).toEqual(['RUN', 'BIKE']);
    expect(valuesOf([part('bike', 60)], 'seconds')).toEqual([0, 60]);
    expect(valuesOf([part('bike', 60), part('run', 10)], 'meters')).toEqual([30, 180]);
  });

  it('keep their colour when only one is shown', () => {
    const [run, bike] = ['run', 'bike'].map(activity);
    if (!run || !bike) throw new Error('no activities');
    const all = activitySeries({ modalities: [run, bike] });
    const one = activitySeries({ modalities: [bike] }, activityColors([run, bike]));
    expect(one.series).toEqual(all.series.slice(1));
  });

  it('put the ones past the colours together', () => {
    const { series, valuesOf } = activitySeries({
      modalities: ['run', 'bike', 'row', 'swim', 'walk'].map(activity),
    });
    expect(series.map(({ name }) => name)).toEqual(['RUN', 'BIKE', 'ROW', 'Other']);
    expect(valuesOf([part('walk', 5), part('swim', 7), part('run', 1)], 'seconds')).toEqual([
      1, 0, 0, 12,
    ]);
  });
});

describe('no time in heart-rate zones', () => {
  it('says whether no heart rate was measured or only an average is known', () => {
    expect(withoutZones([{ heart_rate: null }])).toContain('No heart rate was measured');
    expect(withoutZones([{ heart_rate: null }, { heart_rate: 140 }])).toContain('only an average');
  });
});
