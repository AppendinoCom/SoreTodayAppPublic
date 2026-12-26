import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import { WorkoutsLayout } from './WorkoutsLayout';

const current = (path: string) =>
  /<a[^>]*aria-current="page"[^>]*>([^<]*)</.exec(
    renderToStaticMarkup(
      <MemoryRouter initialEntries={[path]}>
        <WorkoutsLayout />
      </MemoryRouter>,
    ),
  )?.[1];

describe('the sections of Workouts on the phone', () => {
  it('mark the one the page belongs to, as the side panel does', () => {
    expect(current('/workouts/routines/r1')).toBe('Routines');
    expect(current('/workouts/plan')).toBe('Weekly plan');
    expect(current('/workouts/ready-made/min-max-5x')).toBe('Programs');
  });
});
