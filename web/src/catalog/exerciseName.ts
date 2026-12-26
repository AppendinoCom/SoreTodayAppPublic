import { t } from '../text/text';

/** What stands for an exercise that is in no library the lifter has, as in the app. */
export const UNKNOWN_EXERCISE = t('Unknown exercise');

/** The name of `id`; empty while the library loads, so that no row is called unknown too soon. */
export const exerciseNameIn = (
  byId: ReadonlyMap<string, { name: string }>,
  id: string | null | undefined,
  isLoading: boolean,
): string => byId.get(id ?? '')?.name ?? (isLoading ? '' : UNKNOWN_EXERCISE);
