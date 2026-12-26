/**
 * Dart's `Random(seed)`, bit for bit: the shuffle of a Smart workout moves scores by it, so the
 * same seed has to give the web and the app the same workout. Multiply-with-carry over 2^32, as
 * the Dart VM has it (`math_patch.dart`).
 */

const MASK_64 = (1n << 64n) - 1n;
const MASK_32 = (1n << 32n) - 1n;
const MULTIPLIER = 0xffffda61n;
const ZERO_SEED = 0x5a17n;

const wrap = (value: bigint): bigint => value & MASK_64;

/** Thomas Wang's 64-bit mix, which spreads a small seed over the whole state. */
function mixed(seed: number): bigint {
  let n = wrap(BigInt(Math.trunc(seed)));
  n = wrap(wrap(~n) + (n << 21n));
  n ^= n >> 24n;
  n = wrap(n * 265n);
  n ^= n >> 14n;
  n = wrap(n * 21n);
  n ^= n >> 28n;
  n = wrap(n + (n << 31n));
  return n === 0n ? ZERO_SEED : n;
}

export class DartRandom {
  private state: bigint;

  constructor(seed: number) {
    this.state = mixed(seed);
    // The VM turns the crank four times before the first number.
    for (let i = 0; i < 4; i++) this.next();
  }

  private next(): bigint {
    this.state = wrap(MULTIPLIER * (this.state & MASK_32) + (this.state >> 32n));
    return this.state & MASK_32;
  }

  private bits(count: number): number {
    return Number(this.next() & ((1n << BigInt(count)) - 1n));
  }

  /** From 0 to 1, 1 left out. */
  nextDouble(): number {
    const high = this.bits(26);
    return (high * 2 ** 27 + this.bits(27)) / 2 ** 53;
  }
}
