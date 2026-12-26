# MCP server

It lets a language model read a lifter's training, plan it and log sets. It is built on the official
TypeScript SDK and lives in `mcp/`.

## How it is built

- **Only through the public API.** It has no database and no secrets. Each tool is a call of the REST API with
  the access the lifter gave, so scopes, row-level security, limits and sync rules hold as for the app. What a
  tool writes, the app pulls.
- **Two ways in, the same tools:** Streamable HTTP on `/mcp`, inside the process of the API
  ([ADR 0009](adr/0009-mcp-in-the-api-process.md)), and stdio (`mcp/src/stdio.ts`), which a desktop client
  starts as a program.
- Answers are shortened for the model (`mcp/src/compact.ts`), as `structuredContent` and as text.
- An error of the API is a result with `isError: true` and a readable reason.
- Reading tools have `readOnlyHint`, deleting ones `destructiveHint`.

## Signing in

Nobody copies a key. The client gets the address, asks without access and receives `401` with the address of the
sign-in. It registers itself, opens the browser, and the lifter chooses **Read and change** or **Read only**
([ADR 0008](adr/0008-oauth-sign-in.md)). Connected apps are in the web portal under **Connect AI**, with
*Disconnect*, which takes effect within a minute.

It needs `PUBLIC_API_URL`, `PUBLIC_WEB_URL` and `PUBLIC_MCP_URL` on the API. A server without them takes only an
API key.

Over stdio, after `corepack pnpm --filter @soretoday/mcp build`:

```json
{
  "mcpServers": {
    "soretoday": {
      "command": "node",
      "args": ["/path/to/repository/mcp/dist/stdio.js"],
      "env": { "SORETODAY_API_URL": "https://<your server>", "SORETODAY_API_KEY": "stk_..." }
    }
  }
}
```

## Tools

| About | Tools |
|---|---|
| Workouts | `list_workouts`, `get_workout`, `start_workout`, `log_set`, `change_set`, `remove_set`, `pause_workout`, `resume_workout`, `finish_workout`, `note_workout`, `change_workout`, `delete_workout` |
| Exercises | `search_exercises`, `create_exercise`, `exercise_history`, `list_exercise_notes`, `write_exercise_note` |
| Routines | `list_routines`, `get_routine`, `create_routine`, `update_routine`, `delete_routine`, and the same for `routine_folder` |
| Programs | `list_programs`, `get_program`, `create_program`, `update_program`, `delete_program`, `follow_program`, `change_program_run`, `list_program_run_days`, `skip_program_day`, `unskip_program_days`, `train_program_day_next`, `check_plan` |
| Ready-made plans | `find_ready_plans`, `get_ready_plan`, `add_ready_plan` |
| Week | `plan_today`, `get_week_plan`, `plan_session`, `plan_activity`, `remove_planned_session`, `get_routine_week`, `set_routine_weekday`, `suggest_week`, `accept_suggested_week` |
| Smart workout | `suggest_workout`, `use_suggested_workout` |
| Statistics | `training_stats`, `weekly_volume`, `weekly_cardio`, `log_cardio` |
| Body and wellness | `list_body_weights`, `log_body_weight`, `list_body_measurements`, `log_body_measurement`, `get_wellness`, `answer_check_in`, `get_readiness`, `answer_readiness` |
| Gyms and profile | `list_gyms`, `choose_gym`, `save_gym`, `list_gym_equipment`, `get_training_profile`, `update_training_profile`, `get_account_capabilities` |
| Sharing | `create_share`, `list_shares`, `revoke_share`, `add_shared_plan` |
| Coaching | `get_coach_overview`, `get_client_calendar`, `assign_plan`, notes, invites and relationships |

A coach gives a tool the `client_id` of a client and it works on that client's training, never on their health
data.

On purpose there is no tool for the account, keys, connected apps, sync, or importing a file.

A photo of a machine or a gym is read by the assistant, not by the server; the tools get words and ids. The
server's instructions (`mcp/src/server.ts`) say how to go about it.

## Tests

`corepack pnpm --filter @soretoday/mcp test` runs the real API over a database in the process, without a
network.
