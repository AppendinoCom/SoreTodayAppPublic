/** The heart-rate zones, zone 1 first. */
export const ZONES = [1, 2, 3, 4, 5] as const;

/** The colour of a zone, as the app and the watch have it; they are written in charts.css only. */
export const zoneColor = (zone: number): string => `var(--chart-zone-${zone})`;
