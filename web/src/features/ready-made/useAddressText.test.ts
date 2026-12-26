import { describe, expect, it } from 'vitest';
import { arrived, fieldOf, retyped, type Typed } from './useAddressText';

const type = (text: string, value: string, before: Typed | null = null) =>
  retyped(before, value, text);

describe('a search kept in the address', () => {
  it('shows what is typed and sends it once', () => {
    const typed = type('be', '');
    expect(fieldOf(typed, '')).toEqual({ text: 'be', waiting: 'be' });
    const sent = { ...typed, sent: 'be' };
    expect(fieldOf(sent, '')).toEqual({ text: 'be', waiting: null });
    expect(fieldOf(arrived(sent, 'be'), 'be')).toEqual({ text: 'be', waiting: null });
  });

  it('keeps the space before the next word', () => {
    expect(fieldOf(type('bench ', 'bench'), 'bench')).toEqual({ text: 'bench ', waiting: null });
  });

  it('goes on while the address is still on its way', () => {
    const next = type('ben', '', { text: 'be', over: '', sent: 'be' });
    expect(fieldOf(next, '')).toEqual({ text: 'ben', waiting: 'ben' });
    expect(fieldOf(next, 'be')).toEqual({ text: 'ben', waiting: 'ben' });
  });

  it('gives way to the address when that changes from elsewhere', () => {
    const there = arrived({ text: 'be', over: '', sent: 'be' }, 'be');
    expect(fieldOf(there, '')).toEqual({ text: '', waiting: null });
    // The same word typed again after the filters were cleared goes to the address again.
    expect(fieldOf(type('be', '', there), '')).toEqual({ text: 'be', waiting: 'be' });
  });
});
