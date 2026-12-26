import { SearchX } from 'lucide-react';
import { EmptyState, Spinner } from '../../ui/States';
import { criteriaOf, NO_FILTER, without, type PlanFilter } from './planFilter';
import { criterionText } from './planWords';
import { useLoosenings } from './useReadyPlans';
import { t } from '../../text/text';

/** Nothing fits: which part of the filter to leave out, with how many plans that would show. */
export function NothingFits({
  filter,
  onFilter,
}: {
  filter: PlanFilter;
  onFilter: (filter: PlanFilter) => void;
}) {
  const { isPending, found } = useLoosenings(filter);
  if (criteriaOf(filter).length === 0)
    return (
      <EmptyState
        title={t('No ready-made plans')}
        body={t(
          'This server comes without them. You can build a program or a routine of your own.',
        )}
      />
    );
  if (isPending) return <Spinner className="mt-6 h-5 w-5 text-mu" />;
  if (found.length === 0)
    return (
      <EmptyState
        icon={<SearchX />}
        title={t('No plan fits all of this')}
        body={t('Try another name or fewer filters.')}
        action={
          <button type="button" className="btn btn-secondary" onClick={() => onFilter(NO_FILTER)}>
            {t('Clear filters')}
          </button>
        }
      />
    );
  return (
    <>
      <EmptyState
        icon={<SearchX />}
        title={t('No plan fits all of this')}
        body={t('{count, plural, =1{Leave this out:} other{Leave one of these out:}}', {
          count: found.length,
        })}
      />
      <ul className="card card-rows max-w-md lg:-mt-3">
        {found.map(({ criterion, count }) => (
          <li key={criterion}>
            <button
              type="button"
              className="flex w-full items-center justify-between gap-4 px-4 py-3 text-left hover:bg-hover lg:px-0 lg:py-2.5 lg:text-[13.5px]"
              onClick={() => onFilter(without(filter, criterion))}
            >
              <span className="min-w-0 truncate">{criterionText(filter, criterion)}</span>
              <span className="link shrink-0">
                {t('{count, plural, one{Show {count} plan} other{Show {count} plans}}', { count })}
              </span>
            </button>
          </li>
        ))}
      </ul>
    </>
  );
}
