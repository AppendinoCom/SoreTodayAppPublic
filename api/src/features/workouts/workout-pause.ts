/** The pause fields of a workout as its row holds them. */
export interface PauseState {
  completed_at: string | null;
  paused_seconds: number;
  paused_at: string | null;
}

/** Pausing from `at`: a workout already paused or finished stays as it is (as in the app). */
export function pauseChange(state: PauseState, at: string): Partial<PauseState> {
  return state.completed_at !== null || state.paused_at !== null ? {} : { paused_at: at };
}

/** Ending the pause going on at `at`, adding it to the paused time; nothing when not paused. */
export function resumeChange(state: PauseState, at: string): Partial<PauseState> {
  if (state.paused_at === null) return {};
  const paused = Math.max(0, Math.floor((Date.parse(at) - Date.parse(state.paused_at)) / 1000));
  return { paused_seconds: state.paused_seconds + paused, paused_at: null };
}

/** Finishing at `at`: a pause going on ends there, so a finished workout is never paused. */
export function finishChange(state: PauseState, at: string): Partial<PauseState> {
  return { ...resumeChange(state, at), completed_at: at };
}
