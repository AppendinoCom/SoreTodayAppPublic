# Engineering standards

They hold for every part: `app/`, `api/`, `mcp/`, `db/`, `web/`. What a machine can check, CI checks;
the rest is for review.

## 1. No monoliths

- No code file over 1000 lines, tests included; CI fails. Aim for 400 and say why when a file is longer.
- Functions up to about 60 lines, cyclomatic complexity up to 15.
- Generated code, data files and SQL migrations are exempt. Generated code is never edited by hand.

## 2. Modules and borders

- Code is grouped by feature, not by kind. A feature has a folder with a public face; others do not
  reach inside.
- One file has one responsibility: widget, logic, model, mapping and texts are apart.
- In the API: `routes` → `services` → `repositories` / `integrations`, never the other way. `engine` is
  pure: no database, network, clock or randomness; everything comes in as an argument.
- `app/lib/domain` has no Flutter and no I/O.
- `dependency-cruiser` holds the borders of the TypeScript packages. No cycles.
- Parts share a contract (OpenAPI and the clients generated from it), not copied code. Rules that exist
  in both Dart and TypeScript have shared cases in `fixtures/`, which the tests of both read.

## 3. Types and code

- TypeScript: `strict`, `noUncheckedIndexedAccess`, no `any`. Everything from outside (HTTP, environment,
  JSON of the database) goes through Zod.
- Dart: `strict-casts`, `strict-inference`, `strict-raw-types`; `flutter analyze` without a warning.
- Prettier and `dart format` decide the format.
- No commented-out code, no dead files. Names come from the domain (exercise, routine, slot, workout,
  program, gym), not from technique (`data`, `helper`).

## 4. Tests

- Business logic is apart from UI and I/O, so it can be tested without either. Dependencies are passed in.
- Mostly unit tests; integration tests of the API run on a real Postgres inside the test process;
  widget and flow tests cover the main screens.
- **Every fix comes with a test that would have caught the bug.**
- Tests are deterministic: time and randomness are injected, nobody sleeps.
- `engine` and `services` keep at least 80 % of lines covered.

## 5. API

- Versioned under `/v1`; an incompatible change is a new version.
- The OpenAPI document is generated from the code and is the contract.
- Errors are RFC 9457 (`application/problem+json`) with a `code`. Clients turn the code into words; the
  server sends no text for people.
- Limits are configuration, not numbers in the code.

## 6. Database

- The schema changes only by migrations in `db/supabase/migrations`, and a migration that is published
  never changes.
- A migration works with the version of the API that is still running: add first, switch, remove later.
- Tables are in the schema `app`, outside the Data API, with row-level security.
- The types for Kysely are generated.

## 7. Configuration and secrets

- Configuration comes from the environment and is checked at start; a server with a wrong one does not
  start. `.env.example` describes every variable.
- No secrets in git, not even old ones. Health and personal data never go into a log.

## 8. Watching it run

- Structured logs, each request with a `request_id` that the client gets too.
- `/health` says whether the server is up and reaches the database.

## 9. Languages

- Texts of the app are in ARB files (`app/lib/l10n/app_en.arb` is the source), never in widgets. A new or
  changed text is translated into every language in the same commit; a missing key, placeholder or plural
  form fails a test.
- After a change of ARB: `flutter gen-l10n`, then `dart tool/l10n/build_native_texts.dart` for the watch,
  the lock screen, iOS and Android.
- Texts of the web go through `t()`.
- Units, numbers and dates are always formatted with the language; upper and lower case go through
  `sentence_case.dart`, because German and Turkish have rules of their own.

## 9a. Conventions of the app's UI

- **Filters above a list** are in `PinnedFilterBar`, a sliver in the `CustomScrollView`, with
  `PinnedBarRoom` as the last one. One row of a fixed height; it stays under the page header.
- **Short messages** go only through `Notices.of(context)`, never through `SnackBar`: `undo` after
  something was removed, `show` to confirm, `info` for advice, `error`. At most one button. Take the
  controller before an `await`.
- **Every page stands in `PageScaffold`**, never in a bare `Scaffold`, and every bottom sheet has
  `useSafeArea: true`. `WindowShape` decides the layout on a foldable phone (`narrow`, `tall`, `wide`), and
  the widget tree keeps its shape in all of them, so folding loses nothing that was typed.

## 10. Git and review

- Conventional Commits, small and meaningful on their own. Refactoring and a change of behaviour are not in
  one commit.
- Nothing is merged while CI is red.
- A decision about the architecture is written down in `docs/adr/`: context, decision, consequences.
