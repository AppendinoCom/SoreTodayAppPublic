/**
 * The web's brand tokens are the app's (docs/DESIGN_STANDARDS.md §1). The app is the source:
 * `AppPalette.light` / `.dark` in app/lib/app/theme/palette.dart and `AppRadii`, `AppShadows`,
 * `AppText` in app/lib/app/theme.dart. This test reads that Dart source and fails when
 * src/styles.css says anything else, in light and in dark, so a token changed on one side only
 * cannot reach a commit (`scripts/verify.sh` runs it with the web tests).
 */
import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { DESKTOP_QUERY } from '../ui/useDesktop';

const read = (path: string) => readFileSync(new URL(path, import.meta.url), 'utf8');
const palette = read('../../../app/lib/app/theme/palette.dart');
const theme = read('../../../app/lib/app/theme.dart');
const css = [
  '../styles.css',
  '../styles/base.css',
  '../styles/components.css',
  '../styles/desktop.css',
]
  .map(read)
  .join('\n');

const kebab = (name: string) => name.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`);

/** Dart `0xAARRGGBB` as CSS `#rrggbb` (opaque) or `#rrggbbaa`. */
function cssColor(argb: string): string {
  const hex = argb.toLowerCase();
  const alpha = hex.slice(0, 2);
  return `#${hex.slice(2)}${alpha === 'ff' ? '' : alpha}`;
}

/** The text between `start` and the first `end` after it. */
function block(source: string, start: string, end: string): string {
  const from = source.indexOf(start);
  if (from < 0) throw new Error(`"${start}" not found`);
  return source.slice(from, source.indexOf(end, from));
}

function dartPalette(name: 'light' | 'dark'): Map<string, string> {
  const body = block(palette, `static const ${name} = AppPalette(`, ');\n');
  return new Map(
    [...body.matchAll(/(\w+): Color\(0x([0-9A-Fa-f]{8})\)/g)].map((m) => [m[1]!, cssColor(m[2]!)]),
  );
}

function cssVars(selector: string): Map<string, string> {
  const body = block(css, `${selector} {`, '}');
  return new Map(
    [...body.matchAll(/--([\w-]+):\s*([^;]+);/g)].map((m) => [m[1]!, m[2]!.trim().toLowerCase()]),
  );
}

const themeVars = cssVars('@theme inline');
const px = (n: number) => (n === 0 ? '0' : `${n}px`);

describe('colours', () => {
  for (const [name, selector] of [
    ['light', ':root'],
    ['dark', "[data-theme='dark']"],
  ] as const) {
    it(`match AppPalette.${name}`, () => {
      const app = dartPalette(name);
      const web = cssVars(selector);
      expect(app.size).toBeGreaterThan(30);
      for (const [token, value] of app) {
        expect(web.get(kebab(token)), `--${kebab(token)} (${name})`).toBe(value);
        // Tailwind utilities (`bg-card`, `text-mu`, …) read the same variable.
        const utility = token === 'inputBg' ? 'color-input' : `color-${kebab(token)}`;
        expect(themeVars.get(utility), `--${utility} in @theme`).toBe(`var(--${kebab(token)})`);
      }
    });
  }
});

describe('card shadow', () => {
  it('matches AppShadows.light, and dark has none', () => {
    const body = block(theme, 'static const light = AppShadows._([', ']);');
    const shadows = [
      ...body.matchAll(
        /Color\(0x([0-9A-Fa-f]{8})\), blurRadius: ([\d.]+), offset: Offset\(([\d.-]+), ([\d.-]+)\)/g,
      ),
    ].map((m) => `${px(+m[3]!)} ${px(+m[4]!)} ${px(+m[2]!)} ${cssColor(m[1]!)}`);
    expect(shadows).toHaveLength(2);
    expect(cssVars(':root').get('shadow-card')).toBe(shadows.join(', '));
    expect(cssVars("[data-theme='dark']").get('shadow-card')).toBe('none');
  });
});

describe('glass', () => {
  // app/lib/app/theme/glass.dart: the fill is the card colour a little see-through, the floating
  // shadow is black, 28 blur, 10 down.
  const glass = read('../../../app/lib/app/theme/glass.dart');
  const hex = (alpha: number) =>
    Math.round(alpha * 255)
      .toString(16)
      .padStart(2, '0');

  it('fills with the card colour at the blurred alpha', () => {
    const [, dark, light] = glass.match(/GlassLevel\.blurred => isDark \? ([\d.]+) : ([\d.]+)/)!;
    expect(cssVars(':root').get('glass-fill')).toBe(
      `${dartPalette('light').get('card')}${hex(+light!)}`,
    );
    expect(cssVars("[data-theme='dark']").get('glass-fill')).toBe(
      `${dartPalette('dark').get('card')}${hex(+dark!)}`,
    );
    expect(css).toContain(`blur(${glass.match(/static const double blur = ([\d.]+);/)![1]}px)`);
  });

  it('casts the floating shadow', () => {
    const body = block(glass, 'static List<BoxShadow> shadowOf', '];');
    const [, dark, light] = body.match(/alpha: isDark \? ([\d.]+) : ([\d.]+)/)!;
    const blur = body.match(/blurRadius: ([\d.]+)/)![1]!;
    const [, x, y] = body.match(/Offset\(([\d.-]+), ([\d.-]+)\)/)!;
    const shadow = (alpha: string) => `${px(+x!)} ${px(+y!)} ${px(+blur)} #000000${hex(+alpha)}`;
    expect(cssVars(':root').get('shadow-float')).toBe(shadow(light!));
    expect(cssVars("[data-theme='dark']").get('shadow-float')).toBe(shadow(dark!));
  });
});

describe('radii', () => {
  it('match AppRadii', () => {
    const body = block(theme, 'abstract final class AppRadii {', '}');
    const radii = [...body.matchAll(/static const double (\w+) = ([\d.]+);/g)];
    expect(radii.length).toBeGreaterThan(5);
    for (const [, name, value] of radii) {
      expect(themeVars.get(`radius-${kebab(name!)}`), `--radius-${kebab(name!)}`).toBe(
        `${value}px`,
      );
    }
  });
});

describe('type scale', () => {
  it('matches AppText: size, weight, line height, letter spacing', () => {
    const body = block(theme, 'abstract final class AppText {', '\n}\n');
    const styles = [
      ...body.matchAll(
        /static final (\w+) = _s\(\s*([\d.]+),\s*FontWeight\.w(\d+)((?:,\s*\w+: [^,)]+)*),?\s*\);/g,
      ),
    ];
    expect(styles.length).toBeGreaterThan(10);
    for (const [, name, size, weight, rest] of styles) {
      const token = `text-${kebab(name!)}`;
      const named = (key: string) => rest!.match(new RegExp(`${key}: ([-\\d.]+)`))?.[1];
      expect(themeVars.get(token), `--${token}`).toBe(`${size}px`);
      expect(themeVars.get(`${token}--font-weight`), `--${token}--font-weight`).toBe(weight);
      expect(themeVars.get(`${token}--line-height`), `--${token}--line-height`).toBe(
        named('height'),
      );
      const em = named('em');
      expect(themeVars.get(`${token}--letter-spacing`), `--${token}--letter-spacing`).toBe(
        em === undefined ? undefined : `${em}em`,
      );
    }
  });

  it('has the app fonts', () => {
    expect(themeVars.get('font-sans')).toContain('geist');
    expect(themeVars.get('font-mono')).toContain('geist mono');
  });
});

/** Every block of declarations for `selector`, in order. */
function allBlocks(selector: string): string[] {
  const blocks: string[] = [];
  for (let from = css.indexOf(`${selector} {`); from >= 0;) {
    blocks.push(css.slice(from, css.indexOf('}', from)));
    from = css.indexOf(`${selector} {`, from + 1);
  }
  return blocks;
}

describe('desktop tokens (DESIGN_STANDARDS.md §3)', () => {
  const DESKTOP = ['page', 'side', 'raised', 'hover', 'line', 'line-strong'];
  const desktopBlock = (selector: string) => {
    const blocks = allBlocks(selector);
    expect(blocks.length).toBeGreaterThan(1);
    return new Map(
      [...blocks.at(-1)!.matchAll(/--([\w-]+):\s*([^;]+);/g)].map((m) => [m[1]!, m[2]!.trim()]),
    );
  };

  it('has every desktop colour in light and dark, and as a utility', () => {
    for (const selector of [':root', "[data-theme='dark']"]) {
      const block = desktopBlock(selector);
      expect([...block.keys()].sort()).toEqual([...DESKTOP].sort());
      for (const value of block.values()) expect(value).toMatch(/^#[0-9a-f]{6}$/);
    }
    for (const token of DESKTOP) expect(themeVars.get(`color-${token}`)).toBe(`var(--${token})`);
  });

  it('does not redefine a token mirrored from the app', () => {
    const mirrored = new Set([...dartPalette('light').keys()].map(kebab));
    for (const selector of [':root', "[data-theme='dark']"]) {
      for (const token of desktopBlock(selector).keys()) expect(mirrored.has(token)).toBe(false);
    }
  });

  it('keeps the control and type sizes of the design', () => {
    expect(themeVars.get('radius-control')).toBe('8px');
    expect(themeVars.get('text-page-title')).toBe('18px');
    expect(themeVars.get('text-page-title--font-weight')).toBe('600');
    expect(themeVars.get('text-section-title')).toBe('13px');
    expect(themeVars.get('text-th')).toBe('12px');
  });

  it('begins at one width in the styles and in the code', () => {
    const lg = themeVars.get('breakpoint-lg');
    expect(DESKTOP_QUERY).toBe(`(min-width: ${lg})`);
    const queries = [...css.matchAll(/@media \(min-width: ([\d.]+rem)\)/g)].map((m) => m[1]);
    expect(queries.length).toBeGreaterThan(1);
    expect(new Set(queries)).toEqual(new Set([lg]));
  });

  it('lays the page flat after the phone gradient, so the later rule wins', () => {
    const order = [...read('../styles.css').matchAll(/@import '\.\/styles\/(\w+)\.css'/g)];
    expect(order.map((m) => m[1])).toEqual([
      'base',
      'components',
      'desktop',
      'charts',
      'figure',
      'live',
    ]);
    expect(read('../styles/base.css')).toContain('linear-gradient');
    expect(read('../styles/desktop.css')).toContain('background: var(--page)');
  });

  it('gives a section of a page no frame, fill or shadow', () => {
    const desktop = css.slice(css.indexOf('@media (min-width: 53.75rem)'));
    const card = desktop.slice(desktop.indexOf('.card {'), desktop.indexOf('.card-rows'));
    for (const rule of ['background: none', 'border: 0', 'box-shadow: none'])
      expect(card).toContain(rule);
  });
});
