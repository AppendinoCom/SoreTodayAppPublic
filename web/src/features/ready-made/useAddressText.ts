import { useEffect, useState } from 'react';

/** What was typed, and the two values the address may have while that is still the last word. */
export interface Typed {
  text: string;
  /** What the address said when it was typed. */
  over: string;
  /** What was put in the address from it. */
  sent: string | null;
}

const isLastWord = (typed: Typed | null, value: string): typed is Typed =>
  typed !== null && (value === typed.over || value === typed.sent);

/** What the field shows, and what is still to go to the address (null: nothing). */
export function fieldOf(
  typed: Typed | null,
  value: string,
): { text: string; waiting: string | null } {
  if (!isLastWord(typed, value)) return { text: value, waiting: null };
  const text = typed.text.trim();
  return { text: typed.text, waiting: text === (typed.sent ?? value) ? null : text };
}

/** The next letters typed, over what the address says or is about to say. */
export const retyped = (typed: Typed | null, value: string, text: string): Typed => ({
  text,
  over: value,
  sent: isLastWord(typed, value) ? typed.sent : null,
});

/** Once the address has what was sent, what it said before is somebody else's word again. */
export const arrived = (typed: Typed, value: string): Typed =>
  typed.sent === value ? { ...typed, over: value } : typed;

const SETTLE_MS = 300;

/**
 * The text of a search kept in the address: it goes there once typing stops, and shows what the
 * address says again when that changes from elsewhere (a step back, the filters cleared).
 */
export function useAddressText(value: string, onSettled: (text: string) => void) {
  const [typed, setTyped] = useState<Typed | null>(null);
  if (typed && typed.sent === value && typed.over !== value) setTyped(arrived(typed, value));
  const { text, waiting } = fieldOf(typed, value);
  useEffect(() => {
    if (waiting === null) return;
    const timer = window.setTimeout(() => {
      setTyped((old) => old && { ...old, sent: waiting });
      onSettled(waiting);
    }, SETTLE_MS);
    return () => window.clearTimeout(timer);
  }, [waiting]);
  return { text, onText: (next: string) => setTyped(retyped(typed, value, next)) };
}
