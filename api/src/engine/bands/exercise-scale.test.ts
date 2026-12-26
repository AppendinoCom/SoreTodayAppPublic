import { describe, expect, it } from 'vitest';
import { exerciseScale } from './exercise-scale.js';

const pins = (...labels: string[]) => ({ values: labels.map((label) => ({ label })) });
const plan = (slot: object) => ({ slots: [{ id: 's', exercise: 'fly', ...slot }] });
const fly = { name: 'Band Fly', equipment: ['band'] };
const press = { name: 'Machine Press', equipment: ['machine'] };
const labels = (...from: Parameters<typeof exerciseScale>) =>
  exerciseScale(...from)?.values.map((value) => value.label) ?? null;

describe('the list an exercise is logged on', () => {
  it('is that of the first plan that picks its load', () => {
    const typed = plan({ input: 'numeric' });
    const empty = plan({ input: 'choice', choices: pins() });
    const first = plan({ input: 'choice', choices: pins('A', 'B') });
    const later = plan({ input: 'choice', choices: pins('C') });
    expect(labels('fly', press, [null, typed, empty, first, later], null)).toEqual(['A', 'B']);
    expect(labels('row', press, [first], null)).toBeNull();
  });

  it('is the bands of the gym where the plan stands for them', () => {
    const choices = { ...pins('Yellow'), source: 'gymBands', band: 'resistance' };
    const weights = { bands: [{ color: '#D94141', name: 'Strong', minKg: 10, maxKg: 20 }] };
    expect(labels('fly', press, [plan({ input: 'choice', choices })], weights)).toEqual(['Strong']);
  });

  it('is the band ladder for an exercise whose load is a band, and none for others', () => {
    expect(labels('fly', fly, [], null)?.[0]).toBe('Yellow');
    const assisted = { name: 'Assisted Pull-Up', equipment: ['band', 'pull-up-bar'] };
    expect(labels('fly', assisted, [], null)?.[0]).toBe('No band');
    expect(labels('fly', press, [], null)).toBeNull();
    expect(labels('fly', undefined, [], null)).toBeNull();
  });
});
