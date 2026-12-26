# Development

You need Node 22 (`.nvmrc`) with Corepack, Docker for the local database, and for the app Flutter
3.47 (stable) with Xcode or Android Studio.

## The server and the web portal

```bash
corepack pnpm install
corepack pnpm --filter @soretoday/db start     # Postgres, sign-in and a mailbox, in Docker
cp api/.env.example api/.env
cp web/.env.example web/.env
corepack pnpm --filter @soretoday/api dev      # http://localhost:3000, MCP on /mcp
corepack pnpm --filter @soretoday/web dev      # http://localhost:5173
```

`db start` prints the publishable key; put it into both `.env` files (`SUPABASE_PUBLISHABLE_KEY`,
`VITE_SUPABASE_PUBLISHABLE_KEY`). Sign-in codes land in the local mailbox at <http://127.0.0.1:54324>.
Stop the database with `corepack pnpm --filter @soretoday/db stop`; the data stays.

This stack is for development. A server to use is the one of [SELF_HOSTING.md](SELF_HOSTING.md).

## The app

```bash
cd app
flutter pub get
flutter run
```

Without further settings the app has no server of its own: everything stays on the device, and
**Another server** takes any address. To make a server the app's own, so that people only sign in, build
it with

| `--dart-define` | What |
|---|---|
| `API_BASE_URL` | the address of the API |
| `SUPABASE_URL` | the address of the sign-in; the same one on a server from `compose.yaml` |
| `SUPABASE_ANON_KEY` | its publishable key, `auth.publishable_key` in `<server>/v1/instance` |
| `SOURCE_URL` | the source code of this build, shown under *About* |
| `SOURCE_LINK=off` | leaves that link out |
| `EXERCISE_MEDIA=off` | no stills of videos and no other pictures of exercises |

The simulator reaches `localhost` of the Mac, the Android emulator reaches it as `10.0.2.2` (allowed in
debug builds only). A phone needs `https`.

After a change of the database tables run `dart run build_runner build`; after a change of the texts
`flutter gen-l10n` and `dart tool/l10n/build_native_texts.dart`.

## Checks

```bash
scripts/verify.sh
```

It runs what the pull request will: file length, format, analysis and tests of the app, then format,
lint, types and tests of the TypeScript packages. The tests need no Docker and no network; the database
in them is Postgres inside the test process.

One part alone: `flutter test` in `app/`, or `corepack pnpm --filter @soretoday/api test`.

When a schema of the API changes, `corepack pnpm --filter @soretoday/api openapi:generate` and
`corepack pnpm --filter @soretoday/web openapi:types` write the contract and its types anew. After a
migration, `corepack pnpm --filter @soretoday/api db:codegen` does the same for the tables.

## Publish an app of your own

The name Sore Today, its logo and the ids below are not yours to publish under. Before a build leaves
your devices, change

- the ids: `APP_ID` in `app/ios/Runner.xcodeproj/project.pbxproj`, the app group
  `group.com.techcloud.soretoday` in the Swift files and entitlements, `namespace` and `applicationId` in
  `app/android/app/build.gradle.kts` with the folder of the Kotlin files, and the link scheme
  `com.techcloud.soretoday` in `Info.plist`, `AndroidManifest.xml` and `app/lib`. On the server set
  `APP_SCHEME` to your scheme, so that a sign-in with Google finds its way back;
- the name and the logo: `app/assets/brand/`, the icons made from it by `app/tool/brand/`, and
  `web/public/brand-mark.png`;
- the pages and the address people write to: `app/lib/domain/site_links.dart`,
  `app/android/app/src/main/res/values/strings.xml` and `web/src/sharing/reportLink.ts`. They
  point to soretoday.app, whose privacy policy does not speak for you;
- signing: your team in Xcode, your keystore for Android ([ANDROID.md](ANDROID.md)).

The app is under AGPL-3.0; so is what you publish from it.
