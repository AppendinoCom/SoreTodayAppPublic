import { useEffect, useState } from 'react';
import { useLocation } from 'react-router-dom';

const kept = new Map<string, unknown>();

/**
 * State that is there again when the lifter comes back to the page with the browser's Back, and
 * starts afresh when the page is opened anew.
 */
export function useVisitState<T>(name: string, initial: T) {
  const key = `${useLocation().key} ${name}`;
  const state = useState<T>(() => (kept.has(key) ? (kept.get(key) as T) : initial));
  const [value] = state;
  useEffect(() => {
    kept.set(key, value);
  }, [key, value]);
  return state;
}
