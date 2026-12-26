import type { EnergyDetails } from '../api/types';
import { formatTime } from '../lib/format';
import { cn } from '../ui/cn';
import { QuietFold } from '../ui/QuietFold';
import { Section } from '../ui/Section';
import { SectionCard } from '../ui/States';
import { energyAt, energyCaption, energyParts, energyTonight } from './energy';
import { useNow } from './useNow';
import { fixed } from './words';
import { t } from '../text/text';

/** The app's *i* of Energy: what it starts at, what took points off and how tonight is counted. */
function HowItWorks({
  energy,
  readiness,
  value,
  countsPlan,
}: {
  energy: EnergyDetails;
  readiness: number;
  /** The estimate now. */
  value: number;
  countsPlan: boolean;
}) {
  const now = useNow();
  const lines = [
    { name: t('Readiness this morning'), why: t('The start'), amount: String(readiness) },
    ...energyParts(energy, now).map(({ points, ...part }) => ({
      ...part,
      amount: points > 0 ? `−${fixed(points)}` : '0',
    })),
    {
      name: t('Now, {time}', { time: formatTime(now.toISOString()) }),
      why: null,
      amount: `= ${value}`,
    },
  ];
  return (
    <QuietFold label={t('How it is worked out')} className="mt-1.5">
      <div className="pt-1.5 text-[13px]">
        <ul>
          {lines.map(({ name, why, amount }) => (
            <li
              key={name}
              className="flex items-baseline gap-3 border-b border-divider py-2 lg:border-line"
            >
              <span className="min-w-0 flex-1">
                {name}
                {why && <span className="block text-xs text-mu">{why}</span>}
              </span>
              <span className="shrink-0 font-semibold tabular-nums">{amount}</span>
            </li>
          ))}
        </ul>
        <p className="pt-2 text-mu">
          {energyTonight(energy, countsPlan)} {t('An estimate, not a measurement.')}
        </p>
      </div>
    </QuietFold>
  );
}

/**
 * Energy right now, read from the course the phone wrote for today, and where the plan would leave
 * it by tonight. An estimate, and called one.
 */
export function EnergySection({
  energy,
  readiness,
  countsPlan,
  isCard = false,
}: {
  energy: EnergyDetails;
  readiness: number;
  countsPlan: boolean;
  /** Among the cards of the Wellness Home rather than the sections of a day. */
  isCard?: boolean;
}) {
  const now = energyAt(energy, useNow());
  if (now === null) return null;
  const { tonight } = energy;
  const estimate = (
    <>
      <p className={cn('flex items-baseline gap-2 text-sm', !isCard && 'pt-3')}>
        <span className="text-[19px] font-semibold tabular-nums lg:text-figure">{now}</span>
        <span className="text-mu">{t('now')}</span>
        {tonight != null && (
          <span className="ml-auto text-mu">
            <span className="mr-1.5 text-[15px] font-semibold tabular-nums">{tonight}</span>
            {t('by tonight')}
          </span>
        )}
      </p>
      <div className="relative my-2 h-2 rounded-full bg-seg" aria-hidden>
        <span className="block h-full rounded-full bg-ac" style={{ width: `${now}%` }} />
        {tonight != null && (
          <span
            className="absolute -inset-y-1 w-[2px] rounded-full bg-tx"
            style={{ left: `${Math.min(99, tonight)}%` }}
          />
        )}
      </div>
      <p className="text-[13px] text-mu">{energyCaption(energy, readiness, countsPlan)}</p>
      <HowItWorks {...{ energy, readiness, countsPlan }} value={now} />
    </>
  );
  return isCard ? (
    <SectionCard
      title={t('Energy')}
      actions={<span className="text-secondary text-mu">{t('Estimate')}</span>}
    >
      {estimate}
    </SectionCard>
  ) : (
    <Section title={t('Energy')} meta={t('Estimate')}>
      {estimate}
    </Section>
  );
}
