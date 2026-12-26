import { expect } from 'vitest';
import type { SyncedRows } from '../engine/backup/rows-to-backup.js';
import type { TestApi } from './http-harness.js';

export const T = (minute: number, hour = 10): string =>
  `2026-12-05T${String(hour).padStart(2, '0')}:${String(minute).padStart(2, '0')}:00.000000Z`;

export const workoutRow = (id: string, minute: number, extra: Record<string, unknown> = {}) => ({
  id,
  updated_at: T(minute),
  data: { started_at: T(minute), ...extra },
});

export const exerciseRow = (id: string, workoutId: string, minute: number, position = 0) => ({
  id,
  updated_at: T(minute),
  data: { workout_id: workoutId, position, exercise_id: 'lib.squat' },
});

export const setRow = (id: string, exerciseId: string, minute: number, index = 0) => ({
  id,
  updated_at: T(minute),
  data: {
    workout_exercise_id: exerciseId,
    type: 'working',
    set_index: index,
    weight: 100,
    reps: 5,
    logged_at: T(minute),
  },
});

export interface PushAnswer {
  applied: number;
  unchanged: number;
  rejected: { collection: string; id: string; reason: string; current: unknown }[];
  cursor: number;
}

export interface PullAnswer {
  rows: SyncedRows;
  cursor: number;
  has_more: boolean;
}

/** What one device does against the API: push rows and pull from its own cursor. */
export function device(api: TestApi, userId: string) {
  let cursor = 0;
  return {
    get cursor() {
      return cursor;
    },
    async push(rows: Record<string, unknown[]>): Promise<PushAnswer> {
      const response = await api.call(userId, 'POST', '/v1/sync/push', { rows });
      expect(response.statusCode, response.body).toBe(200);
      return response.json();
    },
    async pull(limit = 500): Promise<PullAnswer> {
      const response = await api.call(
        userId,
        'GET',
        `/v1/sync/pull?cursor=${cursor}&limit=${limit}`,
      );
      expect(response.statusCode, response.body).toBe(200);
      const page: PullAnswer = response.json();
      cursor = page.cursor;
      return page;
    },
    /** Pulls page after page until nothing is left; returns every row by collection. */
    async pullAll(limit = 500): Promise<SyncedRows> {
      const all: SyncedRows = {};
      for (;;) {
        const page = await this.pull(limit);
        for (const [collection, rows] of Object.entries(page.rows) as [keyof SyncedRows, []][]) {
          all[collection] = [...(all[collection] ?? []), ...rows];
        }
        if (!page.has_more) return all;
      }
    },
  };
}

export const ids = (rows: SyncedRows, collection: keyof SyncedRows) =>
  (rows[collection] ?? []).map((row) => `${row.id}${row.deleted ? ' (deleted)' : ''}`);
