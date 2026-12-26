import { describe, expect, it } from 'vitest';
import { memoryStorage } from '../live/testWorkout';
import { dropCopies, keptKey, readCopy, writeCopy } from './keptCopy';

describe('copies kept in the browser', () => {
  it('come back as they were, for their own account only', () => {
    const storage = memoryStorage();
    writeCopy(storage, keptKey('ann', 'workout'), { id: 'w1' });
    expect(readCopy(storage, keptKey('ann', 'workout'))).toEqual({ id: 'w1' });
    expect(readCopy(storage, keptKey('bob', 'workout'))).toBeNull();
  });

  it('are gone after signing out, and nothing else with them', () => {
    const storage = memoryStorage();
    storage.setItem('soretoday.theme', 'dark');
    for (const what of ['workout', 'settings']) writeCopy(storage, keptKey('ann', what), {});
    dropCopies(storage);
    expect(storage.length).toBe(1);
    expect(storage.getItem('soretoday.theme')).toBe('dark');
  });

  it('are read as missing when broken', () => {
    const storage = memoryStorage();
    storage.setItem('k', '{"id":');
    expect(readCopy(storage, 'k')).toBeNull();
  });
});
