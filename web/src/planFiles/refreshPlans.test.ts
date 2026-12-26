import { QueryClient } from '@tanstack/react-query';
import { describe, expect, it } from 'vitest';
import { refreshPlans } from './refreshPlans';

describe('after a plan came in', () => {
  it('its own exercises are read again too, so a routine never shows an id for a name', async () => {
    const client = new QueryClient();
    const keys = [['exercise-catalog'], ['routines'], ['routine-folders'], ['programs']];
    for (const key of [...keys, ['settings']]) client.setQueryData(key, {});
    await refreshPlans(client);
    const isStale = (key: string[]) => client.getQueryState(key)?.isInvalidated;
    expect(keys.map(isStale)).toEqual([true, true, true, true]);
    expect(isStale(['settings'])).toBe(false);
  });
});
