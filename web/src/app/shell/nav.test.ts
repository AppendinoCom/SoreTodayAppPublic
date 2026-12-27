import { describe, expect, it } from 'vitest';
import type { HostedPage } from '../../hosting/hosted-web';
import { activeNavId, navGroups, type NavContext } from './nav';
import { HomeIcon } from './navIcons';

const base: NavContext = {
  tabs: ['today', 'workouts', 'progress', 'wellness', 'profile'],
  clientMode: false,
  coachMode: false,
  unread: 0,
  hosted: [],
};
const labels = (context: Partial<NavContext>) =>
  navGroups({ ...base, ...context }).map((g) => [g.label, g.items.map((i) => i.label)]);

describe('sidebar groups', () => {
  it('shows everything with both areas on', () => {
    expect(labels({})).toEqual([
      ['Train', ['Home', 'Weekly plan', 'Programs', 'Routines']],
      ['Review', ['History', 'Progress', 'Exercises', 'Body', 'Wellness']],
      ['Coach', ['Coaching', 'Shared']],
      ['Connect', ['Connect AI', 'Developer']],
    ]);
  });

  it('gives every page an icon of its own', () => {
    const icons = navGroups(base).flatMap((group) => group.items.map((item) => item.icon));
    expect(new Set(icons).size).toBe(icons.length);
  });

  it('leaves training out when the app is about wellness', () => {
    expect(labels({ tabs: ['today', 'wellness', 'profile'] })).toEqual([
      ['Train', ['Home']],
      ['Review', ['Body', 'Wellness']],
      ['Coach', ['Coaching']],
      ['Connect', ['Connect AI', 'Developer']],
    ]);
  });

  it('shows only the training of the client a coach acts for', () => {
    expect(labels({ tabs: ['today', 'workouts', 'progress'], clientMode: true })).toEqual([
      ['Train', ['Home', 'Weekly plan', 'Programs', 'Routines']],
      ['Review', ['History', 'Progress', 'Exercises']],
    ]);
  });

  it('calls the coach side Clients and counts what is unread', () => {
    const coachOf = (context: NavContext) =>
      navGroups(context).find((group) => group.label === 'Coach')!.items[0]!;
    const coach = coachOf({ ...base, coachMode: true, unread: 3 });
    expect(coach.label).toBe('Clients');
    expect(coach.count).toBe(3);
    expect(coachOf(base).count).toBeUndefined();
  });
});

describe('pages of the hosted web', () => {
  const menu = { label: 'Partner', hint: 'What it is', icon: HomeIcon, keywords: 'other words' };
  const hosted: HostedPage[] = [
    { path: '/partner', element: null, menu },
    { path: '/hidden', element: null },
  ];

  it('stand under Connect when they have an item, never for a coach acting for a client', () => {
    expect(labels({ hosted }).at(-1)).toEqual(['Connect', ['Connect AI', 'Developer', 'Partner']]);
    expect(labels({ hosted, clientMode: true }).flat(2)).not.toContain('Partner');
  });

  it('light up their item, and only theirs', () => {
    expect(activeNavId('/partner', '?status=ok', hosted)).toBe('/partner');
    expect(activeNavId('/hidden', '', hosted)).toBeNull();
    expect(activeNavId('/partner', '')).toBeNull();
  });
});

describe('active item', () => {
  it.each([
    ['/', '', 'home'],
    ['/workouts/programs/p1', '', 'programs'],
    ['/workouts/routines/new', '', 'routines'],
    ['/workouts/smart', '?focus=upper', null],
    ['/workouts/cardio', '', null],
    ['/workouts/ready-made/min-max-5x', '?week=2', 'programs'],
    ['/progress', '', 'progress'],
    ['/progress', '?view=history', 'history'],
    ['/progress', '?view=exercises', 'exercises'],
    ['/progress/history/w1', '', 'history'],
    ['/progress/records', '', 'progress'],
    ['/coaching/clients/c1', '', 'coaching'],
    ['/profile', '?section=units', 'settings'],
    ['/profile/sync', '', 'sync'],
    ['/connect', '', 'connect'],
    ['/developers', '?view=reference', 'developers'],
    ['/nowhere', '', null],
  ])('%s%s is %s', (path, search, id) => {
    expect(activeNavId(path, search)).toBe(id);
  });
});
