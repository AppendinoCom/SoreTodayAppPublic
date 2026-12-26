import { createContext, useContext } from 'react';
import { useDesktop } from './useDesktop';

/**
 * The element of the portal's top bar on the desktop. `PageHeader` renders into it, so every
 * page gets the same bar (title or path left, actions right) without drawing one itself.
 */
const TopBarContext = createContext<HTMLElement | null>(null);

export const TopBarProvider = TopBarContext.Provider;

/** The top bar to render into, or null below `lg` and outside the portal (public pages). */
export function useTopBarSlot(): HTMLElement | null {
  const slot = useContext(TopBarContext);
  return useDesktop() ? slot : null;
}
