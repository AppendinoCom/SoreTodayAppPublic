import { describe, expect, it } from 'vitest';
import { changeText, tipSentence } from './ChartParts';

const kilograms = (value: number) => `${value.toFixed(1)} kg`;

describe('changeText', () => {
  it('says the difference in the words of the value', () => {
    expect(changeText(81.4, 81.8, kilograms)).toBe('\u22120.4 kg');
    expect(changeText(82, 81.8, kilograms)).toBe('+0.2 kg');
  });

  it('is even when the difference is too small to be written', () => {
    expect(changeText(81.41, 81.4, kilograms)).toBe('\u00b10');
  });

  it('says nothing without a value on both sides', () => {
    expect(changeText(81, null, kilograms)).toBeNull();
    expect(changeText(null, 81, kilograms)).toBeNull();
    expect(changeText(81, undefined, kilograms)).toBeNull();
  });
});

describe('tipSentence', () => {
  it('reads one series without its name and several with them', () => {
    const row = { name: 'Sets', color: 'red', value: '12 sets', change: '+2 sets' };
    expect(tipSentence({ title: 'Dec 7 – Dec 13', rows: [row] })).toBe(
      'Dec 7 – Dec 13: 12 sets (+2 sets)',
    );
    expect(
      tipSentence({
        title: 'Dec 7',
        rows: [
          { name: 'Left', color: 'red', value: '37 cm' },
          { name: 'Right', color: 'blue', value: '38 cm' },
        ],
        opens: { to: '/body', text: 'Opens the measurement' },
      }),
    ).toBe('Dec 7: Left 37 cm, Right 38 cm. Enter: Opens the measurement');
  });
});
