/**
 * The figure of the web is the app's: this test reads the app's Dart source and fails when a
 * muscle, one of its corners or the outline of the body differs, or when the API follows another
 * set of muscles.
 */
import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
  FIGURE_HEIGHT,
  FIGURE_WIDTH,
  HEAD,
  MUSCLES,
  OUTLINE,
  type Corner,
  type MuscleShape,
} from './bodyShapes';
import { FIGURE_MUSCLES, roundedOutline } from './outline';

const read = (path: string) => readFileSync(new URL(`../../../${path}`, import.meta.url), 'utf8');
const dart = read('app/lib/features/common/recovery/body_shapes.dart');
const names = new Map(
  [...read('app/lib/domain/library/muscles.dart').matchAll(/static const (\w+) = '([^']+)';/g)].map(
    (match) => [match[1], match[2] ?? ''],
  ),
);

function block(start: string): string {
  const from = dart.indexOf(start);
  if (from < 0) throw new Error(`"${start}" not found`);
  return dart.slice(from, dart.indexOf('\n];', from));
}

const cornersOf = (source: string): Corner[] =>
  [...source.matchAll(/Offset\(([\d.]+), ([\d.]+)\)/g)].map((m) => [Number(m[1]), Number(m[2])]);

const SHAPE = /MuscleShape\(Muscle\.(\w+), \[([^\]]*)\](, isPaired: false)?\)/;
const shapeOf = (match: RegExpMatchArray): MuscleShape => ({
  muscle: names.get(match[1] ?? '') ?? '',
  isPaired: match[3] === undefined,
  corners: cornersOf(match[2] ?? ''),
});

/** The muscles drawn on both sides are constants of their own, named in the lists. */
const shared = new Map(
  [...dart.matchAll(new RegExp(`const (_\\w+) = ${SHAPE.source}`, 'g'))].map((match) => [
    match[1],
    shapeOf([match[0], match[2] ?? '', match[3] ?? '', ...(match[4] ? [match[4]] : [])]),
  ]),
);

const musclesIn = (list: string): MuscleShape[] =>
  [...block(list).matchAll(new RegExp(`${SHAPE.source}|^ {2}(_\\w+),`, 'gm'))].map((match) => {
    const known = shared.get(match[4]);
    return known ?? shapeOf(match);
  });

describe("the figure is the app's", () => {
  it('in its box, head and outline', () => {
    expect(dart).toContain(`Size(${FIGURE_WIDTH}, ${FIGURE_HEIGHT})`);
    expect(dart).toContain(`Rect.fromLTRB(${HEAD.join(', ')})`);
    const parts = block('const bodyOutline').match(/\n {2}\[[\s\S]*?\n {2}\]/g) ?? [];
    expect(OUTLINE).toEqual(parts.map(cornersOf));
  });

  it('in every muscle of the front and the back', () => {
    expect(shared.size).toBe(2);
    expect(MUSCLES.front).toEqual(musclesIn('const frontMuscles'));
    expect(MUSCLES.back).toEqual(musclesIn('const backMuscles'));
  });

  it('and shows every muscle the API follows', () => {
    const api = read('api/src/engine/stats/muscles.ts');
    const listed = [
      ...(api.match(/MUSCLE_VOCABULARY = \[([^\]]*)\]/)?.[1] ?? '').matchAll(/'([^']+)'/g),
    ];
    const regions = ['Back', 'Shoulders', 'Legs', 'Cardio', 'Full Body'];
    const followed = listed
      .map((match) => match[1] ?? '')
      .filter((name) => !regions.includes(name));
    expect(followed).toHaveLength(22);
    expect([...FIGURE_MUSCLES].sort()).toEqual(followed.sort());
  });
});

describe('roundedOutline', () => {
  it('passes every corner and leaves it towards the next', () => {
    expect(
      roundedOutline([
        [0, 0],
        [6, 0],
        [6, 6],
        [0, 6],
      ]),
    ).toBe('M0 0C1 -1 5 -1 6 0C7 1 7 5 6 6C5 7 1 7 0 6C-1 5 -1 1 0 0Z');
  });
});
