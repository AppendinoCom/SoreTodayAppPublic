import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { ZONES, zoneColor } from './zones';

const read = (path: string) => readFileSync(new URL(path, import.meta.url), 'utf8');

describe('the colours of the heart-rate zones', () => {
  it("are the app's, zone by zone", () => {
    const dart = read('../../../app/lib/domain/cardio/heart_zones.dart');
    const css = read('../styles/charts.css');
    const list = /heartZoneColors = \[([^\]]+)\]/.exec(dart)?.[1] ?? '';
    const app = [...list.matchAll(/#[\dA-F]{6}/gi)].map(([color]) => color.toLowerCase());
    const web = ZONES.map((zone) => {
      const name = /var\((--[\w-]+)\)/.exec(zoneColor(zone))![1]!;
      return new RegExp(`${name}: (#[\\da-f]{6});`).exec(css)?.[1];
    });
    expect(app).toHaveLength(5);
    expect(web).toEqual(app);
  });
});
