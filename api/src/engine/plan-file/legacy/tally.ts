/** Counts values and names the most frequent one; ties go to the first seen. */
export class Tally<T> {
  private readonly counts = new Map<string, { value: T; count: number }>();

  add(value: T): void {
    const key = JSON.stringify(value);
    const seen = this.counts.get(key);
    if (seen === undefined) this.counts.set(key, { value, count: 1 });
    else seen.count += 1;
  }

  get distinct(): number {
    return this.counts.size;
  }

  get top(): T | undefined {
    let best: { value: T; count: number } | undefined;
    for (const entry of this.counts.values())
      if (best === undefined || entry.count > best.count) best = entry;
    return best?.value;
  }
}

/** Lower-case identifier made of the letters and digits of a text. */
export function slugify(text: string): string {
  const slug = text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
  return slug === '' ? 'item' : slug;
}

/** Hands out a unique slug per distinct name. */
export class SlugRegistry {
  private readonly byName = new Map<string, string>();
  private readonly taken = new Set<string>();

  /** Registers a name that already has an id. */
  seed(name: string, id: string): void {
    this.byName.set(name, id);
    this.taken.add(id);
  }

  idOf(name: string): string {
    const known = this.byName.get(name);
    if (known !== undefined) return known;
    const base = slugify(name);
    let candidate = base;
    for (let n = 2; this.taken.has(candidate); n += 1) candidate = `${base}-${n}`;
    this.taken.add(candidate);
    this.byName.set(name, candidate);
    return candidate;
  }
}
