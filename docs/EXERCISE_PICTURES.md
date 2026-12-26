# Pictures of the exercises

Out of the box an exercise shows the still of its YouTube video. An exercise without one shows a plain
tile. Your own photo of an exercise comes before both.

## The pictures of the dataset

The names, muscles and equipment of the exercise library come from
[exercises-dataset](https://github.com/hasaneyldrm/exercises-dataset), which is under the MIT licence.
The dataset also has a still and a short animation of each exercise. Those are **not** under that
licence, and not under ours: they are © [Gym visual](https://gymvisual.com). The right to use them is a
matter between Gym visual and whoever turns them on, for a server or for a build of the app. Read
[their terms](https://gymvisual.com/content/3-terms-and-conditions-of-use) first.

That is why they are off, and why no picture is in this repository or in a Docker image. Turned on, the
app and the portal load each picture from the dataset's repository when they show it, with
"© Gym visual" beside it.

**On a server:** `EXERCISE_PICTURES=dataset` in `.env`, then `docker compose up --detach --build`.

**In a build of the app or the portal:**

```bash
node scripts/exercise-pictures.mjs
```

It writes `app/assets/library/exercise_media.json`, the list of which picture belongs to which exercise;
git ignores the file. Delete it and build again to turn the pictures off.

An exercise with a video keeps the still of the video.

## No pictures at all

`flutter build … --dart-define=EXERCISE_MEDIA=off` leaves out the stills of YouTube videos and the
pictures of the dataset. The links to the videos stay.
