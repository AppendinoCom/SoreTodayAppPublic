import type { Units } from '../../../stats/words';
import { SHARE_FORMATS, type ShareCard, type ShareFormat, type ShareRow } from './shareCard';
import { SHARE_COLORS, type ShareColor, type ShareTheme } from './shareColors';
import { bestText, dayLine, factsOf, moreText, rowText } from './shareText';
import { locale } from '../../../text/text';

/**
 * Draws a finished workout as an image, laid out as the app's `WorkoutShareCard`: 360 wide in the
 * app's measures, whatever the size it comes out in.
 */

const WIDTH = 360;
const FONT = "'Geist Variable', system-ui, sans-serif";

export interface SharedWorkout {
  card: ShareCard;
  title: string;
  startedAt: string;
  seconds: number | null;
  nameOf: (exerciseId: string) => string;
  units: Units;
}

interface TextStyle {
  size: number;
  weight: 400 | 500 | 600;
  color: ShareColor;
  spacing?: number;
  align?: 'left' | 'right' | 'center';
  /** No wider than this: cut with an ellipsis, or drawn smaller. */
  max?: number;
  fit?: 'cut' | 'shrink';
}

const EYEBROW = { size: 11, weight: 600, spacing: 0.66 } as const;
const TITLE = { size: 24, weight: 600, spacing: -0.48, color: 'tx' } as const;

/** The trophy of lucide-react, on a square of 24. */
const TROPHY = [
  'M10 14.66V17a1 1 0 0 1-1 1 2 2 0 0 0-2 2v2',
  'M14 14.66V17a1 1 0 0 0 1 1 2 2 0 0 1 2 2v2',
  'M17.916 10H19.5A2.5 2.5 0 0 0 22 7.5V5a1 1 0 0 0-1-1h-3',
  'M4 22h16',
  'M6 9a6 6 0 0 0 12 0V3a1 1 0 0 0-1-1H7a1 1 0 0 0-1 1z',
  'M6.084 10H4.5A2.5 2.5 0 0 1 2 7.5V5a1 1 0 0 1 1-1h3',
];

class Painter {
  constructor(
    private readonly context: CanvasRenderingContext2D,
    private readonly theme: ShareTheme,
  ) {}

  private color(name: ShareColor): string {
    return SHARE_COLORS[this.theme][name];
  }

  ground(height: number): void {
    const { context } = this;
    const fill = context.createLinearGradient(0, 0, 0, height);
    fill.addColorStop(0, this.color('bgTop'));
    fill.addColorStop(1, this.color('bgBottom'));
    context.fillStyle = fill;
    context.fillRect(0, 0, WIDTH, height);
  }

  private measured(text: string, { size, weight, spacing = 0 }: TextStyle): number {
    this.context.font = `${weight} ${size}px ${FONT}`;
    this.context.letterSpacing = `${spacing}px`;
    return this.context.measureText(text).width;
  }

  /** The words with their middle at `y`; answers how wide they came out. */
  text(words: string, x: number, y: number, style: TextStyle): number {
    const { max = Infinity, fit = 'cut', align = 'left', color } = style;
    let shown = words;
    let width = this.measured(shown, style);
    let { size } = style;
    if (width > max && fit === 'shrink') {
      size *= max / width;
      width = this.measured(shown, { ...style, size });
    }
    while (width > max && shown.length > 1) {
      shown = `${shown.replace(/…$/, '').slice(0, -1).trimEnd()}…`;
      width = this.measured(shown, { ...style, size });
    }
    const { context } = this;
    context.fillStyle = this.color(color);
    context.textAlign = align;
    context.textBaseline = 'middle';
    context.fillText(shown, x, y);
    return width;
  }

  panel(x: number, y: number, width: number, height: number, radius: number): void {
    const { context } = this;
    context.beginPath();
    context.roundRect(x, y, width, height, radius);
    context.fillStyle = this.color('card');
    context.fill();
    context.lineWidth = 1;
    context.strokeStyle = this.color('bd');
    context.stroke();
  }

  line(x: number, y: number, width: number): void {
    this.context.fillStyle = this.color('divider');
    this.context.fillRect(x, y, width, 1);
  }

  trophy(x: number, y: number, size: number): void {
    const { context } = this;
    context.save();
    context.translate(x, y - size / 2);
    context.scale(size / 24, size / 24);
    context.lineWidth = 2;
    context.lineCap = 'round';
    context.lineJoin = 'round';
    context.strokeStyle = this.color('am');
    for (const path of TROPHY) context.stroke(new Path2D(path));
    context.restore();
  }
}

function heading(painter: Painter, top: number, pad: number, shared: SharedWorkout): number {
  const { title, startedAt, card, units } = shared;
  const max = WIDTH - 2 * pad;
  painter.text('SORE TODAY', pad, top + 7, { ...EYEBROW, color: 'acd' });
  painter.text(title, pad, top + 34, { ...TITLE, max });
  const line = dayLine(startedAt, card.bodyWeight, units);
  painter.text(line, pad, top + 61, { size: 13, weight: 400, color: 'mu', max });
  return top + 70;
}

const TILE = { height: 52, gap: 8, radius: 16, pad: 10 };

function facts(painter: Painter, top: number, pad: number, shared: SharedWorkout): number {
  const { card, seconds, units } = shared;
  const all = factsOf(card, seconds, units);
  const width = (WIDTH - 2 * pad - TILE.gap * (all.length - 1)) / all.length;
  all.forEach(({ label, value }, at) => {
    const x = pad + at * (width + TILE.gap);
    const inside = { max: width - 2 * TILE.pad, fit: 'shrink' } as const;
    painter.panel(x, top, width, TILE.height, TILE.radius);
    painter.text(value, x + TILE.pad, top + 20, {
      ...{ size: 16, weight: 600, color: 'tx' },
      ...inside,
    });
    painter.text(label.toLocaleUpperCase(locale()), x + TILE.pad, top + 38, {
      ...{ ...EYEBROW, size: 9, spacing: 0.54, color: 'mu' },
      ...inside,
    });
  });
  return top + TILE.height;
}

const LIST = { pad: 14, edge: 6, radius: 22 };

interface RowPlace {
  y: number;
  left: number;
  right: number;
  height: number;
  /** A second line under the name. */
  isTall: boolean;
}

function exerciseRow(painter: Painter, row: ShareRow, place: RowPlace, shared: SharedWorkout) {
  const { y, left, right, height, isTall } = place;
  const middle = y + height / 2;
  const hasRecords = row.records.length > 0;
  const best = row.best === null ? '' : bestText(row.best, shared.units);
  const taken = painter.text(best, right, middle, {
    ...{ size: 14, weight: 500, color: 'tx', align: 'right', max: 170 },
  });
  const icon = hasRecords ? 16 + 6 : 0;
  if (hasRecords) painter.trophy(right - taken - icon, middle, 16);
  const max = right - left - taken - icon - 8;
  const name = shared.nameOf(row.exerciseId);
  painter.text(name, left, isTall ? middle - 8 : middle, {
    ...{ size: 15, weight: 500, color: 'tx', max },
  });
  if (isTall)
    painter.text(rowText(row), left, middle + 10, {
      ...{ size: 12, weight: 400, color: hasRecords ? 'am' : 'mu', max },
    });
}

function list(painter: Painter, top: number, bottom: number, pad: number, shared: SharedWorkout) {
  const { rows, more } = shared.card;
  const isTall = bottom - top > 200;
  const height = isTall ? 48 : 30;
  const left = pad + LIST.pad;
  const right = WIDTH - pad - LIST.pad;
  painter.panel(pad, top, WIDTH - 2 * pad, bottom - top, LIST.radius);
  rows.forEach((row, at) => {
    const y = top + LIST.edge + at * height;
    if (at > 0) painter.line(left, y, right - left);
    exerciseRow(painter, row, { y, left, right, height, isTall }, shared);
  });
  if (more === 0) return;
  const y = top + LIST.edge + rows.length * height;
  painter.line(left, y, right - left);
  painter.text(moreText(more), WIDTH / 2, y + 17, {
    ...{ size: 13, weight: 400, color: 'mu', align: 'center' },
  });
}

/** The words are measured as they are drawn, so the type has to be there first. */
export const loadShareFont = (): Promise<unknown> =>
  Promise.all([400, 500, 600].map((weight) => document.fonts.load(`${weight} 16px ${FONT}`)));

export function drawShareCard(
  canvas: HTMLCanvasElement,
  shared: SharedWorkout,
  { format, theme }: { format: ShareFormat; theme: ShareTheme },
): void {
  const { width, height } = SHARE_FORMATS[format];
  canvas.width = width;
  canvas.height = height;
  const context = canvas.getContext('2d');
  if (context === null) throw new Error('This browser cannot draw the image');
  const scale = width / WIDTH;
  context.scale(scale, scale);
  const painter = new Painter(context, theme);
  const bottom = height / scale;
  const isStory = format === 'story';
  const pad = isStory ? 26 : 22;
  painter.ground(bottom);
  const headed = heading(painter, isStory ? pad + 8 : pad, pad, shared);
  const told = facts(painter, headed + (isStory ? 22 : 14), pad, shared);
  const foot = isStory ? pad + 24 : pad;
  list(painter, told + (isStory ? 18 : 12), bottom - foot, pad, shared);
  if (isStory)
    painter.text('SORE TODAY', WIDTH / 2, bottom - pad - 7, {
      ...{ ...EYEBROW, color: 'mu', align: 'center' },
    });
}
