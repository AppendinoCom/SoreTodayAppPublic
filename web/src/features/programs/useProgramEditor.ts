import {
  useMutation,
  useQuery,
  type QueryClient,
  type UseQueryResult,
} from '@tanstack/react-query';
import { useEffect, useRef, useState, type Dispatch, type SetStateAction } from 'react';
import { useSearchParams, type NavigateFunction } from 'react-router-dom';
import { lowerUnit, planUnitOf } from '../../editor/planUnit';
import type { Program } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import type { ApiClient } from '../../api/client';
import type { DraftHistory } from '../../editor/useDraftHistory';
import { useDraftHistory } from '../../editor/useDraftHistory';
import type { ProgramDocument } from '../../editor/model';
import {
  addDay,
  addWeek,
  duplicateDay,
  duplicateWeek,
  flattenWeeks,
  newProgram,
  removeDay,
  removeWeek,
  updateWeek,
  type WeekChange,
} from '../../editor/program';
import { weekCountOf, type WeekScope } from '../../editor/programResolve';
import { tidyTexts } from '../../editor/tidy';
import { NOTHING_TRAINED, type Trained } from '../../editor/trained';
import { weekKeysOf, weeksFrom, withoutWeekKeys } from '../../editor/weekKeys';
import type { WeekDialogState } from './ProgramEditorDialogs';
import { t } from '../../text/text';

export interface ProgramSource {
  api: ApiClient;
  query: UseQueryResult<Program>;
  history: DraftHistory<ProgramDocument>;
  scope: WeekScope;
  setScope: Dispatch<SetStateAction<WeekScope>>;
  dayId: string;
  setDayId: Dispatch<SetStateAction<string>>;
  /** The exercise to open, until it is. */
  slotId: string | null;
  setSlotId: Dispatch<SetStateAction<string | null>>;
}

/**
 * The week, the day and the exercise an address asks for (`?week=6&day=d4&slot=s2`), as far as the
 * program has them.
 */
export function openingOf(
  document: ProgramDocument,
  params: URLSearchParams,
): { scope: WeekScope; dayId: string; slotId: string | null } {
  const weeks = weekCountOf(document);
  const week = Number(params.get('week'));
  const day = params.get('day');
  return {
    scope: weeks === 0 ? 'all' : Number.isInteger(week) && week >= 1 && week <= weeks ? week : 1,
    dayId: (document.days.find((d) => d.id === day) ?? document.days[0])?.id ?? '',
    slotId: params.get('slot'),
  };
}

/** Loads a stored program (or a fresh draft) into the local history. */
export function useProgramSource(id: string, isNew: boolean): ProgramSource {
  const { api } = useAuth();
  const history = useDraftHistory<ProgramDocument>();
  const [scope, setScope] = useState<WeekScope>('all');
  const [dayId, setDayId] = useState('');
  const [slotId, setSlotId] = useState<string | null>(null);
  const loadedId = useRef<string | null>(null);
  const [params] = useSearchParams();
  const query = useQuery({
    queryKey: ['program', id],
    queryFn: () => api.get<Program>(`/v1/programs/${id}`),
    enabled: !isNew,
  });
  useEffect(() => {
    if (isNew) {
      if (loadedId.current === 'new') return;
      loadedId.current = 'new';
      const program = newProgram(crypto.randomUUID());
      history.load(program);
      setDayId(program.days[0]?.id ?? '');
      setScope('all');
      return;
    }
    const row = query.data;
    if (!row || loadedId.current === row.id) return;
    loadedId.current = row.id;
    // A new program just saved is on the page already, with its undo and what was typed since.
    if (history.saved?.id === row.id) return;
    const document: ProgramDocument = { ...row.document, id: row.id, name: row.name };
    history.load(document);
    const opening = openingOf(document, params);
    setDayId(opening.dayId);
    setScope(opening.scope);
    setSlotId(opening.slotId);
  }, [isNew, query.data]);
  return { api, query, history, scope, setScope, dayId, setDayId, slotId, setSlotId };
}

export interface ProgramSaveDeps {
  id: string;
  isNew: boolean;
  source: ProgramSource;
  notice: {
    show(message: string, kind?: 'success' | 'info' | 'error'): void;
    error(error: unknown): void;
  };
  queryClient: QueryClient;
  navigate: NavigateFunction;
}

/** Saves the program document through POST (new) or PATCH (stored). */
export function useProgramSave({
  id,
  isNew,
  source,
  notice,
  queryClient,
  navigate,
}: ProgramSaveDeps) {
  const save = useMutation({
    mutationFn: (draft: ProgramDocument) => {
      const document = tidyTexts(withoutWeekKeys(draft));
      if (isNew) return source.api.post<Program>('/v1/programs', { document });
      const saved = source.history.saved ?? draft;
      return source.api.patch<Program>(`/v1/programs/${id}`, {
        document,
        weeks_from: weeksFrom(draft, saved),
      });
    },
    onSuccess: async (row, sent) => {
      notice.show(t('Program saved'));
      const document: ProgramDocument = { ...row.document, id: row.id, name: row.name };
      // The weeks keep their keys: a step back over this save still knows which is which.
      source.history.markSaved(sent, { ...document, weekKeys: weekKeysOf(sent) });
      queryClient.setQueryData(['program', row.id], row);
      await queryClient.invalidateQueries({ queryKey: ['programs'] });
      await queryClient.invalidateQueries({ queryKey: ['sync-overview'] });
      if (isNew) navigate(`/workouts/programs/${row.id}`, { replace: true });
    },
    onError: (error) => notice.error(error),
  });
  const submit = (draft: ProgramDocument) => {
    if (!draft.name.trim()) {
      notice.show(t('Give the program a name first'), 'error');
      return;
    }
    save.mutate(draft);
  };
  return { save, submit };
}

const dayName = (program: ProgramDocument, dayId: string): string =>
  program.days.find((day) => day.id === dayId)?.name ?? t('the day');

function dayActions(
  draft: ProgramDocument | null,
  history: DraftHistory<ProgramDocument>,
  setDayId: Dispatch<SetStateAction<string>>,
) {
  return {
    addDayAction: () => {
      if (!draft) return;
      const next = addDay(draft);
      history.edit(next, t('add a day'));
      setDayId(next.days[next.days.length - 1]?.id ?? '');
    },
    duplicateDayAction: (dayId: string) => {
      if (!draft || !dayId) return;
      const next = duplicateDay(draft, dayId);
      history.edit(next, t('duplicate {day}', { day: dayName(draft, dayId) }));
      const oldIds = new Set(draft.days.map((day) => day.id));
      const created = next.days.find((day) => !oldIds.has(day.id));
      if (created) setDayId(created.id);
    },
    removeDayAction: (dayId: string) => {
      if (!draft || !dayId) return;
      const next = removeDay(draft, dayId);
      history.edit(next, t('delete {day}', { day: dayName(draft, dayId) }));
      setDayId(next.days[0]?.id ?? '');
    },
  };
}

function weekActions(
  draft: ProgramDocument | null,
  history: DraftHistory<ProgramDocument>,
  setScope: Dispatch<SetStateAction<WeekScope>>,
) {
  const word = lowerUnit(planUnitOf(draft));
  return {
    addWeeksAction: (count: number) => {
      if (!draft) return;
      history.edit(
        addWeek(draft, count),
        t(
          '{count, plural, =1{add a {word, select, cycle{cycle} other{week}}} other{add {count} {word, select, cycle{cycles} other{weeks}}}}',
          { count, word },
        ),
      );
      setScope(weekCountOf(draft) + 1);
    },
    saveWeek: (weekNumber: number, change: WeekChange) => {
      if (draft)
        history.edit(
          updateWeek(draft, weekNumber, change),
          t('change {word, select, cycle{cycle} other{week}} {week}', { word, week: weekNumber }),
        );
    },
    duplicateWeekAction: (weekNumber: number) => {
      if (!draft) return;
      history.edit(
        duplicateWeek(draft, weekNumber),
        t('duplicate {word, select, cycle{cycle} other{week}} {week}', { word, week: weekNumber }),
      );
      setScope(weekNumber + 1);
    },
    removeWeekAction: (weekNumber: number) => {
      if (!draft) return;
      const next = removeWeek(draft, weekNumber);
      history.edit(
        next,
        t('delete {word, select, cycle{cycle} other{week}} {week}', { word, week: weekNumber }),
      );
      setScope(Math.min(weekNumber, weekCountOf(next)) || 1);
    },
    flatten: () => {
      if (!draft) return;
      history.edit(
        flattenWeeks(draft),
        t('take the {word, select, cycle{cycles} other{weeks}} off', { word }),
      );
      setScope('all');
    },
  };
}

/** Day and week structure edits of the program draft. */
export function useProgramStructure(
  history: DraftHistory<ProgramDocument>,
  setDayId: Dispatch<SetStateAction<string>>,
  setScope: Dispatch<SetStateAction<WeekScope>>,
) {
  const draft = history.draft;
  return {
    ...dayActions(draft, history, setDayId),
    ...weekActions(draft, history, setScope),
  };
}

/** Week settings, delete-day and leave confirmations of the program editor. */
export function useProgramDialogState(
  draft: ProgramDocument | null,
  dayNames: Array<{ id: string; name: string }>,
  structure: ReturnType<typeof useProgramStructure>,
  trained: Trained = NOTHING_TRAINED,
) {
  const [weekDialog, setWeekDialog] = useState<number | null>(null);
  const [deleteDayId, setDeleteDayId] = useState<string | null>(null);
  const [leaveOpen, setLeaveOpen] = useState(false);
  const count = draft ? weekCountOf(draft) : 0;
  const weekDialogState: WeekDialogState | null =
    draft && count > 0 && weekDialog !== null
      ? {
          program: draft,
          weekNumber: weekDialog,
          trained,
          onClose: () => setWeekDialog(null),
          onSave: (change) => structure.saveWeek(weekDialog, change),
          onDuplicate: () => {
            structure.duplicateWeekAction(weekDialog);
            setWeekDialog(null);
          },
          onRemove: () => {
            structure.removeWeekAction(weekDialog);
            setWeekDialog(null);
          },
          onFlatten: () => {
            structure.flatten();
            setWeekDialog(null);
          },
        }
      : null;
  const deleteDay = deleteDayId
    ? { id: deleteDayId, name: dayNames.find((day) => day.id === deleteDayId)?.name ?? t('Day') }
    : null;
  return {
    weekDialog,
    setWeekDialog,
    deleteDayId,
    setDeleteDayId,
    leaveOpen,
    setLeaveOpen,
    weekDialogState,
    deleteDay,
  };
}
