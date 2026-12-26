import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import type { TrainingProfile } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { EMPTY_DRAFT, inputOf } from '../../gyms/equipment';
import { useEquipment, useGymWrites } from '../../gyms/useGyms';
import { focusOutcome } from '../../prefs/appPrefs';
import type { FocusChoice } from '../../prefs/FocusChoices';
import { usePreferences, type SettingChanges } from '../../prefs/PreferencesProvider';
import { SETUP_KEY } from '../../start/gettingStarted';
import { useNotice } from '../../ui/Notice';
import { finishWrites, focusAnswerWrites } from './answers';
import { GYM_NAME, type Goal, type Level, type Place } from './questions';
import { around, resumeStep, setupSteps, type SetupStep } from './setupSteps';

type ProfileAnswer = { goal: Goal } | { level: Level } | { days_per_week: number };

const profileKey = ['training-profile'];

/** Goal, experience and days a week: fields of the training profile, as in the app. */
function useProfileAnswers() {
  const { api } = useAuth();
  const client = useQueryClient();
  const notice = useNotice();
  const query = useQuery({
    queryKey: profileKey,
    queryFn: () => api.get<TrainingProfile>('/v1/training-profile'),
  });
  const save = useMutation({
    mutationFn: (answer: ProfileAnswer) =>
      api.patch<TrainingProfile>('/v1/training-profile', answer),
    onSuccess: (profile) => client.setQueryData(profileKey, profile),
    onError: (error) => notice.error(error),
  });
  return { profile: query.data ?? null, save };
}

/** The gym of the place picked. Picking another place changes that gym rather than adding one. */
function usePlace() {
  const presets = useEquipment().data?.presets;
  const { save, choose } = useGymWrites();
  const [made, setMade] = useState<{ id: string; place: Place } | null>(null);
  const pick = async (place: Place) => {
    const equipment = presets?.find(({ id }) => id === place)?.equipment ?? [];
    const draft = { ...EMPTY_DRAFT, name: GYM_NAME[place], items: new Set(equipment) };
    const gym = await save.mutateAsync({ id: made?.id ?? null, input: inputOf(draft) });
    setMade({ id: gym.id, place });
    await choose.mutateAsync({ gym_id: gym.id });
  };
  return {
    place: made?.place ?? null,
    pick,
    busy: presets === undefined || save.isPending || choose.isPending,
  };
}

/**
 * Moves through the first start; each answer is kept as it is given, with the step it is at. Run
 * `again`, the step is not kept: every other device would open the first start in the middle.
 */
export function useSetup(leftAt: string | null, again = false) {
  const { prefs, update } = usePreferences();
  const [step, setStep] = useState<SetupStep>(() => resumeStep(leftAt, focusOutcome(prefs)));
  const [focus, setFocus] = useState<FocusChoice | null>(() =>
    step === 'focus' && !again ? null : { focus: prefs.focus, wellness: prefs.wellnessEnabled },
  );
  const answers = useProfileAnswers();
  const place = usePlace();
  const steps = setupSteps(
    focus ? focusOutcome({ focus: focus.focus, wellnessEnabled: focus.wellness }) : 'workouts',
  );
  const { back, next, number } = around(steps, step);

  const finish = (changes: SettingChanges = {}) => update(finishWrites(changes));
  const go = (to: SetupStep, changes: SettingChanges = {}) => {
    setStep(to);
    const writes = again ? changes : { ...changes, [SETUP_KEY.step]: to };
    if (Object.keys(writes).length > 0) void update(writes);
  };
  return {
    step,
    number,
    count: steps.length,
    back: back && (() => go(back)),
    /** Keeps what was answered and goes on; the last step has none after it. */
    next: next && ((changes?: SettingChanges) => go(next, changes)),
    finish,
    focus,
    setFocus,
    focusAnswer: focus && focusAnswerWrites(focus),
    answers,
    place,
  };
}

export type Setup = ReturnType<typeof useSetup>;
