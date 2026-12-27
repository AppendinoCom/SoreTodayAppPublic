<p align="center">
  <a href="https://www.soretoday.app"><img src="docs/pictures/banner.webp" alt="Sore Today, the gym log that plans with you: a workout and the muscle recovery map on two phones"></a>
</p>

# Sore Today

**What Hevy, Fitbod and Bevel do, in one app.** For people who train and for the coaches who train
them, on iPhone, Apple Watch, Android and the web.

**Website: [www.soretoday.app](https://www.soretoday.app)**

<p>
  <a href="https://testflight.apple.com/join/SrQzkBGp"><img src="docs/pictures/get-testflight.webp" width="180" alt="Get the iPhone beta on TestFlight"></a>
  <a href="https://www.soretoday.app"><img src="docs/pictures/get-google-play.webp" width="180" alt="Coming to Google Play"></a>
</p>

| | What Sore Today does |
|---|---|
| **Log workouts**, as in Hevy | Sets, reps, weight and RIR or RPE, warm-ups, drop sets and supersets, a rest timer, a plate calculator, records, more than 1,300 exercises |
| **Get a workout made for today**, as in Fitbod | From the muscles that have recovered, your goal and the equipment of the gym you are in, with a map of what is still sore |
| **Know how ready you are**, as in Bevel | Readiness, sleep and strain from Apple Health or Health Connect |
| **Follow a program** | Weeks, deloads and progression; the next weight comes from your last workout |
| **Coach** | Clients beside your own training: give them programs, plan their days, leave notes, see who trained and who missed a day |
| **Do cardio** | Guided intervals with heart rate zones, and GPS outside |
| **Connect an assistant or your own code** | An MCP server and an open API |

The app also works alone, with everything on the phone and no account. It imports your history from
Hevy, Strong, FitNotes and Fitbod.

## What it looks like

### iPhone

<p>
  <img src="docs/pictures/iphone-workout.webp" width="24%" alt="A workout on an iPhone: bench press sets, the weight suggested for the next one and a rest timer">
  <img src="docs/pictures/iphone-recovery.webp" width="24%" alt="The muscle recovery map: quads, hamstrings and glutes still recovering, the upper body fresh">
  <img src="docs/pictures/iphone-smart-workout.webp" width="24%" alt="A Smart workout for the upper body: six exercises with sets and weights">
  <img src="docs/pictures/iphone-program.webp" width="24%" alt="A program in week 8, two of four days done, then a deload week">
</p>

### Apple Watch

<p>
  <img src="docs/pictures/watch-today.webp" width="24%" alt="The day on an Apple Watch: Upper B, week 8, six exercises, and a Start button">
  <img src="docs/pictures/watch-set.webp" width="24%" alt="A set on the watch: bench press, 80 kg for 6 suggested, 77.5 kg for 8 last time, heart rate 118">
  <img src="docs/pictures/watch-reps.webp" width="24%" alt="Reps and weight of the set, turned with the crown">
  <img src="docs/pictures/watch-rest.webp" width="24%" alt="The rest timer at 1:42 and the set that comes next">
</p>

### Android

<p>
  <img src="docs/pictures/android-progress.webp" width="24%" alt="Progress over four weeks: more weight or reps on 12 of 15 muscles">
  <img src="docs/pictures/android-today.webp" width="24%" alt="Today: readiness, sore muscles and the workout that is up next">
  <img src="docs/pictures/android-cardio.webp" width="24%" alt="A guided treadmill run: work round 4 of 6, heart rate 160 in zone 4">
  <img src="docs/pictures/android-wellness.webp" width="24%" alt="Wellness: readiness 88, sleep 99, strain 62">
</p>

### Web portal

Every set of an exercise, its records and how to do it:

<img src="docs/pictures/web-exercise.webp" alt="The bench press on the web portal: best set, estimated 1RM over 12 weeks, a drawing and the steps">

A coach's clients, with made-up people:

<img src="docs/pictures/web-clients.webp" alt="A coach's list of four clients: last workout, sessions done this week, records and program">

## What is in this repository

The app, the web portal and the server that keeps them in step. You can run the server yourself.

| Folder | What it is |
|---|---|
| `app/` | the app (Flutter), with its Apple Watch app and widgets |
| `web/` | the web portal (React, Vite) |
| `api/` | the API (TypeScript, Fastify): sync, REST, sign-in for connected apps |
| `mcp/` | the MCP server; it runs inside the API |
| `db/` | the database: Postgres with row-level security, as migrations |
| `deploy/`, `compose.yaml` | a server of your own |
| `docs/` | how it works and why |

## Start a server

You need Docker with Compose 2.24 or newer, a few GB of free disk and a few minutes for the first build.

```bash
git clone https://github.com/AppendinoCom/SoreTodayAppPublic.git
```

```bash
cd SoreTodayAppPublic
```

```bash
docker compose up --detach --build
```

Open <http://localhost:8080>, type your e-mail address and press **Send sign-in code**. A new server
sends no mail, so ask it for the code:

```bash
docker compose exec api sign-in-code you@example.com
```

Type the six digits and you are in. The account is made with the first code; the same command signs
you in on every other device.

There is nothing to fill in. The server makes its own passwords and keys on the first start and
answers only on this computer until you say otherwise.

## Make it reachable

The phone app needs `https`, so a server for your phone needs a name of its own. Copy the settings and
edit the first section, for a domain or for a proxy or tunnel you already have:

```bash
cp .env.example .env
```

```bash
docker compose up --detach --build
```

Before you open it to the internet, make your account and set `SIGN_UPS_CLOSED=true`.
[docs/SELF_HOSTING.md](docs/SELF_HOSTING.md) has mail, other ways to sign in, updates to Postgres and
what to do when something does not work.

## Connect the app

In the Sore Today app: **Profile → Account → Where your data lives → Another server**, and type the
address of your server. The app shows the server's name; confirm it and sign in with a code. What is
on the phone goes to your account and stays on the phone too.

## Connect an assistant

Any assistant that speaks MCP can read your training, plan it and log sets. Give it the address

```
https://<your server>/mcp
```

It opens your server in the browser and you decide whether it may change things or only read. The
steps for each assistant are in the web portal under **Connect AI**. An assistant that runs in the
cloud reaches only a server that is on the internet; one on this computer also reaches
`http://localhost:8080/mcp`. The tools are in [docs/MCP.md](docs/MCP.md).

## Back up, update, remove

A backup is one file with everything on the server. Keep it on another machine:

```bash
deploy/backup.sh
```

```bash
deploy/restore.sh backups/<file>
```

An update brings the tables up to date by itself. Make a backup first:

```bash
git pull
```

```bash
docker compose up --detach --build
```

This removes the server **with all its data**:

```bash
docker compose down --volumes --rmi local
```

## Work on the code

[docs/LOCAL_DEV.md](docs/LOCAL_DEV.md) gets the parts running for development and builds the app against
your server. [CONTRIBUTING.md](CONTRIBUTING.md) says what a change needs.

## Pictures of the exercises

The app in the stores and our web portal have drawings of the exercises, as in the picture of the bench
press above, and more ready-made programs. Neither is in this repository. Here an exercise shows the
still of its YouTube video, or a plain tile. Pictures from an exercise dataset
can be turned on; they belong to Gym visual and neither this licence nor the dataset's covers them.
The right to use them is for whoever turns them on to arrange:
[docs/EXERCISE_PICTURES.md](docs/EXERCISE_PICTURES.md).

## Licence

The code is under the [GNU Affero General Public License, version 3](LICENSE). If people use your
changed version over a network, offer them its source: set `SOURCE_URL` and the web portal shows the
link. Work of others in this repository is listed in [NOTICE.md](NOTICE.md).

The name Sore Today, its logo and the pictures in `docs/pictures/` are not part of the licence. An app you publish needs a name, a logo
and an id of its own ([how](docs/LOCAL_DEV.md#publish-an-app-of-your-own)).

Hevy, Fitbod, Bevel and the other apps named here belong to their owners. Sore Today is not connected
with them.
