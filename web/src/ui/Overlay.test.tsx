import type { ReactNode } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { Drawer, holdFocus, Modal } from './Overlay';

const body = { name: 'body' };
vi.mock('react-dom', () => ({
  createPortal: (children: ReactNode, target: { name: string }) => (
    <div data-into={target.name}>{children}</div>
  ),
}));

beforeEach(() => vi.stubGlobal('document', { body }));
afterEach(() => vi.unstubAllGlobals());

const close = () => undefined;

describe('a dialog', () => {
  // The editor gives everything in its page a margin; inside it the dark behind a dialog left the
  // edges of the window uncovered.
  it.each([
    ['in the middle', Modal],
    ['at the side', Drawer],
  ])('%s hangs on the body, out of the page it was opened from', (_, Dialog) => {
    const html = renderToStaticMarkup(
      <Dialog open title="Schedule" onClose={close}>
        Days
      </Dialog>,
    );
    expect(html).toMatch(/^<div data-into="body"><div class="fixed inset-0 /);
  });

  it('is not there while closed', () => {
    const html = renderToStaticMarkup(
      <Modal open={false} title="Schedule" onClose={close}>
        Days
      </Modal>,
    );
    expect(html).toBe('');
  });

  describe('holds the focus', () => {
    const node = (name: string) =>
      ({ name, isConnected: true, focus: vi.fn() }) as unknown as HTMLElement;
    const dialogWith = (inside: Element | null) => ({
      focus: vi.fn(),
      isConnected: true,
      contains: (other: Node | null) => other !== null && other === inside,
    });

    // Typed into the Notes of a live workout, the words went to the weight of the set behind.
    it('takes it from the page and gives it back', () => {
      const button = node('button');
      const dialog = dialogWith(null);
      const giveBack = holdFocus(dialog, button, button);
      expect(dialog.focus).toHaveBeenCalledOnce();
      giveBack();
      expect(button.focus).not.toHaveBeenCalled();
      dialog.isConnected = false;
      giveBack();
      expect(button.focus).toHaveBeenCalledOnce();
    });

    it('leaves it to a field of its own that has it', () => {
      const field = node('field');
      const dialog = dialogWith(field);
      holdFocus(dialog, node('button'), field);
      expect(dialog.focus).not.toHaveBeenCalled();
    });

    it('gives nothing back to what is gone', () => {
      const gone = { ...node('gone'), isConnected: false } as HTMLElement;
      holdFocus({ ...dialogWith(null), isConnected: false }, gone, gone)();
      expect(gone.focus).not.toHaveBeenCalled();
    });
  });
});
