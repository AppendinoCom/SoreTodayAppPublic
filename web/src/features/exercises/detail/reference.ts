/**
 * The workout the counting starts at: the last one started at or before the reference (the app's
 * `referenceStart`); null when the reference is older than every workout.
 */
export function referenceStart<T extends { started_at: string }>(
  sessions: readonly T[],
  countsFrom: string,
): T | null {
  const at = Date.parse(countsFrom);
  return sessions.reduce<T | null>((last, session) => {
    const started = Date.parse(session.started_at);
    const isLater = last === null || started > Date.parse(last.started_at);
    return started <= at && isLater ? session : last;
  }, null);
}
