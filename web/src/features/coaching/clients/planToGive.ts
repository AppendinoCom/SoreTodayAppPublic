import type { CoachAssignResult, Program, Routine, RoutineFolder } from '../../../api/types';
import { countOfPrograms, countOfRoutines } from '../../../text/counts';
import { t } from '../../../text/text';

export type What = 'program' | 'routines' | 'folder';

/** What the coach has to give. */
export interface OwnPlans {
  programs: Program[];
  routines: Routine[];
  folders: RoutineFolder[];
}

export const NO_PLANS: OwnPlans = { programs: [], routines: [], folders: [] };

export interface PlanChoice {
  what: What;
  programId: string;
  routineIds: Set<string>;
  folderId: string;
}

export const NO_CHOICE: PlanChoice = {
  what: 'program',
  programId: '',
  routineIds: new Set(),
  folderId: '',
};

/** The folders with routines in them, each with how many: an empty one gives nothing. */
export const foldersToGive = ({ folders, routines }: OwnPlans) =>
  folders
    .map(({ id, name }) => ({
      ...{ id, name },
      count: routines.filter((routine) => routine.folder_id === id).length,
    }))
    .filter(({ count }) => count > 0)
    .map(({ id, name, count }) => ({
      value: id,
      label: `${name} · ${countOfRoutines(count)}`,
    }));

/** The first program and folder are picked until another is. */
export const choiceIn = (choice: PlanChoice, plans: OwnPlans): PlanChoice => ({
  ...choice,
  programId: choice.programId || plans.programs[0]?.id || '',
  folderId: choice.folderId || foldersToGive(plans)[0]?.value || '',
});

/** The choice as the API takes it; null while nothing is picked. */
export function giftOf({ what, programId, routineIds, folderId }: PlanChoice) {
  if (what === 'program') return programId === '' ? null : { program: programId };
  if (what === 'folder') return folderId === '' ? null : { folder: folderId };
  return routineIds.size === 0 ? null : { routines: [...routineIds] };
}

/** What one client got: `3 routines · 1 folder`. */
export function gotText({
  programs,
  routines,
  folders,
}: Pick<CoachAssignResult['results'][number], 'programs' | 'routines' | 'folders'>): string {
  const got = [
    programs > 0 && countOfPrograms(programs),
    routines > 0 && countOfRoutines(routines),
    folders > 0 &&
      t('{count, plural, one{{count} folder} other{{count} folders}}', { count: folders }),
  ];
  return got.filter(Boolean).join(' · ') || t('Nothing new');
}
