import type { CatalogPlanDetail } from '../api/types';
import { cn } from '../ui/cn';
import { Status } from '../ui/Status';
import { unitsName, weekName, type PlanUnit } from '../editor/planUnit';
import { planText } from '../text/planTexts';
import { t } from '../text/text';

type Week = CatalogPlanDetail['week_list'][number];

const KIND = {
  intro: { name: t('Intro'), tone: 'bl' },
  deload: { name: t('Deload'), tone: 'warn' },
} as const;

/**
 * `Week 3 · Heavy`, or `Cycle 3 · Heavy` where the plan counts in cycles of ten days; a label that
 * only says the number again is left out.
 */
export function weekTitle(
  { number, label }: Pick<Week, 'number' | 'label'>,
  unit: PlanUnit = 'Week',
): string {
  const own = label?.trim();
  const title = weekName(unit, number);
  // The label is the author's, in English or in the language it was written in.
  const numbers = [`week ${number}`, weekName('Week', number), title];
  const saysNumber = numbers.some((each) => each.toLowerCase() === own?.toLowerCase());
  return own && !saysNumber ? `${title} · ${planText(own)}` : title;
}

/** The weeks to pick from, and what the picked one is about; nothing for a plan of one week. */
export function PlanWeeks({
  weeks,
  unit,
  picked,
  onPick,
}: {
  weeks: readonly Week[];
  unit: PlanUnit;
  picked: number;
  onPick: (week: number) => void;
}) {
  const week = weeks.find((each) => each.number === picked);
  if (weeks.length < 2 || week === undefined) return null;
  const kind = week.kind === 'normal' ? null : KIND[week.kind];
  const title = weekTitle(week, unit);
  const saysKind =
    kind !== null &&
    [week.kind, kind.name].some((each) => title.toLowerCase().includes(each.toLowerCase()));
  return (
    <div className="space-y-3">
      <div
        role="group"
        aria-label={unitsName(unit)}
        className="flex flex-wrap items-baseline gap-2 lg:gap-x-2"
      >
        <span className="label mb-0 lg:mr-1" aria-hidden>
          {t('{unit, select, Cycle{Cycle} other{Week}}', { unit })}
        </span>
        {weeks.map((each) => (
          <button
            key={each.number}
            type="button"
            className={cn('chip tabular-nums', each.number === picked && 'chip-active')}
            aria-pressed={each.number === picked}
            aria-label={weekTitle(each, unit)}
            title={weekTitle(each, unit)}
            onClick={() => onPick(each.number)}
          >
            {each.number}
          </button>
        ))}
      </div>
      <div role="status">
        <h2 className="flex flex-wrap items-baseline gap-x-3 text-card-title lg:text-section-title">
          {title}
          {kind && !saysKind && <Status tone={kind.tone}>{kind.name}</Status>}
        </h2>
        {week.note && <p className="mt-1 max-w-2xl text-body-sm text-mu">{planText(week.note)}</p>}
      </div>
    </div>
  );
}
