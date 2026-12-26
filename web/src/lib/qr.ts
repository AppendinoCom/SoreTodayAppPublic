/**
 * A QR code of a short text such as a link: byte mode, error correction M, versions 1 to 10 (up to
 * 213 bytes). By ISO/IEC 18004; small enough not to need a library.
 */

/** Error correction codewords of a block, and how many blocks there are, by version from 1. */
const EC_PER_BLOCK = [10, 16, 26, 18, 24, 16, 18, 22, 22, 26];
const BLOCKS = [1, 1, 1, 2, 2, 4, 4, 4, 5, 5];
/** All codewords, data and correction, by version from 1. */
const CODEWORDS = [26, 44, 70, 100, 134, 172, 196, 242, 292, 346];
/** Centres of the alignment patterns, by version from 1. */
const ALIGNMENT = [
  [],
  [6, 18],
  [6, 22],
  [6, 26],
  [6, 30],
  [6, 34],
  [6, 22, 38],
  [6, 24, 42],
  [6, 26, 46],
  [6, 28, 50],
];

type Grid = boolean[][];

/** Multiplication in GF(256) with the code's polynomial. */
function times(a: number, b: number): number {
  let product = 0;
  for (let bit = 7; bit >= 0; bit--) {
    product = (product << 1) ^ ((product >>> 7) * 0x11d);
    product ^= ((b >>> bit) & 1) * a;
  }
  return product;
}

function correctionOf(data: readonly number[], degree: number): number[] {
  const divisor = Array.from({ length: degree }, (_, i) => Number(i === degree - 1));
  let root = 1;
  for (let i = 0; i < degree; i++) {
    for (let j = 0; j < degree; j++)
      divisor[j] = times(divisor[j]!, root) ^ (j + 1 < degree ? divisor[j + 1]! : 0);
    root = times(root, 2);
  }
  const rest = Array.from({ length: degree }, () => 0);
  for (const byte of data) {
    const factor = byte ^ rest.shift()!;
    rest.push(0);
    divisor.forEach((term, i) => (rest[i]! ^= times(term, factor)));
  }
  return rest;
}

const bitsOf = (value: number, length: number): number[] =>
  Array.from({ length }, (_, i) => (value >>> (length - 1 - i)) & 1);

const dataLength = (version: number): number =>
  CODEWORDS[version - 1]! - EC_PER_BLOCK[version - 1]! * BLOCKS[version - 1]!;

const countBits = (version: number): number => (version < 10 ? 8 : 16);

/** The text as the version's data codewords, padded to its length. */
function dataOf(bytes: Uint8Array, version: number): number[] {
  const room = dataLength(version) * 8;
  const bits = [...bitsOf(4, 4), ...bitsOf(bytes.length, countBits(version))];
  for (const byte of bytes) bits.push(...bitsOf(byte, 8));
  bits.push(...bitsOf(0, Math.min(4, room - bits.length)));
  while (bits.length % 8 !== 0) bits.push(0);
  const data = Array.from({ length: bits.length / 8 }, (_, i) =>
    bits.slice(i * 8, i * 8 + 8).reduce((byte, bit) => (byte << 1) | bit, 0),
  );
  for (let pad = 0xec; data.length < room / 8; pad ^= 0xec ^ 0x11) data.push(pad);
  return data;
}

/** The data in blocks with their correction, taken in turns as the code stores them. */
function codewordsOf(data: readonly number[], version: number): number[] {
  const count = BLOCKS[version - 1]!;
  const degree = EC_PER_BLOCK[version - 1]!;
  const short = Math.floor(data.length / count);
  const longer = data.length % count;
  let from = 0;
  const blocks = Array.from({ length: count }, (_, i) => {
    const part = data.slice(from, (from += short + (i >= count - longer ? 1 : 0)));
    return { part, correction: correctionOf(part, degree) };
  });
  const inTurns = (lists: number[][]) =>
    Array.from({ length: Math.max(...lists.map((list) => list.length)) }, (_, i) =>
      lists.flatMap((list) => list[i] ?? []),
    ).flat();
  return [
    ...inTurns(blocks.map(({ part }) => part)),
    ...inTurns(blocks.map(({ correction }) => correction)),
  ];
}

/** The patterns every code of the version has; `fixed` marks where no data goes. */
function patterns(version: number): { dark: Grid; fixed: Grid } {
  const size = version * 4 + 17;
  const empty = () => Array.from({ length: size }, () => Array.from({ length: size }, () => false));
  const dark = empty();
  const fixed = empty();
  const set = (x: number, y: number, isDark: boolean) => {
    if (x < 0 || y < 0 || x >= size || y >= size) return;
    dark[y]![x] = isDark;
    fixed[y]![x] = true;
  };
  const ring = (x: number, y: number, reach: number, isDark: (distance: number) => boolean) => {
    for (let dy = -reach; dy <= reach; dy++)
      for (let dx = -reach; dx <= reach; dx++)
        set(x + dx, y + dy, isDark(Math.max(Math.abs(dx), Math.abs(dy))));
  };
  for (let i = 0; i < size; i++) {
    set(6, i, i % 2 === 0);
    set(i, 6, i % 2 === 0);
  }
  const far = size - 4;
  for (const [x, y] of [
    [3, 3],
    [far, 3],
    [3, far],
  ] as const)
    ring(x, y, 4, (distance) => distance !== 2 && distance !== 4);
  const centres = ALIGNMENT[version - 1]!;
  const last = centres.at(-1);
  for (const x of centres)
    for (const y of centres)
      if (!((x === 6 && y === 6) || (x === 6 && y === last) || (x === last && y === 6)))
        ring(x, y, 2, (distance) => distance !== 1);
  drawFormat(set, size, 0);
  if (version >= 7) drawVersion(set, size, version);
  return { dark, fixed };
}

type SetModule = (x: number, y: number, isDark: boolean) => void;

/** The correction level and the mask, twice. */
function drawFormat(set: SetModule, size: number, mask: number): void {
  let rest = mask;
  for (let i = 0; i < 10; i++) rest = (rest << 1) ^ ((rest >>> 9) * 0x537);
  const bits = ((mask << 10) | rest) ^ 0x5412;
  const bit = (i: number) => ((bits >>> i) & 1) === 1;
  for (let i = 0; i < 8; i++) {
    set(8, i < 6 ? i : i + 1, bit(i));
    set(size - 1 - i, 8, bit(i));
  }
  for (let i = 8; i < 15; i++) {
    set(i === 8 ? 7 : 14 - i, 8, bit(i));
    set(8, size - 15 + i, bit(i));
  }
  set(8, size - 8, true);
}

function drawVersion(set: SetModule, size: number, version: number): void {
  let rest = version;
  for (let i = 0; i < 12; i++) rest = (rest << 1) ^ ((rest >>> 11) * 0x1f25);
  const bits = (version << 12) | rest;
  for (let i = 0; i < 18; i++) {
    const isDark = ((bits >>> i) & 1) === 1;
    const [a, b] = [size - 11 + (i % 3), Math.floor(i / 3)];
    set(a, b, isDark);
    set(b, a, isDark);
  }
}

/** Fills the free modules with the bits, two columns at a time from the right, up and down. */
function drawData(dark: Grid, fixed: Grid, codewords: readonly number[]): void {
  const size = dark.length;
  const bits = codewords.flatMap((byte) => bitsOf(byte, 8));
  let next = 0;
  for (let right = size - 1; right >= 1; right -= 2) {
    if (right === 6) right = 5;
    const isUp = ((right + 1) & 2) === 0;
    for (let step = 0; step < size; step++) {
      const y = isUp ? size - 1 - step : step;
      for (const x of [right, right - 1]) if (!fixed[y]![x]) dark[y]![x] = bits[next++] === 1;
    }
  }
}

const MASKS: readonly ((x: number, y: number) => boolean)[] = [
  (x, y) => (x + y) % 2 === 0,
  (_x, y) => y % 2 === 0,
  (x) => x % 3 === 0,
  (x, y) => (x + y) % 3 === 0,
  (x, y) => (Math.floor(x / 3) + Math.floor(y / 2)) % 2 === 0,
  (x, y) => ((x * y) % 2) + ((x * y) % 3) === 0,
  (x, y) => (((x * y) % 2) + ((x * y) % 3)) % 2 === 0,
  (x, y) => (((x + y) % 2) + ((x * y) % 3)) % 2 === 0,
];

/** How hard a code is to read: long runs, blocks, what looks like its corners, and imbalance. */
function penaltyOf(dark: Grid): number {
  const rows = dark.map((row) => row.map(Number).join(''));
  const columns = dark.map((_, x) => dark.map((row) => Number(row[x])).join(''));
  let penalty = 0;
  for (const line of [...rows, ...columns]) {
    for (const [run] of line.matchAll(/0{5,}|1{5,}/g)) penalty += run.length - 2;
    penalty += 40 * [...line.matchAll(/(?=10111010000|00001011101)/g)].length;
  }
  for (let y = 1; y < dark.length; y++)
    for (let x = 1; x < dark.length; x++) {
      const pair = rows[y]!.slice(x - 1, x + 1);
      if (pair === rows[y - 1]!.slice(x - 1, x + 1) && pair[0] === pair[1]) penalty += 3;
    }
  const share = rows.join('').replaceAll('0', '').length / dark.length ** 2;
  return penalty + 10 * Math.floor(Math.abs(share - 0.5) * 20);
}

/** The dark modules of the code, row by row; null for a text too long for one. */
export function qrOf(text: string): Grid | null {
  const bytes = new TextEncoder().encode(text);
  const versions = CODEWORDS.map((_, i) => i + 1);
  const version = versions.find(
    (each) => 4 + countBits(each) + bytes.length * 8 <= dataLength(each) * 8,
  );
  if (version === undefined) return null;
  const { dark, fixed } = patterns(version);
  drawData(dark, fixed, codewordsOf(dataOf(bytes, version), version));
  const masked = MASKS.map((isFlipped, mask) => {
    const grid = dark.map((row, y) =>
      row.map((isDark, x) => (fixed[y]![x] ? isDark : isDark !== isFlipped(x, y))),
    );
    drawFormat((x, y, isDark) => (grid[y]![x] = isDark), grid.length, mask);
    return { grid, penalty: penaltyOf(grid) };
  });
  return masked.reduce((best, each) => (each.penalty < best.penalty ? each : best)).grid;
}
