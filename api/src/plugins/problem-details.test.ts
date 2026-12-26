import { describe, expect, it } from 'vitest';
import { loggableError } from './problem-details.js';

describe('an error as it is logged', () => {
  it("leaves out a database error's detail, which can quote the failing row", () => {
    const error = Object.assign(new Error('violates check constraint'), {
      code: '23514',
      detail: 'Failing row contains (2026-12-13, {"hrv": 41.5})',
    });
    const logged = loggableError(error);
    expect(logged).not.toHaveProperty('detail');
    expect(logged).toMatchObject({ message: 'violates check constraint', code: '23514' });
    expect(JSON.stringify({ ...logged })).not.toContain('41.5');
  });

  it('keeps any other error as it is', () => {
    const error = new Error('boom');
    expect(loggableError(error)).toBe(error);
  });
});
