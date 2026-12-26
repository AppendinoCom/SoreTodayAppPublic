import { describe, expect, it } from 'vitest';
import { placeTip } from './placeTip';

const view = { width: 1000, height: 600 };
const size = { width: 160, height: 80 };
const chart = { left: 200, right: 800, top: 100, bottom: 300 };

describe('placeTip', () => {
  it('sits beside the pointer, to the right and under it', () => {
    expect(placeTip({ x: 300, y: 200 }, size, chart, view)).toEqual({ left: 314, top: 214 });
  });

  it('turns to the left before the end of the chart', () => {
    expect(placeTip({ x: 700, y: 200 }, size, chart, view).left).toBe(700 - 14 - 160);
  });

  it('turns above before the end of the window', () => {
    expect(placeTip({ x: 300, y: 560 }, size, chart, view).top).toBe(560 - 14 - 80);
  });

  it('may leave a chart too narrow for it, but not the window', () => {
    const small = { left: 600, right: 688, top: 200, bottom: 224 };
    expect(placeTip({ x: 650, y: 210 }, size, small, view).left).toBe(664);
    const last = { left: 890, right: 978, top: 200, bottom: 224 };
    expect(placeTip({ x: 930, y: 210 }, size, last, view).left).toBe(930 - 14 - 160);
  });

  it('goes over a finger, and under it only at the top of the window', () => {
    expect(placeTip({ x: 300, y: 200 }, size, chart, view, true).top).toBe(200 - 14 - 80);
    expect(placeTip({ x: 300, y: 40 }, size, chart, view, true).top).toBe(54);
  });

  it('stays inside a phone where neither side has room', () => {
    const phone = { width: 360, height: 640 };
    const wide = { left: 16, right: 344, top: 100, bottom: 300 };
    const { left } = placeTip({ x: 180, y: 200 }, { width: 240, height: 80 }, wide, phone, true);
    expect(left).toBe(360 - 8 - 240);
  });
});
