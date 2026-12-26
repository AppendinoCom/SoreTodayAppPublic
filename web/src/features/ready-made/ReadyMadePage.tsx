import { ArrowLeft } from 'lucide-react';
import { useRef } from 'react';
import { Link } from 'react-router-dom';
import type { CatalogPlan } from '../../api/types';
import { ManagedBanner } from '../../coaching/CoachBanner';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { NothingFits } from './NothingFits';
import { FoundLine, PlanFilters } from './PlanFilters';
import { searchOf, type PlanFilter } from './planFilter';
import { PlanList } from './PlanList';
import { useAddressText } from './useAddressText';
import { usePlanFilter, useReadyPlans } from './useReadyPlans';
import { t } from '../../text/text';

/** Back to where the page is entered from: the routines for a filter of routines alone. */
function BackToPlace({ filter: { types } }: { filter: PlanFilter }) {
  const [place, to] =
    types.length === 1 && types[0] === 'routines'
      ? [t('Routines'), '/workouts/routines']
      : [t('Programs'), '/workouts/programs'];
  return (
    <Link to={to} className="link inline-flex items-center gap-1 text-sm">
      <ArrowLeft size={14} /> {place}
    </Link>
  );
}

/** `/workouts/ready-made`: the ready-made programs and routines, searched and filtered. */
export function ReadyMadePage() {
  const { coach, managed } = useManagedByCoach();
  const { filter, setFilter } = usePlanFilter();
  const search = useAddressText(filter.query, (query) =>
    setFilter({ ...filter, query }, { replace: true }),
  );
  const query = useReadyPlans(filter);
  const results = useRef<HTMLDivElement>(null);
  const onLeaveOut = (next: PlanFilter) => {
    // The button pressed goes with what it takes off; the keyboard goes on from the results.
    results.current?.focus({ preventScroll: true });
    setFilter(next);
  };
  return (
    <>
      <ManagedBanner coach={managed ? coach : null} />
      <PageHeader title={t('Ready-made plans')} back={<BackToPlace filter={filter} />} />
      <PlanFilters
        text={search.text}
        onText={search.onText}
        filter={filter}
        onFilter={(next) => setFilter(next)}
      />
      <div ref={results} tabIndex={-1} className="outline-none!">
        {query.isPending || (query.isPlaceholderData && query.data.plans.length === 0) ? (
          <PageLoader label={t('Loading plans…')} />
        ) : query.isError ? (
          <ErrorState error={query.error} onRetry={() => void query.refetch()} />
        ) : (
          <Found plans={query.data.plans} filter={filter} onFilter={onLeaveOut} />
        )}
      </div>
    </>
  );
}

function Found({
  plans,
  filter,
  onFilter,
}: {
  plans: readonly CatalogPlan[];
  filter: PlanFilter;
  onFilter: (filter: PlanFilter) => void;
}) {
  if (plans.length === 0) return <NothingFits filter={filter} onFilter={onFilter} />;
  // The filter goes along in the address, so the way back from a plan finds it as it was.
  const hrefOf = (plan: CatalogPlan) =>
    `/workouts/ready-made/${encodeURIComponent(plan.id)}${searchOf(filter)}`;
  return (
    <>
      <FoundLine filter={filter} count={plans.length} onClear={onFilter} />
      <PlanList plans={plans} hrefOf={hrefOf} />
    </>
  );
}
