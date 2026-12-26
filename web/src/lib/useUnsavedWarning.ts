import { useEffect } from 'react';

const dirtyPages = new Set<symbol>();

/** Whether a page that is open now has changes that were not saved. */
export const hasUnsavedPage = (): boolean => dirtyPages.size > 0;

/** Asks the browser before closing the tab while a draft has unsaved changes. */
export function useUnsavedWarning(dirty: boolean): void {
  useEffect(() => {
    if (!dirty) return;
    const page = Symbol('page');
    const listener = (event: BeforeUnloadEvent) => event.preventDefault();
    dirtyPages.add(page);
    window.addEventListener('beforeunload', listener);
    return () => {
      dirtyPages.delete(page);
      window.removeEventListener('beforeunload', listener);
    };
  }, [dirty]);
}
