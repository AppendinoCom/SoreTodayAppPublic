import { useQueryClient, type QueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useAuth } from '../auth/AuthProvider';
import { slotWithSession } from '../cardio/blocks';
import { SessionBuilder } from '../cardio/SessionBuilder';
import type { CardioRequest, CardioSession } from '../cardio/types';
import { sessionQuery, useSessionDraft } from '../cardio/useCardio';
import { jsonEqual } from '../lib/json';
import type { Loose, SlotDocument } from './model';
import type { SlotChange } from './slotPatches';
import { requestOf, setsOf } from './slotRequest';

/** Whether `sets` are what the API made of `request`, so the builder already shows them. */
function isAnswerTo(client: QueryClient, request: CardioRequest, sets: Loose): boolean {
  const answer = client.getQueryData<CardioSession>(sessionQuery(null, request).queryKey);
  return answer !== undefined && jsonEqual(answer.sets, sets);
}

/** The session of a slot: read from its sets, and written back once the API has worked it out. */
function useSlotSession(slot: SlotDocument, onBuilt: (change: Promise<SlotChange>) => void) {
  const { api } = useAuth();
  const client = useQueryClient();
  const sets = setsOf(slot);
  const draft = useSessionDraft(requestOf(slot), (request) =>
    onBuilt(
      client
        .fetchQuery(sessionQuery(api, request))
        .then((session) => (entry: SlotDocument) => slotWithSession(entry, session)),
    ),
  );
  const [seen, setSeen] = useState(sets);
  if (!jsonEqual(seen, sets)) {
    setSeen(sets);
    // Another week, Undo or a change made elsewhere; what was built here is shown as it is.
    if (!isAnswerTo(client, draft.request, sets)) draft.start(requestOf(slot));
  }
  return draft;
}

/** What a cardio exercise prescribes, built from blocks as in the weekly plan. */
export function SlotSession({
  slot,
  onBuilt,
}: {
  slot: SlotDocument;
  onBuilt: (change: Promise<SlotChange>) => void;
}) {
  return <SessionBuilder draft={useSlotSession(slot, onBuilt)} />;
}
