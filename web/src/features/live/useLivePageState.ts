import { useEffect, useMemo, useRef, useState, useSyncExternalStore } from 'react';
import type { LiveExercise, LiveSet, LiveWorkout } from '../../api/types';
import { newId } from '../../editor/model';
import { useGymNow } from '../../gyms/useGyms';
import { useLive } from '../../live/liveContext';
import type { LiveStore } from '../../live/liveStores';
import { takesPlates } from '../../live/plates/plateLoading';
import { liveRecords, recordTeller } from '../../live/records';
import type { SetUnits } from '../../live/sets/setText';
import { activeExercise } from '../../live/types';
import { effortOf } from '../../prefs/effort';
import { formatWeightOf } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { useNotice } from '../../ui/Notice';
import { blockId, type LivePageValue } from './livePageContext';
import { CardioTraining } from './cardio/cardioTraining';
import { Training, type TrainingView } from './training';
import { t } from '../../text/text';

/** What is open over the page: the plates of a set, or something about an exercise. */
export type OpenPanel =
  | { kind: 'plates'; exercise: LiveExercise; line: LiveSet }
  | { kind: 'history' | 'swap' | 'sets' | 'notes' | 'movement'; exercise: LiveExercise }
  | null;

function useUnitsOf(workout: LiveWorkout): SetUnits {
  const { prefs } = usePreferences();
  const { weightUnit, distanceUnit, weightStep } = prefs;
  const effort = effortOf(prefs, workout.effort);
  return useMemo(
    () => ({ weight: weightUnit, distance: distanceUnit, effort, weightStep }),
    [weightUnit, distanceUnit, effort, weightStep],
  );
}

function useTraining(view: TrainingView, store: LiveStore) {
  const { rest, clocks } = useLive();
  const notice = useNotice();
  const latest = useRef(view);
  latest.current = view;
  return useMemo(() => {
    const onRemoved = (what: string, undo: () => void) =>
      notice.show(what, 'success', { label: t('Undo'), onClick: () => undo() });
    const workout = () => latest.current.workout;
    const cardio = new CardioTraining({ store, clocks, workout, onRemoved });
    const training = new Training({
      ...{ store, rest, newId, view: () => latest.current, onAnew: cardio.forget, onRemoved },
    });
    return { training, cardio };
  }, [store, rest, clocks, notice]);
}

/** The sets heavier than ever; each is told once, the moment it is logged. */
function useRecords({ exercises }: LiveWorkout, { weight: unit }: SetUnits) {
  const notice = useNotice();
  const records = useMemo(() => liveRecords(exercises), [exercises]);
  const [tell] = useState(recordTeller);
  useEffect(() => {
    const latest = tell(records).at(-1);
    if (latest)
      notice.show(
        t('New record · {name} · {weight}', {
          name: latest.exercise.name ?? t('Exercise'),
          weight: formatWeightOf(latest.weight, unit, 2),
        }),
      );
  }, [records, tell, notice, unit]);
  return records;
}

const show = (exerciseKey: string): void =>
  document.getElementById(blockId(exerciseKey))?.scrollIntoView({ block: 'start' });

/** Everything the parts of the page share, and what is open over it. */
export function useLivePageState(workout: LiveWorkout, store: LiveStore) {
  const { prefs } = usePreferences();
  const units = useUnitsOf(workout);
  const typed = useSyncExternalStore(store.typed.subscribe, store.typed.snapshot);
  const { training, cardio } = useTraining(
    { workout, units, timerEnabled: prefs.timerEnabled },
    store,
  );
  const records = useRecords(workout, units);
  const [picked, choose] = useState<string | null>(null);
  const [panel, setPanel] = useState<OpenPanel>(null);
  const isThere = workout.exercises.some((exercise) => exercise.key === picked);
  const chosen = isThere ? picked : (activeExercise(workout)?.key ?? null);
  const { allowExtraSets, showPlatesCalculator } = prefs;
  const gym = useGymNow().data?.gym;
  const page: LivePageValue = {
    ...{ workout, units, typed, training, cardio, records, allowExtraSets },
    ...{ chosen, choose, show },
    hasPlates: ({ bar }) => showPlatesCalculator && takesPlates(bar, gym),
    openPlates: (exercise, line) => setPanel({ kind: 'plates', exercise, line }),
    openHistory: (exercise) => setPanel({ kind: 'history', exercise }),
    openSwap: (exercise) => setPanel({ kind: 'swap', exercise }),
    openSets: (exercise) => setPanel({ kind: 'sets', exercise }),
    openMovement: (exercise) => setPanel({ kind: 'movement', exercise }),
    openNotes: (exercise) => setPanel({ kind: 'notes', exercise }),
  };
  return { page, panel, closePanel: () => setPanel(null) };
}
