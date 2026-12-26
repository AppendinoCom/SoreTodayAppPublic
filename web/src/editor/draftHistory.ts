import { jsonEqual } from '../lib/json';

/** A state to go back (or forward) to and what the change between was, in words. */
interface Step<T> {
  value: T;
  label: string;
}

/** A draft with what was saved last, the steps back and the steps forward. */
export interface History<T> {
  draft: T | null;
  saved: T | null;
  past: Step<T>[];
  future: Step<T>[];
  /** Changes with this key in a row are one step: letters typed into one field. */
  openKey: string | null;
}

const STEPS = 60;

export const emptyHistory = <T>(): History<T> => ({
  draft: null,
  saved: null,
  past: [],
  future: [],
  openKey: null,
});

export const loaded = <T>(value: T): History<T> => ({
  ...emptyHistory<T>(),
  draft: value,
  saved: value,
});

/** The draft changed to `next`; `label` says how ("remove Barbell Curl"). */
export function edited<T>(
  history: History<T>,
  next: T,
  label: string,
  key: string | null = null,
): History<T> {
  if (history.draft === null || jsonEqual(history.draft, next)) return history;
  const joins = key !== null && key === history.openKey && history.past.length > 0;
  return {
    ...history,
    draft: next,
    past: joins
      ? history.past
      : [...history.past.slice(1 - STEPS), { value: history.draft, label }],
    future: [],
    openKey: key,
  };
}

export function undone<T>(history: History<T>): History<T> {
  const step = history.past.at(-1);
  if (step === undefined || history.draft === null) return history;
  return {
    ...history,
    draft: step.value,
    past: history.past.slice(0, -1),
    future: [...history.future, { value: history.draft, label: step.label }],
    openKey: null,
  };
}

export function redone<T>(history: History<T>): History<T> {
  const step = history.future.at(-1);
  if (step === undefined || history.draft === null) return history;
  return {
    ...history,
    draft: step.value,
    past: [...history.past, { value: history.draft, label: step.label }],
    future: history.future.slice(0, -1),
    openKey: null,
  };
}

/**
 * `sent` was stored as `stored`. What was changed while it was being saved stays in the draft and
 * unsaved; the steps back stay too, so a saved change can still be taken back.
 */
export function savedAs<T>(history: History<T>, sent: T, stored: T): History<T> {
  const untouched = jsonEqual(history.draft, sent);
  return {
    ...history,
    draft: untouched ? stored : history.draft,
    saved: stored,
    openKey: null,
  };
}

export const isDirty = <T>(history: History<T>): boolean =>
  history.draft !== null && history.saved !== null && !jsonEqual(history.draft, history.saved);
