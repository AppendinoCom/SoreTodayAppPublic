import { describe, expect, it } from 'vitest';
import type { CatalogExercise } from '../api/types';
import { searchCatalog } from '../catalog/search';
import { testExercise } from '../catalog/testExercise';

const exercise = (id: string, name: string, source: CatalogExercise['source'] = 'library') =>
  testExercise({ id, name, primary_muscles: ['Chest'], equipment: ['barbell'], source });

describe('exercise catalog search', () => {
  const catalog = [
    exercise('lib.1', 'Barbell Bench Press'),
    exercise('lib.2', 'Bench Press Close Grip'),
    exercise('lib.3', 'Incline Dumbbell Press'),
    exercise('lib.4', 'Archived Bench Press'),
    { ...exercise('own.1', 'My Bench', 'own') },
  ];
  catalog[3]!.is_archived = true;

  it('matches every word, prefers exact and prefix matches, and hides archived exercises', () => {
    const names = searchCatalog(catalog, 'bench').map((entry) => entry.name);
    expect(names).toEqual(['Bench Press Close Grip', 'My Bench', 'Barbell Bench Press']);
    expect(names).not.toContain('Archived Bench Press');
    expect(searchCatalog(catalog, 'press bench').map((entry) => entry.name)).toContain(
      'Barbell Bench Press',
    );
  });

  it('finds an exercise by id and limits results', () => {
    expect(searchCatalog(catalog, 'lib.2').map((entry) => entry.name)).toEqual([
      'Bench Press Close Grip',
    ]);
    expect(searchCatalog(catalog, '', 2)).toHaveLength(2);
  });
});
