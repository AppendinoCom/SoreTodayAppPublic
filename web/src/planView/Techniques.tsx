import type { CatalogPlanDetail } from '../api/types';
import { Section } from '../ui/Section';
import { ProgramText } from './ProgramText';
import { planText } from '../text/planTexts';
import { t } from '../text/text';

/** What the plan's own names of sets mean. */
export function Techniques({ techniques }: { techniques: CatalogPlanDetail['techniques'] }) {
  if (techniques.length === 0) return null;
  return (
    <Section title={t('Techniques')}>
      <dl>
        {techniques.map((technique) => (
          <div key={technique.id} className="border-b border-line py-2.5">
            <dt className="text-sm font-medium lg:text-[13.5px]">{planText(technique.name)}</dt>
            {technique.description && (
              <dd className="mt-0.5 max-w-3xl text-[13px] text-mu">
                <ProgramText text={planText(technique.description)} />
              </dd>
            )}
          </div>
        ))}
      </dl>
    </Section>
  );
}
