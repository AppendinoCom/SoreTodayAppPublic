import { describe, expect, it } from 'vitest';
import { errorMessage, withNotice, type NoticeItem } from './Notice';

describe('errorMessage', () => {
  it('says what the error says', () => {
    expect(errorMessage(new Error('The e-mail code could not be sent.'))).toBe(
      'The e-mail code could not be sent.',
    );
  });

  it('keeps a message that is already in words', () => {
    const once = errorMessage(new Error('The e-mail code could not be sent.'));
    expect(errorMessage(once)).toBe('The e-mail code could not be sent.');
  });

  it('names a server that could not be reached', () => {
    expect(errorMessage(new TypeError('Failed to fetch'))).toContain('could not be reached');
  });

  it('has words for what says nothing', () => {
    expect(errorMessage('')).toBe('Something went wrong');
    expect(errorMessage(undefined)).toBe('Something went wrong');
  });
});

describe('the notices on screen', () => {
  const failed = (id: number, message = 'It did not work'): NoticeItem => ({
    id,
    kind: 'error',
    message,
  });

  it('shows the same message once, as the newest', () => {
    const items = withNotice([failed(1), failed(2, 'Something else')], failed(3));
    expect(items.map(({ id }) => id)).toEqual([2, 3]);
  });

  it('keeps three at most', () => {
    const items = withNotice([failed(1, 'a'), failed(2, 'b'), failed(3, 'c')], failed(4, 'd'));
    expect(items.map(({ id }) => id)).toEqual([2, 3, 4]);
  });
});
