import { useCallback, useMemo, useState, type ReactNode } from 'react';
import { useNavigate } from 'react-router-dom';
import type { ApiClient } from '../../api/client';
import type { AdaptedDay, LiveWorkout, SmartProposal, Workout } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { newId } from '../../editor/model';
import { todayString } from '../../lib/format';
import { adaptedDay, standInsOf } from '../../smart/adaptedDay';
import { useWellnessFocus } from '../../prefs/useWellnessFocus';
import { smartPath, type PlannedSmart } from '../../smart/smartPath';
import { useNotice } from '../../ui/Notice';
import { livePath } from '../types';
import { useWorkoutEnd } from '../useWorkoutEnd';
import { AdaptedQuestion } from './AdaptedQuestion';
import { RunningQuestion } from './RunningQuestion';
import { StartContext } from './startContext';
import {
  adaptedStart,
  isSameTraining,
  startBody,
  startPath,
  type BeginRequest,
  type StartRequest,
} from './startRequest';
import { useTrainingChanged } from './useTrainingChanged';

/** What is asked before a workout starts: about the one still going on, or the day at this gym. */
type Question =
  | { about: 'running'; request: StartRequest; running: LiveWorkout }
  | { about: 'gym'; request: StartRequest; day: AdaptedDay };

/** The plan's Smart workout as it is put together now; null when there is none for today. */
async function madeNow(
  api: ApiClient,
  { focus, minutes, sessionId }: PlannedSmart,
): Promise<BeginRequest | null> {
  const today = todayString();
  const { workout } = await api.post<SmartProposal>('/v1/smart-workout', {
    ...{ today, ...(focus && { focus }), ...(minutes && { minutes }) },
  });
  const isForToday = workout?.plan.day === today && workout.lifts.length > 0;
  return isForToday ? { from: 'proposal', plan: workout.plan, sessionId } : null;
}

/** The program day asked for with stand-ins for what the gym cannot do; null when it can. */
async function adaptedFor(api: ApiClient, request: StartRequest): Promise<AdaptedDay | null> {
  const isDay = request.from === 'day' && !request.asPlanned;
  if (!isDay && request.from !== 'next-day') return null;
  // Only an offer: without an answer the day starts as planned.
  const day = await adaptedDay(api, isDay ? request : undefined).catch(() => null);
  const isAsked = !isDay || day?.program_id === request.programId;
  return day && isAsked && standInsOf(day).length > 0 ? day : null;
}

/** Writes the workout down and opens it. */
function useBegin() {
  const { api } = useAuth();
  const navigate = useNavigate();
  const changed = useTrainingChanged();
  return useCallback(
    async (asked: StartRequest) => {
      const request = asked.from === 'smart' ? await madeNow(api, asked) : asked;
      if (request === null) return navigate(smartPath(asked as PlannedSmart));
      const body = startBody(request, newId());
      const started = await api.post<Pick<Workout, 'id'> | { workout_id: string }>(
        ...([startPath(request), body] as const),
      );
      changed();
      navigate(livePath('id' in started ? started.id : started.workout_id));
    },
    [api, changed, navigate],
  );
}

/** Starting a workout: at once, or after a question. */
function useStarting() {
  const { api } = useAuth();
  const navigate = useNavigate();
  const notice = useNotice();
  const end = useWorkoutEnd();
  const begin = useBegin();
  const [starting, setStarting] = useState(false);
  const [question, setQuestion] = useState<Question | null>(null);
  const drop = useCallback(() => setQuestion(null), []);
  const run = useCallback(
    (work: () => Promise<void>) => {
      setStarting(true);
      work()
        .catch((error: unknown) => notice.error(error))
        .finally(() => setStarting(false));
    },
    [notice],
  );
  /** With no other workout going on. */
  const goOn = useCallback(
    async (request: StartRequest) => {
      const day = await adaptedFor(api, request);
      if (day === null) return begin(request);
      setQuestion({ about: 'gym', request, day });
    },
    [api, begin],
  );
  const start = useCallback(
    (request: StartRequest) =>
      run(async () => {
        const { workout } = await api.get<{ workout: LiveWorkout | null }>('/v1/workouts/running');
        if (workout && isSameTraining(request, workout)) return navigate(livePath(workout.id));
        if (workout === null) return goOn(request);
        setQuestion({ about: 'running', request, running: workout });
      }),
    [api, goOn, navigate, run],
  );
  const endFirst = (running: LiveWorkout, request: StartRequest, how: 'finish' | 'discard') =>
    run(async () => {
      await end[how](running.id);
      drop();
      await goOn(request);
    });
  const beginAs = (request: StartRequest) =>
    run(async () => {
      await begin(request);
      drop();
    });
  return { start, starting, question, endFirst, beginAs, drop };
}

function Asked({ starting, question, endFirst, beginAs, drop }: ReturnType<typeof useStarting>) {
  const navigate = useNavigate();
  if (question === null) return null;
  const { request } = question;
  if (question.about === 'gym')
    return (
      <AdaptedQuestion
        day={question.day}
        busy={starting}
        onAnswer={(how) => beginAs(how === 'adapted' ? adaptedStart(question.day) : request)}
        onClose={drop}
      />
    );
  return (
    <RunningQuestion
      running={question.running}
      busy={starting}
      onOpen={() => {
        drop();
        navigate(livePath(question.running.id));
      }}
      onEnd={(how) => endFirst(question.running, request, how)}
      onClose={drop}
    />
  );
}

/**
 * Starts workouts, and asks first what to do with one still going on or a gym that lacks things.
 * Nothing starts in Wellness focus, which hides the workout.
 */
export function StartProvider({ children }: { children: ReactNode }) {
  const starts = useStarting();
  const isHidden = useWellnessFocus();
  const { start, starting } = starts;
  const value = useMemo(() => ({ start, starting }), [start, starting]);
  return (
    <StartContext.Provider value={isHidden ? null : value}>
      {children}
      <Asked {...starts} />
    </StartContext.Provider>
  );
}
