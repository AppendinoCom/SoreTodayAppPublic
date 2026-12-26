import type { ReactNode } from 'react';
import type { SleepDetails, WellnessDay } from '../../../api/types';
import { formatMonthDay } from '../../../lib/format';
import { Section } from '../../../ui/Section';
import {
  bankLine,
  bankNightsOf,
  missingParts,
  neededRows,
  nightSpan,
  sleepParts,
  sleepSum,
} from '../../../wellness/sleepText';
import { sleepMinutesOf } from '../../../wellness/wellnessMath';
import { WhatIsThis } from '../../../wellness/WhatIsThis';
import { durationText } from '../../../wellness/words';
import { BankNights } from './BankNights';
import { PartRows } from './PartRows';
import { StageBar } from './StageBar';
import { t } from '../../../text/text';

function Contributors({ day, details }: { day: WellnessDay; details: SleepDetails }) {
  const score = day.scores?.sleep;
  if (score == null || !details.parts) return null;
  const missing = missingParts(details);
  return (
    <>
      <PartRows
        parts={sleepParts(details, day)}
        color={() => 'var(--pu)'}
        sum={sleepSum(details)}
        score={score}
      />
      {missing && <p className="pb-2.5 text-[13px] text-mu">{missing}</p>}
      {details.logged && (
        <p className="pb-2.5 text-[13px] text-mu">
          {t(
            'No stages, efficiency or heart rate dip without a watch or ring. A night your watch records always replaces the one you logged.',
          )}
        </p>
      )}
    </>
  );
}

const Fact = ({ children }: { children: ReactNode }) => (
  <p className="flex items-baseline justify-between gap-4 border-t border-line py-2.5 text-sm">
    {children}
  </p>
);

/** The sleep bank and what the night after needs. */
function Needed({
  details,
  day,
  isToday,
}: {
  details: SleepDetails;
  day: string;
  isToday: boolean;
}) {
  return (
    <>
      <Fact>
        <span>{t('Sleep bank')}</span>
        <span className="text-right text-mu">{bankLine(details.bank)}</span>
      </Fact>
      <BankNights nights={bankNightsOf(details, day)} />
      <Fact>
        <span>
          {isToday
            ? t('Sleep needed tonight')
            : t('Sleep needed after {day}', { day: formatMonthDay(day) })}
        </span>
        <span className="font-semibold tabular-nums">{durationText(details.tonight.needed)}</span>
      </Fact>
      <ul className="pb-1 text-[13px] text-mu">
        {neededRows(details).map((row) => (
          <li key={row.key} className="flex items-baseline justify-between gap-4 py-0.5">
            <span>
              {row.name}
              {row.note && <span className="ml-2 text-xs">{row.note}</span>}
            </span>
            <span className="tabular-nums">{row.value}</span>
          </li>
        ))}
      </ul>
    </>
  );
}

/** The night that ended on the day: how long, its stages, what the score is made of, the bank. */
export function SleepSection({
  day,
  isToday,
  showsScores,
}: {
  day: WellnessDay;
  isToday: boolean;
  showsScores: boolean;
}) {
  const details = day.scores?.sleepDetails;
  const asleep = sleepMinutesOf(day) ?? details?.asleep ?? null;
  if (asleep === null) return null;
  return (
    <Section title={t('Sleep')} meta={nightSpan(day)}>
      <p className="pb-1 pt-3 text-sm">
        <span className="text-[19px] font-semibold tabular-nums lg:text-figure">
          {durationText(asleep)}
        </span>
        <span className="ml-2 text-mu">
          {details?.logged ? t('in bed') : t('asleep')}
          {details?.needed != null &&
            ` · ${t('{duration} needed', { duration: durationText(details.needed) })}`}
        </span>
      </p>
      <StageBar night={day.values.sleep} />
      {details && showsScores && <Contributors day={day} details={details} />}
      {details && <Needed details={details} day={day.day} isToday={isToday} />}
      <WhatIsThis of="sleep" />
    </Section>
  );
}
