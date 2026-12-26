import { QueryClient } from '@tanstack/react-query';
import { expect, it } from 'vitest';
import { gymsChanged } from './useGyms';

it('reads again what another gym changes, and leaves the rest', async () => {
  const client = new QueryClient();
  const follows = [
    ['gyms', 'now'],
    ['live-workout', 'w'],
    ['adapted-day', 2, 'd1'],
    ['plan-today', '2026-12-23'],
    ['routine', 'r1'],
    ['program', 'p'],
  ];
  const stays = [
    ['week-plan', '2026-12-21', '2026-12-23'],
    ['exercise-catalog', 'own'],
  ];
  for (const key of [...follows, ...stays]) client.setQueryData(key, {});
  await gymsChanged(client);
  const isStale = (key: (string | number)[]) => client.getQueryState(key)?.isInvalidated;
  expect(follows.map(isStale)).toEqual(follows.map(() => true));
  expect(stays.map(isStale)).toEqual(stays.map(() => false));
});
