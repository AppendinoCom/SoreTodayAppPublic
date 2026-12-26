import type { WeekPlanItem } from '../api/types';
import { t } from '../text/text';

/** The words for how a planned item stands; the API says how it does. */
const STATUS: Partial<Record<WeekPlanItem['status'], string>> = {
  done: t('Done'),
  missed: t('Missed'),
  skipped: t('Skipped'),
};

/** Done, missed or skipped; a rest day is only rested, and what is ahead says nothing. */
export const statusText = ({ kind, status }: Pick<WeekPlanItem, 'kind' | 'status'>) =>
  kind === 'rest' && status !== 'skipped' ? null : (STATUS[status] ?? null);
