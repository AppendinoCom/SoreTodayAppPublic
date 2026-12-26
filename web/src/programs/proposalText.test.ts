import { describe, expect, it } from 'vitest';
import type { WeekPlanProposal } from '../api/types';
import { TEST_CATALOGUE } from '../cardio/testCatalogue';
import { proposalText } from './proposalText';

const TODAY = '2026-12-21';
const activity = (
  day: string,
  document: WeekPlanProposal['activity']['document'],
): WeekPlanProposal['activity'] => ({
  ...{ id: 'a', day, kind: 'cardio', sort_order: 0 },
  document,
});
const rowing = activity('2026-12-23', { activity: { type: 'sport', modality: 'rowing' } });
const offer = (patch: Partial<WeekPlanProposal>): WeekPlanProposal => ({
  ...{ day: '2026-12-22', title: 'Lower', kind: 'swap', part: 'legs' },
  ...{ with: null, fewer_sets_percent: null, activity: rowing },
  ...patch,
});
const text = (patch: Partial<WeekPlanProposal>) =>
  proposalText(offer(patch), TODAY, TEST_CATALOGUE);

describe('what an activity that matters asks of a program day', () => {
  it('trades two days of the program, or moves one to a free day', () => {
    const day = '2026-12-24';
    expect(text({ with: { day, title: 'Upper' } })).toBe(
      'Swap Tuesday Lower with Thursday Upper: keeps 48 hours before your rowing machine free.',
    );
    expect(text({ with: { day, title: null } })).toBe(
      'Move Tuesday Lower to Thursday: keeps 48 hours before your rowing machine free.',
    );
  });

  it('makes the day lighter, by what the activity needs', () => {
    expect(text({ kind: 'milder' })).toBe(
      'Lighter Tuesday Lower: one set fewer on each leg lift, each stopped a rep further from failure. Your rowing machine is on Wednesday.',
    );
    expect(text({ kind: 'milder', part: 'upper' })).toContain('each back and shoulder lift');
  });

  it('tapers before a race, called by its own name', () => {
    const race = activity('2026-12-31', { title: 'City 10K', activity: { type: 'run' } });
    expect(text({ kind: 'taper', fewer_sets_percent: 40, activity: race })).toBe(
      'Lighter Tuesday Lower before your race: 40% fewer sets, same weights. Your City 10K is in 10 days.',
    );
  });

  it('calls a ride outside just a ride', () => {
    const ride = activity('2026-12-23', { activity: { type: 'ride' } });
    expect(text({ kind: 'milder', activity: ride })).toContain('Your ride is on Wednesday.');
  });

  it('says today and tomorrow, and a sport by its kind', () => {
    const match = (day: string) => activity(day, { activity: { type: 'sport' } });
    expect(text({ kind: 'milder', activity: match(TODAY) })).toContain('Your sport is today.');
    expect(text({ kind: 'milder', activity: match('2026-12-22') })).toContain(
      'Your sport is tomorrow.',
    );
  });
});
