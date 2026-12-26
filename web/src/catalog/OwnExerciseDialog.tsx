import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import type { Exercise } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { SelectField, TextField } from '../ui/Fields';
import { MultiSelect, type ManyGroup } from '../ui/MultiSelect';
import { useNotice } from '../ui/Notice';
import { Modal } from '../ui/Overlay';
import { MUSCLES_BY_REGION } from './muscles';
import {
  catalogEquipment,
  isVideoFine,
  OWN_INPUT_MODES,
  ownExerciseBody,
  readable,
  type OwnExerciseForm,
} from './ownExercise';
import { equipmentWord, muscleWord, regionWord } from './shownWords';
import { useExerciseCatalog } from './useExerciseCatalog';
import { t } from '../text/text';

type Body = NonNullable<ReturnType<typeof ownExerciseBody>>;

/** What the pages of a workout call its exercises comes with the workout. */
const SHOWS_NAMES = [['live-workout'], ['running-workout'], ['workout'], ['workouts']];

function useSaveExercise(id: string | undefined, onSaved: (exercise: Exercise) => void) {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (body: Body) =>
      id === undefined
        ? api.post<Exercise>('/v1/exercises', body)
        : api.patch<Exercise>(`/v1/exercises/${encodeURIComponent(id)}`, body),
    onSuccess: async (exercise) => {
      notice.show(id === undefined ? t('Exercise created') : t('Exercise saved'));
      for (const queryKey of [['exercise', exercise.id], ...SHOWS_NAMES])
        void queryClient.invalidateQueries({ queryKey });
      await queryClient.invalidateQueries({ queryKey: ['exercise-catalog'] });
      await queryClient.invalidateQueries({ queryKey: ['exercise-history', exercise.id] });
      onSaved(exercise);
    },
    onError: (error) => notice.error(error),
  });
}

/** Creates an exercise of the lifter's own, or changes one (`exerciseId`). */
export function OwnExerciseDialog({
  initial,
  exerciseId,
  onClose,
  onSaved,
}: {
  initial: OwnExerciseForm;
  exerciseId?: string | undefined;
  onClose: () => void;
  onSaved: (exercise: Exercise) => void;
}) {
  const save = useSaveExercise(exerciseId, onSaved);
  const [form, setForm] = useState(initial);
  const body = ownExerciseBody(form, exerciseId === undefined ? undefined : initial);
  const update = (change: Partial<OwnExerciseForm>) => setForm((old) => ({ ...old, ...change }));
  return (
    <Modal
      open
      title={exerciseId === undefined ? t('New exercise') : t('Edit exercise')}
      subtitle={
        exerciseId === undefined
          ? t('It joins your library, for routines and workouts on every device.')
          : undefined
      }
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-ghost" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button
            type="button"
            className="btn btn-primary"
            disabled={body === null || save.isPending}
            onClick={() => body && save.mutate(body)}
          >
            {save.isPending
              ? t('Saving…')
              : exerciseId === undefined
                ? t('Create exercise')
                : t('Save')}
          </button>
        </>
      }
    >
      <OwnExerciseFields form={form} onChange={update} />
    </Modal>
  );
}

/** The muscles or the equipment of an exercise, several of each. */
function NamesField({
  label,
  values,
  wordOf,
  groups,
  onChange,
}: {
  label: string;
  values: readonly string[];
  wordOf: (value: string) => string;
  groups: readonly ManyGroup[];
  onChange: (values: string[]) => void;
}) {
  return (
    <div className="min-w-0">
      <span className="label">{label}</span>
      <MultiSelect
        {...{ label, onChange }}
        all={t('None')}
        text={values.map(wordOf).join(', ')}
        groups={() => groups}
        value={values}
      />
    </div>
  );
}

const optionsOf = (values: readonly string[], wordOf: (value: string) => string) =>
  values.map((value) => ({ value, label: wordOf(value) }));

/** The app's muscles by region, with those the exercise already has under names of their own. */
function muscleChoices(own: readonly string[]): ManyGroup[] {
  const known = new Set(MUSCLES_BY_REGION.flatMap(({ muscles }) => muscles));
  const others = own.filter((muscle) => !known.has(muscle));
  return MUSCLES_BY_REGION.map(({ region, muscles }) => ({
    title: regionWord(region),
    options: optionsOf(region === 'Other' ? [...muscles, ...others] : muscles, muscleWord),
  }));
}

/** The offered ways of logging, with the one the exercise came with when it is another. */
const modeOptions = (current: string) =>
  OWN_INPUT_MODES.some((mode) => mode.value === current)
    ? OWN_INPUT_MODES
    : [...OWN_INPUT_MODES, { value: current, label: readable(current) }];

interface FieldsProps {
  form: OwnExerciseForm;
  onChange: (change: Partial<OwnExerciseForm>) => void;
}

function MuscleFields({ form, onChange }: FieldsProps) {
  const groups = muscleChoices([...form.muscles, ...form.helpers]);
  return (
    <>
      <NamesField
        label={t('Main muscles')}
        values={form.muscles}
        wordOf={muscleWord}
        groups={groups}
        onChange={(muscles) => onChange({ muscles })}
      />
      <NamesField
        label={t('Also works')}
        values={form.helpers}
        wordOf={muscleWord}
        groups={groups}
        onChange={(helpers) => onChange({ helpers })}
      />
    </>
  );
}

function OwnExerciseFields({ form, onChange }: FieldsProps) {
  const { exercises } = useExerciseCatalog();
  const equipment = [...new Set([...catalogEquipment(exercises), ...form.equipment])];
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      <TextField
        label={t('Name')}
        className="sm:col-span-2"
        value={form.name}
        maxLength={500}
        autoFocus
        onChange={(event) => onChange({ name: event.target.value })}
      />
      <MuscleFields form={form} onChange={onChange} />
      <NamesField
        label={t('Equipment')}
        values={form.equipment}
        wordOf={equipmentWord}
        groups={[{ options: optionsOf(equipment, equipmentWord) }]}
        onChange={(picked) => onChange({ equipment: picked })}
      />
      <SelectField
        label={t('Logged as')}
        value={form.inputMode}
        onChange={(event) => onChange({ inputMode: event.target.value })}
        options={modeOptions(form.inputMode)}
      />
      <TextField
        label={t('Video link')}
        className="sm:col-span-2"
        inputMode="url"
        autoComplete="off"
        maxLength={2000}
        placeholder={t('YouTube link (optional)')}
        value={form.video}
        aria-invalid={!isVideoFine(form)}
        hint={isVideoFine(form) ? undefined : t('This does not look like a link')}
        onChange={(event) => onChange({ video: event.target.value })}
      />
    </div>
  );
}
