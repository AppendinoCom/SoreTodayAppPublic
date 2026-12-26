import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import type { WellnessDay } from '../../api/types';
import { DayDials } from '../../wellness/DayDials';
import { PendingLine } from '../../wellness/DayLines';
import { MarkersSection } from '../../wellness/MarkersSection';
import { olderDay, sharedDay } from '../../wellness/sharedDay';
import { NO_NIGHTS } from '../../wellness/trendGaps';
import { nightsOf } from '../../wellness/trendPoints';
import { ReadinessSection } from './day/ReadinessSection';
import { SleepSection } from './day/SleepSection';
import { seriesOf } from './MarkerPage';
import { hourTicks, SleepTiming } from './trends/SleepTiming';
import { viewOf } from './WellnessPage';

const text = (node: React.ReactNode) =>
  renderToStaticMarkup(<MemoryRouter>{node}</MemoryRouter>)
    .replace(/<[^>]+>/g, ' ')
    .replace(/&#x27;/g, "'")
    .replace(/\s+/g, ' ');

const shows = { scores: true, strain: true };

describe('a day of Wellness', () => {
  it('shows the numbers the phone sent', () => {
    const dials = text(<DayDials day={sharedDay} isToday shows={shows} />);
    expect(dials).toContain('54 Readiness Moderate');
    expect(dials).toContain('81 Sleep Good');
    expect(dials).toContain('57 Strain 34 points');
    expect(text(<ReadinessSection day={sharedDay} />)).toContain('62.4 – 8.0 = 54');
    const night = text(<SleepSection day={sharedDay} isToday showsScores />);
    expect(night).toContain('6 h 42 min asleep · 8 h 26 min needed');
    expect(night).toContain('Sleep needed tonight 8 h 47 min');
  });

  it('from an older app shows its scores and leaves out what it did not send', () => {
    const dials = text(<DayDials day={olderDay} isToday shows={shows} />);
    expect(dials).toContain('54 Readiness Moderate');
    expect(dials).not.toContain('Strain');
    expect(text(<ReadinessSection day={olderDay} />)).toBe('');
    expect(text(<SleepSection day={olderDay} isToday showsScores />)).toContain(
      '6 h 42 min asleep',
    );
    expect(text(<MarkersSection day={olderDay} />)).toContain('59 ms');
  });

  it('says so when an answer is not counted yet, and never fills a score in', () => {
    const unscored: WellnessDay = { ...sharedDay, values: {}, scores: null };
    expect(text(<DayDials day={unscored} isToday shows={shows} />)).toContain('– Readiness');
    expect(text(<PendingLine day={unscored} />)).toContain('Your phone works out Readiness');
    expect(text(<PendingLine day={sharedDay} />).trim()).toBe('');
  });
});

describe('the view', () => {
  it('is the one asked for, a day by its date, else that of the focus', () => {
    const at = (query: string) => new URLSearchParams(query);
    expect(viewOf(at('view=trends'), 'workouts')).toBe('trends');
    expect(viewOf(at('day=2026-12-14'), 'wellness')).toBe('day');
    expect(viewOf(at(''), 'wellness')).toBe('trends');
    expect(viewOf(at(''), 'workouts')).toBe('day');
  });
});

describe('the values of a marker', () => {
  it('leave out one carried from an earlier day and one of another kind', () => {
    const markers = (day: string, hrv: Record<string, unknown>): WellnessDay => ({
      ...sharedDay,
      day,
      scores: { ...sharedDay.scores!, markers: { hrv: { value: 50, kind: 'sdnn', ...hrv } } },
    });
    const days = [
      markers('2026-12-14', { day: '2026-12-13' }),
      markers('2026-12-13', {}),
      markers('2026-12-12', { kind: 'rmssd' }),
    ];
    expect(seriesOf(days, 'hrv', 'sdnn')).toEqual([{ day: '2026-12-13', value: 50 }]);
  });
});

describe('sleep timing', () => {
  const nights = nightsOf([sharedDay], '2026-12-01');

  it('has an axis of whole hours that holds every night', () => {
    const { low, high, values } = hourTicks(nights);
    expect(low).toBeLessThanOrEqual(-1091);
    expect(high).toBeGreaterThanOrEqual(-674);
    expect(values.every((value) => value % 60 === 0)).toBe(true);
  });

  it('says the average night against the needed one and the bank', () => {
    const said = text(
      <SleepTiming nights={nights} from="2026-12-08" days={7} bank={-153} none="" />,
    );
    expect(said).toContain('6 h 42 min asleep on average · 8 h 26 min needed');
    expect(said).toContain('Bank 2 h 33 min short');
    expect(
      text(<SleepTiming nights={[]} from="2026-12-08" days={7} bank={null} none={NO_NIGHTS} />),
    ).toContain('No nights in this range');
  });
});
