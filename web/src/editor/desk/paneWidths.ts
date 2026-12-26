/** The widths of the two side panes of the editor, dragged by the lifter and kept in the browser. */
export type Pane = 'plan' | 'detail';

export const PANES: Record<Pane, { usual: number; least: number; most: number }> = {
  plan: { usual: 204, least: 168, most: 360 },
  detail: { usual: 296, least: 264, most: 480 },
};

const KEY = 'soretoday.editorPanes';

export const clampWidth = (pane: Pane, width: number): number =>
  Math.round(Math.min(PANES[pane].most, Math.max(PANES[pane].least, width)));

export function readWidths(storage: Pick<Storage, 'getItem'>): Record<Pane, number> {
  let stored: Partial<Record<Pane, unknown>> = {};
  try {
    stored = (JSON.parse(storage.getItem(KEY) ?? '{}') ?? {}) as typeof stored;
  } catch {
    // Unreadable: the usual widths.
  }
  const widthOf = (pane: Pane) =>
    typeof stored[pane] === 'number' && Number.isFinite(stored[pane])
      ? clampWidth(pane, stored[pane])
      : PANES[pane].usual;
  return { plan: widthOf('plan'), detail: widthOf('detail') };
}

export function writeWidths(storage: Pick<Storage, 'setItem'>, widths: Record<Pane, number>): void {
  try {
    storage.setItem(KEY, JSON.stringify(widths));
  } catch {
    // The widths last until the page is closed.
  }
}
