import { Check } from 'lucide-react';
import type { ReadinessDetails, WellnessDay } from '../../../api/types';
import { Section } from '../../../ui/Section';
import {
  loadPenaltyLine,
  readinessParts,
  readinessSource,
  readinessSum,
  warningRows,
  type PartRow,
} from '../../../wellness/readinessText';
import { WhatIsThis } from '../../../wellness/WhatIsThis';
import { fixed } from '../../../wellness/words';
import { PartRows } from './PartRows';
import { t } from '../../../text/text';

/** A heart part this low is drawn as a warning, as in the app. */
const LOW_POINTS = 34;

function colorOf({ key, points }: PartRow): string {
  if (key === 'sleep') return 'var(--pu)';
  if (key === 'body') return 'var(--bl)';
  return points < LOW_POINTS ? 'var(--rd)' : 'var(--ac)';
}

function Warnings({ details }: { details: ReadinessDetails }) {
  if (details.warnings.length === 0) return null;
  const { warningPoints } = details;
  if (!(warningPoints > 0)) {
    return (
      <p className="flex items-start gap-2 border-t border-line py-2.5 text-sm">
        <Check size={16} className="mt-0.5 shrink-0 text-acd" aria-hidden />
        <span>
          {t('No warnings')}
          <span className="block text-[13px] text-mu">
            {t(
              'Breathing, temperature and SpO₂ stayed in your normal range. Warnings only ever take points off.',
            )}
          </span>
        </span>
      </p>
    );
  }
  return (
    <ul className="border-t border-line" aria-label={t('Warnings')}>
      {warningRows(details).map((warning) => (
        <li
          key={warning.key}
          className="flex items-baseline gap-4 border-b border-line py-2 text-sm last:border-b-0"
        >
          <span className="min-w-0 flex-1">
            {warning.title}
            <span className="ml-2 text-xs text-mu">{warning.normal}</span>
          </span>
          <span className={warning.points > 0 ? 'font-semibold tabular-nums text-am' : 'text-mu'}>
            {warning.points > 0 ? `–${fixed(warning.points)}` : '0'}
          </span>
        </li>
      ))}
    </ul>
  );
}

/** What went into the day's Readiness: its parts, the warnings and what they took off. */
export function ReadinessSection({ day }: { day: WellnessDay }) {
  const details = day.scores?.readinessDetails;
  const score = day.scores?.readiness;
  if (!details || score == null) return null;
  const penalty = loadPenaltyLine(details);
  return (
    <Section title={t('Readiness')} meta={readinessSource(details)}>
      <PartRows
        parts={readinessParts(details, day)}
        color={colorOf}
        sum={readinessSum(details)}
        score={score}
      />
      {penalty && <p className="pb-2.5 text-[13px] text-mu">{penalty}</p>}
      <Warnings details={details} />
      <WhatIsThis of="readiness" />
    </Section>
  );
}
