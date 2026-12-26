import { useEffect, useRef, useState } from 'react';
import { jsonEqual } from '../lib/json';
import { useAuth } from '../auth/AuthProvider';
import {
  draftKey,
  dropDraft,
  dropOldDrafts,
  readDraft,
  writeDraft,
  type StoredDraft,
} from '../lib/draftStore';
import type { DraftHistory } from './useDraftHistory';
import { t } from '../text/text';

const WAIT_MS = 400;

export interface KeptDraft<T> {
  /** A draft left here before, still to be taken back or thrown away. */
  offer: StoredDraft<T> | null;
  /** The saved row was changed after the offered draft was begun. */
  outdated: boolean;
  restore: () => void;
  discard: () => void;
}

/**
 * The key a draft is kept under: whose it is (a coach's own apart from each client's), of what
 * kind and which one. Null until the saved row is on the page.
 */
export function useDraftKey(kind: 'program' | 'routine', id: string, ready: boolean) {
  const { user, activeClient } = useAuth();
  if (!ready || !user) return null;
  const owner = activeClient ? `${user.id}.${activeClient.userId}` : user.id;
  return draftKey(owner, kind, id);
}

/**
 * Keeps the draft in this browser while it has unsaved changes and offers one left here before.
 * `key` is null until it is known whose draft it is; `base` is when the saved row last changed.
 */
export function useKeptDraft<T>(
  key: string | null,
  base: string | null,
  history: DraftHistory<T>,
): KeptDraft<T> {
  const { draft, saved, dirty } = history;
  const [offer, setOffer] = useState<StoredDraft<T> | null>(null);
  const waiting = useRef(false);
  const readFor = useRef<string | null>(null);
  const put = useRef<() => void>(() => undefined);

  useEffect(() => {
    if (key === null || saved === null || readFor.current === key) return;
    readFor.current = key;
    dropOldDrafts(localStorage, new Date());
    const kept = readDraft<T>(localStorage, key);
    const differs = kept !== null && !jsonEqual(kept.draft, saved);
    waiting.current = differs;
    setOffer(differs ? kept : null);
  }, [key, saved]);

  useEffect(() => {
    put.current = () => undefined;
    if (key === null || draft === null || readFor.current !== key) return;
    if (!dirty) {
      if (!waiting.current) dropDraft(localStorage, key);
      return;
    }
    put.current = () =>
      writeDraft<T>(localStorage, key, { draft, base, at: new Date().toISOString() });
    const timer = window.setTimeout(() => put.current(), WAIT_MS);
    return () => window.clearTimeout(timer);
  }, [key, base, draft, dirty]);

  useEffect(() => {
    const now = () => put.current();
    window.addEventListener('pagehide', now);
    return () => {
      window.removeEventListener('pagehide', now);
      now();
    };
  }, []);

  const settle = () => {
    waiting.current = false;
    setOffer(null);
  };
  return {
    offer,
    outdated: offer !== null && offer.base !== base,
    restore: () => {
      if (offer) history.edit(offer.draft, t('restore the unsaved changes'));
      settle();
    },
    discard: () => {
      settle();
      if (key !== null && !dirty) dropDraft(localStorage, key);
    },
  };
}
