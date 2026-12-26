import type { TrainingProfile } from '../../api/types';
import { t } from '../../text/text';

export const GOALS = [
  { value: '', label: t('Not set') },
  { value: 'buildMuscle', label: t('Build muscle') },
  { value: 'getStronger', label: t('Get stronger') },
  { value: 'loseFat', label: t('Lose fat') },
  { value: 'generalFitness', label: t('General fitness') },
];
export const LEVELS = [
  { value: '', label: t('Not set') },
  { value: 'beginner', label: t('Beginner') },
  { value: 'intermediate', label: t('Intermediate') },
  { value: 'advanced', label: t('Advanced') },
];
export const SPLITS = [
  { value: '', label: t('Not set') },
  { value: 'auto', label: t('Auto (from days per week)') },
  { value: 'fullBody', label: t('Full body') },
  { value: 'upperLower', label: t('Upper / lower') },
  { value: 'pushPullLegs', label: t('Push / pull / legs') },
];
export const VARIETY = [
  { value: '', label: t('Not set') },
  { value: 'low', label: t('Low') },
  { value: 'medium', label: t('Medium') },
  { value: 'high', label: t('High') },
];
export const RIR = [
  { value: '', label: t('Follow app default') },
  { value: 'true', label: t('Ask for RIR') },
  { value: 'false', label: t('Do not ask') },
];

export interface FormState {
  goal: string;
  level: string;
  days: string;
  minutes: string;
  split: string;
  rir: string;
  variety: string;
}

export function formOf(profile: TrainingProfile): FormState {
  return {
    goal: profile.goal ?? '',
    level: profile.level ?? '',
    days: profile.days_per_week === null ? '' : String(profile.days_per_week),
    minutes: profile.session_minutes === null ? '' : String(profile.session_minutes),
    split: profile.split ?? '',
    rir: profile.prescribe_rir === null ? '' : String(profile.prescribe_rir),
    variety: profile.variety ?? '',
  };
}

export function bodyOf(form: FormState): Record<string, unknown> {
  const days = form.days.trim() === '' ? null : Number(form.days);
  const minutes = form.minutes.trim() === '' ? null : Number(form.minutes);
  return {
    goal: form.goal || null,
    level: form.level || null,
    days_per_week: days,
    session_minutes: minutes,
    split: form.split || null,
    prescribe_rir: form.rir === '' ? null : form.rir === 'true',
    variety: form.variety || null,
  };
}

export function labelOf(
  options: Array<{ value: string; label: string }>,
  value: string | null,
): string {
  return options.find((option) => option.value === (value ?? ''))?.label ?? t('Not set');
}

export const profileIsEmpty = (profile: TrainingProfile): boolean =>
  profile.goal === null &&
  profile.level === null &&
  profile.days_per_week === null &&
  profile.session_minutes === null &&
  profile.split === null &&
  profile.prescribe_rir === null &&
  profile.variety === null;
