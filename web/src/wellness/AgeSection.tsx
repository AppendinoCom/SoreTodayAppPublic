import { Link } from 'react-router-dom';
import type { AgeDetails } from '../api/types';
import { Section } from '../ui/Section';
import {
  builtFrom,
  factorInput,
  factorName,
  factorNeeds,
  gapText,
  sumText,
  tooLittle,
} from './ageText';
import { WhatIsThis } from './WhatIsThis';
import { fixed, signed } from './words';
import { rich } from '../text/rich';
import { t } from '../text/text';

/** Years the scale reaches either way, the most the estimate may differ. */
const MOST = 12;

function Scale({ age, estimate }: { age: number; estimate: number }) {
  const at = Math.min(1, Math.max(0, (estimate - age) / (2 * MOST) + 0.5)) * 100;
  const color = estimate <= age ? 'var(--ac)' : 'var(--am)';
  return (
    <div className="pt-3" aria-hidden>
      <div className="relative h-2 rounded-full bg-seg">
        <span
          className="absolute inset-y-0"
          style={{
            left: `${Math.min(at, 50)}%`,
            width: `${Math.abs(at - 50)}%`,
            background: color,
          }}
        />
        <span className="absolute -inset-y-1 left-1/2 w-[2px] bg-tx" />
        <span
          className="absolute top-1/2 h-3.5 w-3.5 -translate-x-1/2 -translate-y-1/2 rounded-full border-2 bg-page"
          style={{ left: `${at}%`, borderColor: color }}
        />
      </div>
      <p className="mt-1.5 flex justify-between text-xs tabular-nums text-mu">
        <span>{age - MOST}</span>
        <span>{t('your age {age}', { age })}</span>
        <span>{age + MOST}</span>
      </p>
    </div>
  );
}

function Estimate({ age }: { age: AgeDetails }) {
  const { estimate, age: years } = age;
  if (estimate != null && years != null) {
    return (
      <>
        <p className="pt-3 text-sm">
          <span className="text-[19px] font-semibold tabular-nums lg:text-figure">
            {fixed(estimate)}
          </span>
          <span className="ml-2 text-mu">{gapText(estimate, years)}</span>
        </p>
        <Scale age={years} estimate={estimate} />
        <p className="pt-1.5 text-[13px] text-mu">{builtFrom(age)}</p>
      </>
    );
  }
  return (
    <p className="py-2.5 text-sm text-mu">
      {age.missing === 'birthYear'
        ? rich('It needs your birth year. <a>Add your birth year</a>', {
            a: (text) => (
              <Link to="/profile" className="link">
                {text}
              </Link>
            ),
          })
        : tooLittle(age)}
    </p>
  );
}

/** The biological age and what moves it: each habit with its years, and those left out. */
export function AgeSection({ age }: { age: AgeDetails }) {
  return (
    <Section title={t('Biological age')} meta={t('Estimate')}>
      <Estimate age={age} />
      <ul className="mt-1.5 border-t border-line">
        {age.factors.map((factor) => (
          <li
            key={factor.factor}
            className="flex items-baseline gap-3 border-b border-line py-2 text-sm"
          >
            <span className="min-w-0 flex-1">
              {factorName(factor.factor)}
              <span className="block text-xs text-mu">{factorInput(factor, age.age ?? null)}</span>
            </span>
            <span className="shrink-0 tabular-nums">
              <span
                className={factor.years < 0 ? 'font-semibold text-acd' : 'font-semibold text-am'}
              >
                {signed(factor.years)}
              </span>{' '}
              <span className="text-xs text-mu">{t('yr')}</span>
            </span>
          </li>
        ))}
        {(age.leftOut ?? []).map((factor) => (
          <li key={factor} className="border-b border-line py-2 text-sm text-mu">
            <span className="flex justify-between gap-3">
              {factorName(factor)} <span className="text-xs">{t('left out')}</span>
            </span>
            <span className="block text-xs">{factorNeeds(factor, age)}</span>
          </li>
        ))}
      </ul>
      {age.estimate != null && (
        <p className="flex items-baseline justify-between gap-3 py-2 text-sm tabular-nums">
          <span className="text-mu">{sumText(age)}</span>
          <span className="font-semibold">= {fixed(age.estimate)}</span>
        </p>
      )}
      <p className="pt-1 text-xs text-mu">
        {t(
          'Not a medical number. It shows how your habits move; it says nothing about your health.',
        )}
      </p>
      <WhatIsThis of="age" />
    </Section>
  );
}
