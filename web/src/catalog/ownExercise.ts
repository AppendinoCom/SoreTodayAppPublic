import type { CatalogExercise, Exercise } from '../api/types';
import { jsonEqual } from '../lib/json';
import { webLink } from '../lib/webLink';
import { t } from '../text/text';

/** The ways the app logs the sets of an exercise; one picked from a list is made in a plan. */
export const OWN_INPUT_MODES = [
  { value: 'numeric', label: t('Weight and reps') },
  { value: 'text', label: t('Load in words') },
  { value: 'time', label: t('Time') },
  { value: 'distance', label: t('Time and distance') },
] as const;

/** The own-exercise form, as its inputs hold it. */
export interface OwnExerciseForm {
  name: string;
  muscles: readonly string[];
  /** The muscles that help: half a set each in the statistics. */
  helpers: readonly string[];
  equipment: readonly string[];
  /** One of `OWN_INPUT_MODES`, or what the exercise came with. */
  inputMode: string;
  /** As typed; blank for none. */
  video: string;
}

export const blankOwnExercise: OwnExerciseForm = {
  name: '',
  muscles: [],
  helpers: [],
  equipment: [],
  inputMode: 'numeric',
  video: '',
};

/** The form of an exercise already there, to change it. */
export const ownExerciseForm = (exercise: CatalogExercise): OwnExerciseForm => ({
  name: exercise.name,
  muscles: exercise.primary_muscles,
  helpers: exercise.secondary_muscles,
  equipment: exercise.equipment,
  inputMode: exercise.input_mode ?? 'numeric',
  video: exercise.video_url ?? '',
});

/** Whether the video is left blank or is a link of the web. */
export const isVideoFine = ({ video }: OwnExerciseForm): boolean =>
  video.trim() === '' || webLink(video) !== null;

/**
 * The body of POST /v1/exercises, or with `before` of the PATCH: the name and only what was
 * changed, so the rest of the exercise stays as the app has it. A main muscle is not a helper too.
 * Null while the name is blank or the video is no link.
 */
export function ownExerciseBody(form: OwnExerciseForm, before?: OwnExerciseForm) {
  const name = form.name.trim();
  if (name === '' || !isVideoFine(form)) return null;
  const changed = (key: keyof OwnExerciseForm) =>
    before === undefined || !jsonEqual(form[key], before[key]);
  const helpers = form.helpers.filter((muscle) => !form.muscles.includes(muscle));
  return {
    name,
    ...(changed('muscles') && { primary_muscles: [...form.muscles] }),
    ...((changed('helpers') || helpers.length < form.helpers.length) && {
      secondary_muscles: helpers,
    }),
    ...(changed('equipment') && { equipment: [...form.equipment] }),
    ...(changed('inputMode') && { input_mode: form.inputMode }),
    ...(changed('video') && { video_url: webLink(form.video) }),
  };
}

/** An exercise just made as the catalog will list it: it has no pictures yet. */
export const asCatalogExercise = (exercise: Exercise): CatalogExercise => ({
  ...exercise,
  movement_id: exercise.library_id,
  thumbnail_url: null,
  image_url: null,
  animation_url: null,
  similar_exercise: null,
});

/** Every piece of equipment the catalog names, sorted. */
export const catalogEquipment = (exercises: readonly CatalogExercise[]): string[] =>
  [...new Set(exercises.flatMap(({ equipment }) => equipment))].sort((a, b) => a.localeCompare(b));

/** `ab-wheel` as Ab wheel: the library names muscles and equipment by slug. */
export const readable = (value: string) => {
  const words = value.replace(/-/g, ' ');
  return words.charAt(0).toUpperCase() + words.slice(1);
};
