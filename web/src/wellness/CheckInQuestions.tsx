import { Heart, Plus } from 'lucide-react';
import { useState } from 'react';
import { TextField } from '../ui/Fields';
import {
  hrvOf,
  restingHrOf,
  withoutNight,
  type CheckInDraft,
  type CheckInQuestions,
} from './checkInDraft';
import { isWithin, LIMITS, nightMinutes } from './checkInRules';
import { RatingRow } from './RatingRow';
import { durationText } from './words';
import { t } from '../text/text';

interface PartProps {
  draft: CheckInDraft;
  onChange: (change: Partial<CheckInDraft>) => void;
}

/** Last night: bedtime, wake time, the time between, and how well. */
export function NightQuestions({ draft, onChange }: PartProps) {
  const { bedtime, wakeTime } = draft;
  const length = nightMinutes(draft);
  return (
    <section aria-label={t('Last night')} className="space-y-3 border-b border-line pb-5">
      <header className="flex min-h-8 items-center justify-between">
        <h3 className="text-[15px] font-semibold lg:text-sm">{t('Last night')}</h3>
        {(bedtime || wakeTime) && (
          <button
            type="button"
            className="link text-[13px]"
            onClick={() => onChange(withoutNight(draft))}
          >
            {t('Clear')}
          </button>
        )}
      </header>
      <div className="grid grid-cols-2 gap-3">
        <TextField
          type="time"
          label={t('Bedtime')}
          value={bedtime}
          onChange={(event) => onChange({ bedtime: event.target.value })}
        />
        <TextField
          type="time"
          label={t('Wake time')}
          value={wakeTime}
          onChange={(event) => onChange({ wakeTime: event.target.value })}
        />
      </div>
      <p className="text-[13px] text-mu">
        {length === null
          ? t('No watch night: add when you slept, or leave it.')
          : t('{duration} in bed', { duration: durationText(length) })}
      </p>
      {length !== null && (
        <RatingRow
          label={t('Sleep quality')}
          ends={[t('1 poor'), t('5 great')]}
          value={draft.sleepQuality}
          onChange={(sleepQuality) => onChange({ sleepQuality })}
        />
      )}
    </section>
  );
}

/** The three answers every check-in has. */
export function Feelings({ draft, onChange }: PartProps) {
  return (
    <>
      <RatingRow
        label={t('Soreness')}
        ends={[t('1 none'), t('5 very sore')]}
        value={draft.soreness}
        onChange={(soreness) => onChange({ soreness })}
      />
      <RatingRow
        label={t('Rested')}
        question={t('How rested do you feel?')}
        ends={[t('1 drained'), t('5 fresh')]}
        value={draft.rested}
        onChange={(rested) => onChange({ rested })}
      />
      <RatingRow
        label={t('Stress')}
        ends={[t('1 calm'), t('5 very stressed')]}
        value={draft.stress}
        onChange={(stress) => onChange({ stress })}
      />
    </>
  );
}

function HeartField({
  label,
  text,
  value,
  limits,
  onChange,
}: {
  label: string;
  text: string;
  value: number | undefined;
  limits: { min: number; max: number };
  onChange: (text: string) => void;
}) {
  const isOut = value !== undefined && !(isWithin(value, limits) && !Number.isNaN(value));
  return (
    <TextField
      label={label}
      inputMode="decimal"
      value={text}
      aria-invalid={isOut}
      hint={isOut ? t('{min} to {max}', { min: limits.min, max: limits.max }) : undefined}
      onChange={(event) => onChange(event.target.value)}
    />
  );
}

/** The typed resting heart rate and HRV, folded away until they are wanted. */
export function HeartQuestions({ draft, onChange, asks }: PartProps & { asks: CheckInQuestions }) {
  const [isOpen, setIsOpen] = useState(draft.restingHr !== '' || draft.hrv !== '');
  if (!isOpen) {
    return (
      <button
        type="button"
        className="flex w-full items-center gap-2.5 border-t border-line pt-4 text-left text-sm"
        onClick={() => setIsOpen(true)}
      >
        <Heart size={16} className="text-mu" aria-hidden />
        <span className="flex-1">{t('Resting heart rate or HRV')}</span>
        <span className="text-mu">{t('optional')}</span>
        <Plus size={16} className="text-mu" aria-hidden />
      </button>
    );
  }
  return (
    <div className="grid grid-cols-2 gap-3 border-t border-line pt-4">
      {asks.restingHr && (
        <HeartField
          label={t('Resting heart rate, bpm')}
          text={draft.restingHr}
          value={restingHrOf(draft)}
          limits={LIMITS.restingHr}
          onChange={(restingHr) => onChange({ restingHr })}
        />
      )}
      {asks.hrv && (
        <HeartField
          label={t('HRV, ms')}
          text={draft.hrv}
          value={hrvOf(draft)}
          limits={LIMITS.hrv}
          onChange={(hrv) => onChange({ hrv })}
        />
      )}
    </div>
  );
}
