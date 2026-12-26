import { Circle } from 'lucide-react';
import { describe, expect, it } from 'vitest';
import {
  matchRank,
  searchPalette,
  stepRow,
  type PaletteGroup,
  type PaletteItem,
} from './paletteItems';

const item = (group: PaletteGroup, label: string, keywords?: string): PaletteItem => ({
  id: `${group}:${label}`,
  group,
  label,
  keywords,
  icon: Circle,
  run: () => undefined,
});

const items = [
  item('Actions', 'New program', 'create plan'),
  item('Actions', 'Dark theme', 'appearance'),
  item('Go to', 'Programs'),
  item('Go to', 'History'),
  item('Programs', 'Min-Max 4x Program'),
  item('Exercises', 'Barbell Bench Press'),
  item('Exercises', 'Bench Dip'),
  item('Exercises', 'Incline Bench Press'),
];
const shown = (text: string) =>
  searchPalette(items, text).map((s) => [s.group, s.items.map((i) => i.label)]);

describe('command palette search', () => {
  it('lists actions and pages before anything is typed, and leaves the catalog out', () => {
    expect(shown('').map(([group]) => group)).toEqual(['Actions', 'Go to', 'Programs']);
  });

  it('puts the closest match of a group first', () => {
    expect(shown('bench')).toEqual([
      ['Exercises', ['Bench Dip', 'Barbell Bench Press', 'Incline Bench Press']],
    ]);
  });

  it('puts the group with the closest match first', () => {
    expect(shown('programs')[0]).toEqual(['Go to', ['Programs']]);
    expect(shown('program').map(([group]) => group)).toEqual(['Go to', 'Actions', 'Programs']);
  });

  it('needs every word, in any order, and reads the keywords last', () => {
    expect(shown('press incline')).toEqual([['Exercises', ['Incline Bench Press']]]);
    expect(matchRank(items[0]!, ['plan'])).toBe(4);
    expect(shown('nothing here')).toEqual([]);
  });

  it('puts what the lifter used lately first among equal matches', () => {
    const used = { ...item('Exercises', 'Incline Dumbbell Bench Press'), recent: true };
    const labels = searchPalette([...items, used], 'bench')[0]!.items.map((i) => i.label);
    expect(labels).toEqual([
      'Bench Dip',
      'Incline Dumbbell Bench Press',
      'Barbell Bench Press',
      'Incline Bench Press',
    ]);
  });

  it('shows a few items of a long group', () => {
    const many = Array.from({ length: 40 }, (_, i) => item('Exercises', `Curl ${i}`));
    expect(searchPalette(many, 'curl')[0]!.items).toHaveLength(6);
  });

  it('goes round at both ends of the list', () => {
    expect(stepRow(0, -1, 5)).toBe(4);
    expect(stepRow(4, 1, 5)).toBe(0);
    expect(stepRow(0, 1, 0)).toBe(0);
  });
});
