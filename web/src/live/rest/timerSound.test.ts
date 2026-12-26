import { describe, expect, it } from 'vitest';
import { beepHere } from './timerSound';

describe('the sound of the timers in this browser', () => {
  it("is the phone's until it is switched here", () => {
    expect(beepHere(null, 'last5')).toBe('last5');
    expect(beepHere(null, 'off')).toBe('off');
  });

  it('is quiet here whatever the phone does', () => {
    expect(beepHere('off', 'last10')).toBe('off');
  });

  it('sounds here though the phone is quiet: once, at the end', () => {
    expect(beepHere('on', 'off')).toBe('end');
    expect(beepHere('on', 'last5')).toBe('last5');
  });
});
