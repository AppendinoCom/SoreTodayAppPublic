import type { CatalogPlan, CatalogPlanAdded } from '../../api/types';
import { t } from '../../text/text';

type Plan = Pick<CatalogPlan, 'form' | 'type' | 'is_owned'>;

/**
 * What the button that adds the plan says. A program only once; everything else as another copy,
 * and the button says so before the lifter has two.
 */
export function addLabel(
  plan: Plan,
  {
    routines,
    client,
    startsIt,
  }: {
    /** How many routines a folder has. */
    routines: number;
    /** The client a coach adds it for. */
    client: string | null;
    /** The lifter follows no program, so this one starts with the add. */
    startsIt: boolean;
  },
): string {
  if (plan.is_owned && plan.form !== 'program') return t('Add another copy');
  if (plan.form === 'folder')
    return t(
      '{count, plural, one{Add folder with {count} routine} other{Add folder with {count} routines}}',
      { count: routines },
    );
  if (plan.type === 'routines')
    return client === null ? t('Add to my routines') : t('Add to {client}’s routines', { client });
  if (client !== null) return t('Add to {client}’s programs', { client });
  return startsIt ? t('Start program') : t('Add to my programs');
}

const ANOTHER_COPY = t(
  'You already have this. Adding it again makes a copy and leaves yours as it is.',
);
const OWN_NOTE: Record<Plan['form'], string> = {
  program: t('You already have this program. Your copy keeps your weeks, cycles and workouts.'),
  folder: t(
    'You already have routines from this folder. Adding it again makes a copy and leaves yours as they are.',
  ),
  starter_program: ANOTHER_COPY,
  starter_routine: ANOTHER_COPY,
};

/** What to know before it is added again; null while there is nothing to know. */
export function ownedNote({ form, is_owned }: Plan, client: string | null): string | null {
  if (!is_owned) return null;
  if (client === null) return OWN_NOTE[form];
  if (form === 'program')
    return t(
      '{client} already has this program. Their copy keeps its weeks, cycles and workouts.',
      { client },
    );
  return form === 'folder'
    ? t(
        '{client} already has routines from this folder. Adding it again makes a copy and leaves theirs as they are.',
        { client },
      )
    : t('{client} already has this. Adding it again makes a copy and leaves theirs as it is.', {
        client,
      });
}

/** What the add did, in a sentence or two: where the plan is, and whether it was started. */
export function addedText(
  { outcome, program_id }: Pick<CatalogPlanAdded, 'outcome' | 'program_id'>,
  name: string,
  { client, followed }: { client: string | null; followed: string | null },
): string {
  const isOwn = client === null;
  if (outcome === 'already_owned')
    return isOwn
      ? t('You already have this program.')
      : t('{client} already has this program.', { client });
  if (outcome === 'started')
    return isOwn
      ? t('{name} is now your program.', { name })
      : t('{name} is now {client}’s program.', { name, client });
  if (program_id === null)
    return isOwn
      ? t('{name} added to your routines.', { name })
      : t('{name} added to {client}’s routines.', { name, client });
  const added = isOwn
    ? t('{name} added to your programs.', { name })
    : t('{name} added to {client}’s programs.', { name, client });
  if (followed === null) return added;
  const still = isOwn
    ? t('You still follow {followed}, so this one is not started.', { followed })
    : t('{client} still follows {followed}, so this one is not started.', { client, followed });
  return `${added} ${still}`;
}

/** Where what was added is, and what the link there says. */
export function addedLink({
  program_id: program,
  routine_ids: routines,
}: Pick<CatalogPlanAdded, 'program_id' | 'routine_ids'>): { to: string; label: string } {
  if (program !== null)
    return { to: `/workouts/programs/${encodeURIComponent(program)}`, label: t('Open program') };
  const [only, ...others] = routines;
  return only !== undefined && others.length === 0
    ? { to: `/workouts/routines/${encodeURIComponent(only)}`, label: t('Open routine') }
    : { to: '/workouts/routines', label: t('Open routines') };
}
