#!/usr/bin/env node
/* global AbortSignal, console, fetch, process, URL */
/**
 * Turns the pictures of the exercise dataset on for the app and the web built from this folder
 * (docs/EXERCISE_PICTURES.md). It writes which picture belongs to which library exercise into
 * app/assets/library/exercise_media.json; delete that file to turn them off. No picture is
 * downloaded here: the app and the web load each one from the dataset's repository when they show it.
 *
 * The pictures are © Gym visual and no licence in this repository covers them. The right to use them
 * is yours to arrange: https://gymvisual.com/content/3-terms-and-conditions-of-use
 *
 *   node scripts/exercise-pictures.mjs               reads the dataset's list from GitHub
 *   node scripts/exercise-pictures.mjs <file.json>   reads a copy of data/exercises.json you have
 */
import { readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

/** The commit of the dataset, so that a picture never changes under an exercise. */
const REVISION = '7455efae41b330c265e7cd4b78dfa848e7ce5ebd';
const LIST = `https://raw.githubusercontent.com/hasaneyldrm/exercises-dataset/${REVISION}/data/exercises.json`;

/** The dataset's own mix-ups: the exercise on the left is shown by the picture of the right one. */
const CORRECTIONS = { '0603': '2318' };

const library = new URL('../app/assets/library/exercises.json', import.meta.url);
const target = new URL('../app/assets/library/exercise_media.json', import.meta.url);

async function readList(path) {
  if (path !== undefined) return JSON.parse(await readFile(path, 'utf8'));
  const response = await fetch(LIST, { signal: AbortSignal.timeout(120_000) });
  if (!response.ok) throw new Error(`${LIST} answered ${response.status}`);
  return response.json();
}

/** `0001-2gPfomN` of `images/0001-2gPfomN.jpg`; null for a file of another kind or place. */
const stemOf = (file, folder, extension) =>
  new RegExp(`^${folder}/([0-9A-Za-z_-]{1,64})\\.${extension}$`).exec(file ?? '')?.[1] ?? null;

function stemsOf(list) {
  if (!Array.isArray(list)) throw new Error('The list of the dataset is not a list of exercises.');
  const stems = new Map();
  for (const { id, image, gif_url: animation } of list) {
    const still = stemOf(image, 'images', 'jpg');
    if (still !== null && still === stemOf(animation, 'videos', 'gif')) stems.set(id, still);
  }
  return stems;
}

const stems = stemsOf(await readList(process.argv[2]));
const { exercises } = JSON.parse(await readFile(library, 'utf8'));
const files = {};
for (const { id } of exercises) {
  const stem = stems.get(CORRECTIONS[id] ?? id);
  if (stem !== undefined) files[id] = stem;
}
const count = Object.keys(files).length;
if (count === 0) throw new Error('No exercise of the library has a picture in that list.');

await writeFile(target, `${JSON.stringify({ revision: REVISION, files })}\n`);
console.log(`${count} of ${exercises.length} exercises have a picture: ${fileURLToPath(target)}`);
console.log('The pictures are © Gym visual. The right to use them is yours to arrange.');
