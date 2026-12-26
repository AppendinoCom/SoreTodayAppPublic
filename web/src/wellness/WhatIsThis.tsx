import { QuietFold } from '../ui/QuietFold';
import { t } from '../text/text';

/** What each number of Wellness is, in the app's words (`rdInfo`, `slInfo`, `wlStrainInfo`…). */
const ABOUT = {
  readiness: t(
    'Readiness says how recovered your body is this morning against your own normal, from 1 to 100: heart rate variability, night heart rate, last night’s Sleep score and your check-in, each weighted. Breathing, temperature and SpO₂ outside your normal take points off; it is never medical advice.',
  ),
  sleep: t(
    'Sleep scores your main sleep out of 100 against the sleep you needed: time asleep, efficiency, awakenings, deep and REM sleep, how far your heart rate fell and how close you went to bed to your usual time. A night you log in the check-in is scored from its length, your quality answer and your bedtime.',
  ),
  strain: t(
    'Strain is the day’s training in load points: 3 for each working set, 1.5 for an easy one, and each cardio minute by its heart-rate zone. It is scaled to your own usual training day, so for most lifters a day like it reads as about 60.',
  ),
  load: t(
    'Training load is the last 7 days of load points against your usual week, the last 6 weeks ÷ 6. It describes the week; it does not predict anything.',
  ),
  age: t(
    'Your calendar age plus a few years for each habit: sleep, resting heart rate, HRV for your age, minutes of training, days of lifting and check-in stress, held within 12 years either way. It is an estimate from your habits of the last weeks, not a measurement.',
  ),
} as const;

export function WhatIsThis({ of }: { of: keyof typeof ABOUT }) {
  return (
    <QuietFold label={t('What is this?')} className="mt-2">
      <p className="max-w-[68ch] pt-1.5 text-[13px] text-mu">{ABOUT[of]}</p>
    </QuietFold>
  );
}
