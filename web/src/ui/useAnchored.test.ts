import { describe, expect, it } from 'vitest';
import { placeAt } from './useAnchored';

const box = (left: number, top: number, width: number, height: number) => ({
  ...{ left, top, width, height },
  right: left + width,
  bottom: top + height,
});
const phone = { innerWidth: 390, innerHeight: 844 };

describe('where a panel opens', () => {
  it('under its button, by the edge asked for', () => {
    const button = box(200, 100, 100, 40);
    const list = box(0, 0, 160, 200);
    expect(placeAt(button, list, 'end', phone)).toEqual({ left: 140, top: 144, maxHeight: 692 });
    expect(placeAt(button, list, 'start', phone).left).toBe(200);
  });

  it('inside the window', () => {
    const list = box(0, 0, 224, 200);
    expect(placeAt(box(300, 100, 80, 40), list, 'start', phone).left).toBe(158);
    expect(placeAt(box(10, 100, 40, 40), list, 'end', phone).left).toBe(8);
  });

  it('above the button only when that has more room, and never longer than the room', () => {
    const list = box(0, 0, 224, 506);
    expect(placeAt(box(200, 340, 170, 44), list, 'start', phone)).toMatchObject({
      top: 388,
      maxHeight: 448,
    });
    expect(placeAt(box(200, 700, 170, 44), list, 'start', phone)).toMatchObject({
      top: 190,
      maxHeight: 688,
    });
    expect(placeAt(box(200, 460, 170, 44), list, 'start', phone)).toMatchObject({
      top: 8,
      maxHeight: 448,
    });
  });
});
