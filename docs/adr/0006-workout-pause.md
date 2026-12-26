# 0006 – Pausing a workout

1. **Data.** A workout has `pausedSeconds`, the sum of pauses that ended, and `pausedAt`, the start of a running one.
   It is on the workout, not on the device, so it survives a restart and syncs.
2. **Duration** is from the start to the end without pauses. The end is `completedAt`, or the last set of an
   unfinished workout. The app and the API compute it alike; `fixtures/workout-duration.json` has the shared cases.
3. **Changes of state.** Only a running workout can be paused. Finishing ends the pause first. Logging a set resumes
   the workout. Typing the times by hand clears the pauses.
4. **The rest timer** stops with the workout and goes on with what was left. A pause does not count as rest.
5. **API:** `POST /v1/workouts/{id}/pause` and `/resume`; `totals.duration_seconds` has no pauses in it.
6. **Web** shows *Paused* and can pause and resume.
7. **The watch** shows the pause but cannot start or end it.
