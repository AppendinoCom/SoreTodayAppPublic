import { describe, expect, it } from 'vitest';
import { memoryStorage } from '../testWorkout';
import { dropTypedSets, TypedSets } from './typedSets';

const KEY = 'soretoday.live.me.w1.typed';

describe('what is typed and not ticked', () => {
  it('survives a reload of the page', () => {
    const storage = memoryStorage();
    new TypedSets(storage, KEY).put('s1/bench|working|0', { load: '80' });
    expect(new TypedSets(storage, KEY).snapshot()).toEqual({
      's1/bench|working|0': { load: '80' },
    });
  });

  it('is forgotten by row, by exercise and as a whole', () => {
    const storage = memoryStorage();
    const typed = new TypedSets(storage, KEY);
    typed.put('a|working|0', { load: '80' });
    typed.put('a|working|1', { load: '80' });
    typed.put('b|working|0', { count: '8' });
    typed.put('a|working|0', null);
    expect(Object.keys(typed.snapshot())).toEqual(['a|working|1', 'b|working|0']);
    typed.forget('a');
    expect(Object.keys(typed.snapshot())).toEqual(['b|working|0']);
    typed.forget();
    expect(storage.length).toBe(0);
  });

  it('leaves this browser on signing out, the unsent changes stay', () => {
    const storage = memoryStorage();
    new TypedSets(storage, KEY).put('a|working|0', { load: '80' });
    storage.setItem('soretoday.live.me.w1.changes', '[]');
    dropTypedSets(storage);
    expect(storage.getItem(KEY)).toBeNull();
    expect(storage.length).toBe(1);
  });
});
