import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import { BarSeries, valuesFit } from './Charts';

const nights = (count: number) =>
  Array.from({ length: count }, (_, i) => ({ label: `D${i}`, value: 442 }));
const render = (count: number) =>
  renderToStaticMarkup(
    <MemoryRouter>
      <BarSeries name="Asleep" bars={nights(count)} valueFormat={() => '7 h 22 min'} />
    </MemoryRouter>,
  );

describe('values over bars', () => {
  it('fit a few long ones or many short ones', () => {
    expect(valuesFit(['1 h 20 min', '1 h 37 min', '4 h 25 min'])).toBe(true);
    expect(valuesFit(Array(8).fill('139m'))).toBe(true);
    expect(valuesFit(Array(14).fill('7 h 22 min'))).toBe(false);
  });

  it('leave the picture when they would wrap over each other, and stay readable', () => {
    expect(render(3)).not.toContain('sr-only');
    const fortnight = render(14);
    expect(fortnight.match(/sr-only/g)).toHaveLength(14);
    expect(fortnight).toContain('7 h 22 min');
  });
});
