import { QueryClient } from '@tanstack/react-query';
import { describe, expect, it, vi } from 'vitest';
import { ApiProblem, type ApiClient } from '../api/client';
import type { LiveWorkout } from '../api/types';
import { LiveStores } from './liveStores';
import { memoryStorage, workout } from './testWorkout';

function storesWith(answer: () => Promise<LiveWorkout>, storage = memoryStorage()) {
  const request = vi.fn(answer);
  const stores = new LiveStores({
    ...{ owner: 'ann', storage, queryClient: new QueryClient(), onRefused: vi.fn() },
    ...{ onGone: vi.fn(), api: { request } as unknown as ApiClient },
  });
  return { stores, request, storage };
}

describe('the copy of the workout for a reload without the server', () => {
  it('is the last answer of the server, read back after the reload', async () => {
    const { stores, storage } = storesWith(() => Promise.resolve(workout([], { name: 'Pull' })));
    expect(stores.copyOf('w1')).toBeUndefined();
    await stores.read('w1');
    const later = storesWith(() => Promise.reject(new TypeError('Failed to fetch')), storage);
    await expect(later.stores.read('w1')).rejects.toThrow();
    expect(later.stores.copyOf('w1')?.name).toBe('Pull');
    expect(later.stores.copyOf('w2')).toBeUndefined();
  });

  it('follows the answers to what was logged', () => {
    const { stores } = storesWith(() => Promise.reject(new Error()));
    stores.show(workout([], { done_sets: 3 }));
    expect(stores.copyOf('w1')?.done_sets).toBe(3);
  });

  it('is forgotten with a workout that ended or was deleted', async () => {
    const { stores } = storesWith(() =>
      Promise.reject(new ApiProblem('Not found', 404, 'not_found')),
    );
    stores.show(workout([]));
    stores.show(workout([], { completed_at: '2026-12-22T10:00:00.000Z' }));
    expect(stores.copyOf('w1')).toBeUndefined();
    stores.show(workout([]));
    stores.drop('w1');
    expect(stores.copyOf('w1')).toBeUndefined();
    stores.show(workout([]));
    await expect(stores.read('w1')).rejects.toThrow();
    expect(stores.copyOf('w1')).toBeUndefined();
  });
});
