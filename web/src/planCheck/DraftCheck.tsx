import { ListChecks, Pencil } from 'lucide-react';
import type { ReactNode } from 'react';
import { useSearchParams } from 'react-router-dom';
import { ErrorState, PageLoader } from '../ui/States';
import { PlanCheckReport } from './PlanCheckReport';
import type { Place } from './places';
import { useDraftCheck, useHasPlanCheck, type PlanDraft } from './usePlanCheck';
import { t } from '../text/text';

const VIEW = 'view';
const CHECK = 'check';

/**
 * Whether the editor shows the check instead of the plan. It is in the address, so Back returns
 * from the check to the plan, and from a finding to the check.
 */
export function useCheckView() {
  const [params, setParams] = useSearchParams();
  const has = useHasPlanCheck();
  const show = (isShown: boolean) =>
    setParams((old) => {
      const next = new URLSearchParams(old);
      if (isShown) next.set(VIEW, CHECK);
      else next.delete(VIEW);
      return next;
    });
  return { has, isOpen: has && params.get(VIEW) === CHECK, show };
}

export type CheckView = ReturnType<typeof useCheckView>;

/** Goes from the plan to its check and back; `isShort` without the word where a bar has no room. */
export function CheckSwitch({ view, isShort }: { view: CheckView; isShort?: boolean }) {
  if (!view.has) return null;
  const [Icon, label] = view.isOpen
    ? ([Pencil, t('Back to editing')] as const)
    : ([ListChecks, t('Plan check')] as const);
  return (
    <button
      type="button"
      className="btn btn-ghost"
      title={label}
      onClick={() => view.show(!view.isOpen)}
    >
      <Icon size={15} aria-hidden />
      <span className={isShort && !view.isOpen ? 'sr-only' : undefined}>{label}</span>
    </button>
  );
}

interface DraftCheckProps {
  draft: PlanDraft;
  /** Opens a part of the plan in the editor. */
  onPlace: (place: Place) => void;
}

/** The full check of the plan as the editor has it. */
function DraftCheck({ draft, onPlace }: DraftCheckProps) {
  const { data: check, error, refetch } = useDraftCheck(draft, 'full');
  if (error && !check) return <ErrorState error={error} onRetry={() => void refetch()} />;
  if (!check) return <PageLoader label={t('Checking the plan…')} />;
  return (
    <PlanCheckReport
      check={check}
      opens={{ run: onPlace }}
      note={t('Checked as it stands in the editor, saved or not.')}
    />
  );
}

/** The body of an editor: the plan, or its check while that is open. */
export function PlanOrCheck({
  view,
  isDesk,
  draft,
  onPlace,
  children,
}: DraftCheckProps & { view: CheckView; isDesk: boolean; children: ReactNode }) {
  if (!view.isOpen) return children;
  const openPlace = (place: Place) => {
    onPlace(place);
    view.show(false);
  };
  return (
    <>
      <div className="mb-3 flex items-center justify-between gap-3">
        <h2 className="text-[17px] font-semibold tracking-[-0.01em]">{t('Plan check')}</h2>
        {!isDesk && <CheckSwitch view={view} />}
      </div>
      <DraftCheck draft={draft} onPlace={openPlace} />
    </>
  );
}
