import { Link } from 'react-router-dom';
import type { CatalogPlan } from '../../api/types';
import { DataTable, type Column } from '../../ui/DataTable';
import { useSorting } from '../../ui/sorting';
import { Status } from '../../ui/Status';
import { PLAN_LEVELS } from './planFilter';
import {
  audienceText,
  daysText,
  factsText,
  kindText,
  lengthText,
  levelsText,
  ownedText,
} from './planWords';
import { t, tc } from '../../text/text';

/** How hard the plan starts, then how far it goes. */
const levelRank = ({ levels }: CatalogPlan): number | null => {
  const [first] = levels;
  return first === undefined ? null : PLAN_LEVELS.indexOf(first) * 10 + levels.length;
};

const COLUMNS: readonly Column<CatalogPlan>[] = [
  {
    key: 'name',
    header: t('Plan'),
    className: 'max-w-0 w-[44%]',
    sortBy: (plan) => plan.name,
    cell: (plan) => (
      <>
        <span className="block font-medium wide:truncate">{plan.name}</span>
        <span className="block truncate text-[13px] text-mu">{plan.summary}</span>
        {plan.is_owned && (
          <Status tone="ac" className="wide:hidden">
            {ownedText(plan)}
          </Status>
        )}
      </>
    ),
  },
  {
    key: 'type',
    header: t('Type'),
    width: 'hidden wide:table-cell',
    className: 'whitespace-nowrap',
    cell: kindText,
  },
  {
    key: 'length',
    header: tc('duration', 'Length'),
    className: 'whitespace-nowrap',
    sortBy: ({ weeks, cycle_days: days }) => (weeks === 0 ? null : weeks * (days ?? 7)),
    cell: lengthText,
  },
  {
    key: 'days',
    header: t('Days a week'),
    numeric: true,
    sortBy: ({ days_per_week: days }) => days && days.fewest,
    cell: daysText,
  },
  {
    key: 'level',
    header: t('Experience'),
    className: 'wide:whitespace-nowrap',
    sortBy: levelRank,
    cell: levelsText,
  },
  {
    key: 'for',
    header: tc('audience', 'For'),
    width: 'hidden wide:table-cell',
    cell: audienceText,
  },
  {
    key: 'owned',
    header: t('Added'),
    // Under `wide` it stands beneath the name, which needs the room.
    width: 'hidden wide:table-cell',
    className: 'whitespace-nowrap',
    cell: (plan) => plan.is_owned && <Status tone="ac">{ownedText(plan)}</Status>,
  },
];

/** The app's card of a plan, below `lg`. */
function PlanCard({ plan, href }: { plan: CatalogPlan; href: string }) {
  return (
    <Link to={href} className="card block p-4 transition-colors hover:border-bds">
      <span className="block text-card-title">{plan.name}</span>
      {plan.summary && (
        <span className="mt-0.5 line-clamp-2 text-body-sm text-mu">{plan.summary}</span>
      )}
      <span className="mt-2 block text-secondary">{factsText(plan)}</span>
      {plan.is_owned && (
        <Status tone="ac" className="mt-1.5">
          {ownedText(plan)}
        </Status>
      )}
    </Link>
  );
}

/** The plans that fit: a table on the desktop, the app's cards on the phone. */
export function PlanList({
  plans,
  hrefOf,
}: {
  plans: readonly CatalogPlan[];
  hrefOf: (plan: CatalogPlan) => string;
}) {
  // Until a column is picked the plans stand in the order of the catalogue.
  const { rows, sort } = useSorting(plans, COLUMNS, { key: '', isDescending: false });
  // Folders of routines have no length.
  const hasLength = plans.some((plan) => lengthText(plan) !== '');
  return (
    <>
      <DataTable
        label={t('Ready-made plans')}
        className="mt-2"
        columns={COLUMNS.filter(({ key }) => key !== 'length' || hasLength)}
        rows={rows}
        rowKey={(plan) => plan.id}
        rowHref={hrefOf}
        sort={sort}
      />
      <div className="mt-3 space-y-2.5 lg:hidden">
        {plans.map((plan) => (
          <PlanCard key={plan.id} plan={plan} href={hrefOf(plan)} />
        ))}
      </div>
    </>
  );
}
