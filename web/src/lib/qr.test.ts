import { describe, expect, it } from 'vitest';
import { qrOf } from './qr';

/** As the camera of a phone and macOS's own reader read it (checked 2026-12-24). */
const HELLO = [
  '#######.##.#..#######',
  '#.....#..##.#.#.....#',
  '#.###.#..####.#.###.#',
  '#.###.#.#..#..#.###.#',
  '#.###.#.#...#.#.###.#',
  '#.....#.#.##..#.....#',
  '#######.#.#.#.#######',
  '........#####........',
  '#...#.######.#####..#',
  '...###..#.###..#.####',
  '#.##..#.#.##..###..#.',
  '###..#...#...##.#....',
  '..#.###..#..###...##.',
  '........###.###..#.##',
  '#######.##..##...#.#.',
  '#.....#....##..#...#.',
  '#.###.#.#..#..###.#.#',
  '#.###.#....##....#.##',
  '#.###.#..###..####...',
  '#.....#..#...##......',
  '#######.#...#####.#.#',
];

const drawn = (text: string) =>
  qrOf(text)?.map((row) => row.map((isDark) => (isDark ? '#' : '.')).join(''));

describe('the QR code of a link', () => {
  it('is the code a reader reads', () => {
    expect(drawn('HELLO')).toEqual(HELLO);
  });

  it('grows with the text, by its bytes', () => {
    expect(qrOf('x'.repeat(14))).toHaveLength(21);
    expect(qrOf('x'.repeat(15))).toHaveLength(25);
    expect(qrOf('ž'.repeat(8))).toHaveLength(25);
    expect(qrOf('x'.repeat(213))).toHaveLength(57);
  });

  it('is none for a text too long for it', () => {
    expect(qrOf('x'.repeat(214))).toBeNull();
  });
});
