import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { CircleCheck } from 'lucide-react';
import type {
  CoachAssignResult,
  CoachClientSummary,
  Program,
  Routine,
  RoutineFolder,
} from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { personLabel } from '../../../coaching/coachingFormat';
import { overviewKeys } from '../../../coaching/useCoachOverview';
import { useRoutineChoices } from '../../../routines/useRoutineChoices';
import { SelectField } from '../../../ui/Fields';
import { useNotice } from '../../../ui/Notice';
import { Modal } from '../../../ui/Overlay';
import { Segmented } from '../../../ui/Segmented';
import {
  choiceIn,
  foldersToGive,
  giftOf,
  gotText,
  NO_CHOICE,
  NO_PLANS,
  type OwnPlans,
  type PlanChoice,
  type What,
} from './planToGive';
import { planText } from '../../../text/planTexts';
import { t } from '../../../text/text';

function useOwnPlans() {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['coach-own-plans'],
    queryFn: async () => {
      const [{ programs }, { routines }, { folders }] = await Promise.all([
        api.get<{ programs: Program[] }>('/v1/programs'),
        api.get<{ routines: Routine[] }>('/v1/routines'),
        api.get<{ folders: RoutineFolder[] }>('/v1/routine-folders'),
      ]);
      return { programs, routines, folders };
    },
  });
}

function CheckList<T>({
  label,
  items,
  keyOf,
  labelOf,
  picked,
  onToggle,
}: {
  label: string;
  items: readonly T[];
  keyOf: (item: T) => string;
  labelOf: (item: T) => string;
  picked: ReadonlySet<string>;
  onToggle: (key: string) => void;
}) {
  return (
    <fieldset>
      <legend className="label">{label}</legend>
      <div className="max-h-56 space-y-1 overflow-y-auto rounded-2xl border border-bd p-2 lg:rounded-control lg:border-line-strong">
        {items.map((item) => (
          <label
            key={keyOf(item)}
            className="flex items-center gap-2.5 rounded-xl px-2 py-1.5 hover:bg-seg"
          >
            <input
              type="checkbox"
              className="h-4 w-4 accent-[var(--ac)]"
              checked={picked.has(keyOf(item))}
              onChange={() => onToggle(keyOf(item))}
            />
            <span className="truncate text-sm">{labelOf(item)}</span>
          </label>
        ))}
      </div>
    </fieldset>
  );
}

const toggled = (set: ReadonlySet<string>, key: string) => {
  const next = new Set(set);
  if (next.has(key)) next.delete(key);
  else next.add(key);
  return next;
};

/** Which program, routines or folder; a word where there is none. */
function PlanPicker({
  plans,
  loading,
  choice,
  onChange,
}: {
  plans: OwnPlans;
  loading: boolean;
  choice: PlanChoice;
  onChange: (choice: PlanChoice) => void;
}) {
  // Of one name with their folder, as every picker lists them.
  const routines = useRoutineChoices(plans.routines);
  const change = (part: Partial<PlanChoice>) => onChange({ ...choice, ...part });
  const pickers: Record<What, { options: { value: string; label: string }[]; none: string }> = {
    program: {
      options: plans.programs.map((p) => ({ value: p.id, label: planText(p.name) })),
      none: t('You have no programs.'),
    },
    routines: { options: routines, none: t('You have no routines.') },
    folder: { options: foldersToGive(plans), none: t('You have no folder with routines in it.') },
  };
  const { options, none } = pickers[choice.what];
  const one = choice.what === 'folder' ? 'folderId' : 'programId';
  return (
    <>
      <Segmented
        options={[
          { value: 'program', label: t('Program') },
          { value: 'routines', label: t('Routines') },
          { value: 'folder', label: t('Folder') },
        ]}
        value={choice.what}
        onChange={(what) => change({ what })}
      />
      {options.length === 0 ? (
        <p className="text-sm text-mu">{loading ? t('Loading…') : none}</p>
      ) : choice.what === 'routines' ? (
        <CheckList
          label={t('Routines')}
          items={options}
          keyOf={(r) => r.value}
          labelOf={(r) => r.label}
          picked={choice.routineIds}
          onToggle={(id) => change({ routineIds: toggled(choice.routineIds, id) })}
        />
      ) : (
        <SelectField
          label={choice.what === 'program' ? t('Program') : t('Folder')}
          value={choice[one]}
          onChange={(event) => change({ [one]: event.target.value })}
          options={options}
        />
      )}
    </>
  );
}

function useGive() {
  const { api } = useAuth();
  const notice = useNotice();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({ choice, clientIds }: { choice: PlanChoice; clientIds: ReadonlySet<string> }) =>
      api.post<CoachAssignResult>('/v1/coach/assign', {
        ...giftOf(choice),
        client_ids: [...clientIds],
      }),
    onSuccess: async ({ results }) => {
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: overviewKeys.overview }),
        ...results.map(({ client_user_id: id }) =>
          queryClient.invalidateQueries({ queryKey: overviewKeys.runs(id) }),
        ),
      ]);
    },
    onError: (error) => notice.error(error),
  });
}

/** What each client got, once it is given. */
function Given({
  result: { results },
  clients,
  onClose,
}: Omit<GiveProps, 'clientId'> & { result: CoachAssignResult }) {
  const people = new Map(clients.map(({ client }) => [client.user_id, client]));
  const done = (
    <button type="button" className="btn btn-primary" onClick={onClose}>
      {t('Done')}
    </button>
  );
  return (
    <Modal
      open
      title={t('{count, plural, one{Given to {count} client} other{Given to {count} clients}}', {
        count: results.length,
      })}
      onClose={onClose}
      footer={done}
    >
      <ul className="-my-2 divide-y divide-divider text-sm lg:divide-line" data-testid="given">
        {results.map((each) => {
          const client = people.get(each.client_user_id);
          return (
            <li key={each.client_user_id} className="flex items-center gap-2.5 py-2.5">
              <CircleCheck size={16} className="shrink-0 text-gr" aria-hidden />
              <span className="min-w-0 flex-1 truncate font-medium">
                {client ? personLabel(client) : t('Client')}
              </span>
              <span className="shrink-0 text-xs text-mu">{gotText(each)}</span>
            </li>
          );
        })}
      </ul>
    </Modal>
  );
}

/** Nobody is ticked at first: their plan changes at once, so each is picked on purpose. */
const giveLabel = (count: number) =>
  count === 0
    ? t('Pick clients')
    : t('{count, plural, one{Give to {count} client} other{Give to {count} clients}}', { count });

interface GiveProps {
  /** Everyone it may go to. */
  clients: CoachClientSummary[];
  /** The client whose page it is given from, ticked at first; nobody is from the overview. */
  clientId?: string | undefined;
  onClose: () => void;
}

/**
 * Gives one of the coach's programs, some routines or a folder of them to several clients at once:
 * each client gets a copy in their account, as if they had taken in a plan file.
 */
export function AssignPlanDialog({ open, ...props }: GiveProps & { open: boolean }) {
  return open && <GivePlan {...props} />;
}

function GivePlan({ clients, clientId, onClose }: GiveProps) {
  const plans = useOwnPlans();
  const [picked, setChoice] = useState<PlanChoice>(NO_CHOICE);
  const [clientIds, setClientIds] = useState<ReadonlySet<string>>(
    () => new Set(clientId === undefined ? [] : [clientId]),
  );
  const give = useGive();
  const own = plans.data ?? NO_PLANS;
  const choice = choiceIn(picked, own);
  if (give.data) return <Given {...{ clients, onClose }} result={give.data} />;
  const footer = (
    <>
      <button type="button" className="btn btn-secondary" onClick={onClose}>
        {t('Cancel')}
      </button>
      <button
        type="button"
        className="btn btn-primary"
        disabled={clientIds.size === 0 || giftOf(choice) === null || give.isPending}
        onClick={() => give.mutate({ choice, clientIds })}
      >
        {give.isPending ? t('Giving…') : giveLabel(clientIds.size)}
      </button>
    </>
  );
  return (
    <Modal
      open
      title={t('Give a plan')}
      subtitle={t(
        'Each client gets their own copy, which you then manage for them. Giving the same again updates it.',
      )}
      onClose={onClose}
      footer={footer}
    >
      <div className="space-y-4">
        <PlanPicker plans={own} loading={plans.isPending} choice={choice} onChange={setChoice} />
        <CheckList
          label={t('Clients')}
          items={clients}
          keyOf={(c) => c.client.user_id}
          labelOf={(c) => personLabel(c.client)}
          picked={clientIds}
          onToggle={(id) => setClientIds((set) => toggled(set, id))}
        />
      </div>
    </Modal>
  );
}
