import { ChevronRight } from 'lucide-react';
import type { PlanCheck, PlanFinding } from '../api/types';
import { SectionCard } from '../ui/States';
import { Status } from '../ui/Status';
import { STATUS_WORD } from './checkText';
import { checkName, findingReader, type FindingWords } from './findingText';
import { PlaceLink, ROW_LINK, type OpenPlace } from './PlaceLink';
import { placeOf, placeText } from './places';
import { t } from '../text/text';

function FindingRow({
  finding,
  words,
  check,
  opens,
}: {
  finding: PlanFinding;
  words: FindingWords;
  check: PlanCheck;
  opens: OpenPlace;
}) {
  const { word, tone } = STATUS_WORD[finding.status];
  const place = placeOf(finding);
  const where = placeText(place, check);
  const about = [words.weeks, finding.is_guideline && t('Guideline')].filter(Boolean).join(' · ');
  return (
    <li className="relative grid gap-x-5 gap-y-1 border-b border-line py-3 hover:bg-hover lg:grid-cols-[8.25rem_minmax(0,1fr)_minmax(0,13rem)]">
      <div>
        <Status tone={tone}>{word}</Status>
      </div>
      <div className="min-w-0">
        <h3 className="font-medium lg:text-[14px]">
          <PlaceLink place={place} opens={opens} className={ROW_LINK}>
            {words.title}
          </PlaceLink>
        </h3>
        <p className="mt-0.5 max-w-[68ch] text-[13px] text-mu">{words.text}</p>
        {words.fix && <p className="mt-1 max-w-[68ch] text-[13.5px]">{words.fix}</p>}
        {about && <p className="mt-1 text-xs text-mu">{about}</p>}
      </div>
      <p className="flex min-w-0 items-start gap-1 text-[13px] text-mu lg:justify-end">
        <span className="min-w-0 lg:text-right">{where ?? t('Open the plan')}</span>
        <ChevronRight size={15} className="mt-0.5 shrink-0" aria-hidden />
      </p>
    </li>
  );
}

/** What to look at, worst first; each opens the part of the plan it is about. */
export function FindingList({ check, opens }: { check: PlanCheck; opens: OpenPlace }) {
  const { findings } = check;
  if (findings.length === 0) return null;
  const wordsOf = findingReader(check);
  return (
    <SectionCard title={t('What to look at')}>
      <ul className="lg:-mt-3">
        {findings.map((finding, index) => (
          <FindingRow key={index} {...{ finding, check, opens }} words={wordsOf(finding)} />
        ))}
      </ul>
      {findings.some((finding) => finding.is_guideline) && (
        <p className="mt-2 text-xs text-mu">
          {t('A guideline is not a grade: research sets no firm standard for it.')}
        </p>
      )}
    </SectionCard>
  );
}

/** The checks with nothing to change. */
export function OnTarget({ check }: { check: PlanCheck }) {
  if (check.on_target.length === 0) return null;
  return (
    <SectionCard title={t('On target')}>
      <ul className="space-y-1.5 text-[13.5px]">
        {check.on_target.map(({ check: id, name }) => (
          <li key={id}>
            <Status tone="ok">{checkName(name)}</Status>
          </li>
        ))}
      </ul>
    </SectionCard>
  );
}
