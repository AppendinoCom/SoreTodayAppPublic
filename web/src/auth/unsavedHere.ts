import { DRAFT_KEY } from '../lib/draftStore';
import { readList } from '../lib/json';
import { CHANGES, LIVE_PREFIX, TYPED } from '../live/outbox/typedSets';
import { t } from '../text/text';

/** What only this browser has, and signing out would throw away or leave behind. */
export interface UnsavedHere {
  programs: number;
  routines: number;
  /** A page open now has changes of its own. */
  hasOpenPage: boolean;
  /** Numbers typed into the sets of a workout and not ticked. */
  hasTypedSets: boolean;
  /** Changes of a workout the server does not have yet. They stay here for the next sign-in. */
  waiting: number;
}

type Store = Pick<Storage, 'getItem' | 'key' | 'length'>;

export function unsavedHere(storage: Store, userId: string, hasOpenPage: boolean): UnsavedHere {
  const keys = Array.from({ length: storage.length }, (_, at) => storage.key(at) ?? '');
  const drafts = (kind: string) => keys.filter((key) => DRAFT_KEY.exec(key)?.[1] === kind).length;
  const live = keys.filter((key) => key.startsWith(`${LIVE_PREFIX}${userId}.`));
  return {
    ...{ programs: drafts('program'), routines: drafts('routine'), hasOpenPage },
    hasTypedSets: live.some((key) => key.endsWith(TYPED)),
    waiting: live
      .filter((key) => key.endsWith(CHANGES))
      .reduce((sum, key) => sum + readList(storage.getItem(key)).length, 0),
  };
}

/** The drafts that would be lost; null without any. */
function draftsLine({ programs, routines }: UnsavedHere): string | null {
  if (programs > 0 && routines > 0)
    return t(
      'Unsaved changes of {programs, plural, one{{programs} program} other{{programs} programs}} and {routines, plural, one{{routines} routine} other{{routines} routines}}',
      { programs, routines },
    );
  if (programs > 0)
    return t(
      'Unsaved changes of {programs, plural, one{{programs} program} other{{programs} programs}}',
      { programs },
    );
  if (routines === 0) return null;
  return t(
    'Unsaved changes of {routines, plural, one{{routines} routine} other{{routines} routines}}',
    { routines },
  );
}

/** What signing out loses, a line each; empty when nothing would be. */
export function lostLines(unsaved: UnsavedHere): string[] {
  const drafts = draftsLine(unsaved);
  return [
    ...(drafts === null ? [] : [drafts]),
    // An open editor keeps its draft, which is counted above.
    ...(unsaved.hasOpenPage && drafts === null
      ? [t('What you changed on this page and did not save')]
      : []),
    ...(unsaved.hasTypedSets ? [t('Numbers typed into your workout and not ticked')] : []),
  ];
}

/** What waits here for the server; null when it has it all. */
export const waitingLine = ({ waiting }: UnsavedHere): string | null =>
  waiting === 0
    ? null
    : t(
        '{waiting, plural, one{{waiting} change of your workout has not reached the server yet. Sign in here again to send it.} other{{waiting} changes of your workout have not reached the server yet. Sign in here again to send them.}}',
        { waiting },
      );
