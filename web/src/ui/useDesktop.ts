import { useSyncExternalStore } from 'react';

/** The `lg` of src/styles.css (860 px): from here up the web has its own desktop layout (DESIGN_STANDARDS.md §3). */
export const DESKTOP_QUERY = '(min-width: 53.75rem)';

/** Whether the window is what a media query says, as a hook. */
function mediaHook(text: string): () => boolean {
  const media = () =>
    typeof window !== 'undefined' && typeof window.matchMedia === 'function'
      ? window.matchMedia(text)
      : null;
  const subscribe = (onChange: () => void) => {
    const query = media();
    query?.addEventListener('change', onChange);
    return () => query?.removeEventListener('change', onChange);
  };
  return () =>
    useSyncExternalStore(
      subscribe,
      () => media()?.matches ?? false,
      () => false,
    );
}

/** True while the window is `lg` or wider. */
export const useDesktop = mediaHook(DESKTOP_QUERY);

/** True while the window is `xl` (1280 px) or wider: a top bar holds one more action there. */
export const useWideDesktop = mediaHook('(min-width: 80rem)');

/** True while the window is `wide` or more: a page has its side column beside the main one. */
export const useTwoColumns = mediaHook('(min-width: 73.75rem)');
