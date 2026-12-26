import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { PlanCheck } from '../api/types';
import { SectionCard } from '../ui/States';
import { CheckCounts, EMPTY_TEXT } from './CheckHeadline';
import { checkedForText } from './checkText';
import { findingReader } from './findingText';
import { checkPath } from './places';
import { useDraftCheck, useSavedCheck, type CheckedPlan, type PlanDraft } from './usePlanCheck';
import { t } from '../text/text';

/** The check in brief, as the app's card: the counts and the worst finding with what would help. */
function Brief({ check, more }: { check: PlanCheck; more: ReactNode }) {
  if (check.is_empty) return <p className="text-[13px] text-mu">{EMPTY_TEXT}</p>;
  const worst = check.findings.slice(0, 1).map(findingReader(check))[0];
  return (
    <div className="@container text-[13px]">
      <div className="grid gap-1.5 @2xl:grid-cols-[17rem_minmax(0,1fr)] @2xl:gap-x-10">
        <div className="space-y-1.5">
          <CheckCounts check={check} />
          <p className="text-xs text-mu">{checkedForText(check.checked_for)}</p>
        </div>
        <div className="space-y-1.5">
          {worst && (
            <div>
              <p className="text-[13.5px] font-medium">{worst.title}</p>
              {worst.fix && <p className="text-mu">{worst.fix}</p>}
            </div>
          )}
          <p>{more}</p>
        </div>
      </div>
    </div>
  );
}

const MORE = t('See the full check');

/** The check of a saved plan as a section of a page; nothing where there is no plan to check. */
export function PlanCheckSection({ plan, className }: { plan: CheckedPlan; className?: string }) {
  const { data: check } = useSavedCheck(plan);
  if (!check || check.is_empty) return null;
  return (
    <SectionCard title={t('Plan check')} className={className}>
      <Brief
        check={check}
        more={
          <Link to={checkPath(check.subject)} className="link">
            {MORE}
          </Link>
        }
      />
    </SectionCard>
  );
}

/**
 * The check of the draft in an editor, saved or not: a part of the desk's detail pane, or a card of
 * the phone. A program says that it has nothing to check yet, a routine leaves the check out.
 */
export function DraftBrief({
  draft,
  isDesk,
  onOpen,
}: {
  draft: PlanDraft;
  isDesk: boolean;
  onOpen: () => void;
}) {
  const { data: check, isError } = useDraftCheck(draft, 'summary');
  if (!check && !isError) return null;
  if (check?.is_empty && 'routine' in draft) return null;
  const content = check ? (
    <Brief
      check={check}
      more={
        <button type="button" className="link" onClick={onOpen}>
          {MORE}
        </button>
      }
    />
  ) : (
    <p className="text-[13px] text-mu">{t('The plan could not be checked.')}</p>
  );
  if (!isDesk) return <SectionCard title={t('Plan check')}>{content}</SectionCard>;
  return (
    <section aria-label={t('Plan check')}>
      <h3 className="desk-label">{t('Plan check')}</h3>
      {content}
    </section>
  );
}
