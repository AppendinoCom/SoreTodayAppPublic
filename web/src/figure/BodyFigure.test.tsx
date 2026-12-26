import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import { BodyFigure, stepMuscle } from './BodyFigure';
import { FIGURE_MUSCLES } from './outline';

const drawn = (marked?: string) =>
  renderToStaticMarkup(
    <MemoryRouter>
      <BodyFigure
        label="Muscles, Sets"
        colorOf={(muscle) => (muscle === 'Lats' ? 'teal' : 'grey')}
        tipOf={(muscle) => ({ title: muscle, rows: [] })}
        marked={marked}
      />
    </MemoryRouter>,
  );
const count = (text: string, part: string) => text.split(part).length - 1;

describe('BodyFigure', () => {
  it('draws every muscle in its colour, those of both sides twice', () => {
    const html = drawn();
    expect(count(html, 'data-mark=')).toBe(28);
    expect(count(html, 'fill:teal')).toBe(1);
    expect(html).not.toContain('figure-ring');
  });

  it('rings the muscle marked from outside wherever it shows', () => {
    expect(count(drawn('Lats'), 'figure-ring')).toBe(1);
    expect(count(drawn('Traps'), 'figure-ring')).toBe(2);
  });
});

describe('stepMuscle', () => {
  const count = FIGURE_MUSCLES.length;

  it('goes round the muscles both ways', () => {
    expect(stepMuscle('ArrowDown', null, count)).toBe(0);
    expect(stepMuscle('ArrowRight', count - 1, count)).toBe(0);
    expect(stepMuscle('ArrowUp', 0, count)).toBe(count - 1);
  });

  it('jumps to the ends and leaves other keys alone', () => {
    expect(stepMuscle('Home', 5, count)).toBe(0);
    expect(stepMuscle('End', 5, count)).toBe(count - 1);
    expect(stepMuscle('Tab', 5, count)).toBeUndefined();
  });
});
