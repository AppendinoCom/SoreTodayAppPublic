import { useCallback, useEffect, useRef } from 'react';
import type { SlotChange } from './slotPatches';

/** Where a change goes that is known only when the API answers. */
export interface LateTarget {
  slotId: string;
}

/** Keeps the turns of the questions asked about each exercise: only the last answer counts. */
export function lastAnswers() {
  const turns = new Map<string, number>();
  return async <T>(key: string, answer: Promise<T>, use: (value: T) => void): Promise<void> => {
    const turn = (turns.get(key) ?? 0) + 1;
    turns.set(key, turn);
    try {
      const value = await answer;
      if (turns.get(key) === turn) use(value);
    } catch {
      // Whoever asked shows what went wrong; the plan stays as it was.
    }
  };
}

/**
 * Edits that wait for the API to work a session out. Each is made on the plan as it is when the
 * answer comes, wherever the lifter is by then, so nothing done meanwhile is lost.
 */
export function useLateEdits<T extends LateTarget>(edit: (target: T, change: SlotChange) => void) {
  const latest = useRef(edit);
  useEffect(() => {
    latest.current = edit;
  });
  const answers = useRef<ReturnType<typeof lastAnswers> | null>(null);
  return useCallback((target: T, change: Promise<SlotChange>) => {
    answers.current ??= lastAnswers();
    void answers.current(target.slotId, change, (made) => latest.current(target, made));
  }, []);
}
