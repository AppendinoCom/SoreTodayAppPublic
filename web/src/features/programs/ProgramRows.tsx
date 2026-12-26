import { Copy, Play, Share, Trash2 } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { ProgramSummary } from '../../api/types';
import { ProgramRunCard } from '../../coaching/ProgramRunCard';
import { formatDay } from '../../lib/format';
import { programPlanPath } from '../../programs/paths';
import { ProgramUpdateLink } from '../../programs/ProgramUpdateLink';
import { useRunDays } from '../../programs/runDays';
import { usePlanUnit } from '../../programs/useProgramDocuments';
import { DataTable, type Column } from '../../ui/DataTable';
import { Menu, type MenuItem } from '../../ui/Menu';
import { PageColumns } from '../../ui/PageColumns';
import { Status } from '../../ui/Status';
import { useDesktop } from '../../ui/useDesktop';
import { RunDaysCard } from './RunDaysCard';
import { runLabel } from './runLabel';
import { programPath } from './useProgramsPage';
import { planText } from '../../text/planTexts';
import { t } from '../../text/text';

export interface ProgramActions {
  readOnly: boolean;
  /** Makes it the program followed, going on where its run was left. */
  onUse: (program: ProgramSummary) => void;
  onDuplicate: (program: ProgramSummary) => void;
  onDelete: (program: ProgramSummary) => void;
  onShare?: ((program: ProgramSummary) => void) | undefined;
}

/** Where the program stands: "Week 6 · Day 4 next", from its run. */
function ProgramState({ program }: { program: ProgramSummary }) {
  const active = program.run?.is_active === true && !program.run.paused_at;
  const days = useRunDays(active ? program.id : null);
  const unit = usePlanUnit(active ? program.id : null);
  return <Status tone={active ? 'ac' : 'quiet'}>{runLabel(program, days.data, unit)}</Status>;
}

/** The state, and that there is a newer version of a ready-made program. */
const ProgramStatus = ({ program }: { program: ProgramSummary }) => (
  <span className="flex flex-wrap items-center gap-x-4 gap-y-1">
    <ProgramState program={program} />
    <ProgramUpdateLink programId={program.id} />
  </span>
);

/** What can be done with a program, in the order of its menu. */
export function menuItemsOf(
  program: ProgramSummary,
  { readOnly, onUse, onDuplicate, onDelete, onShare }: ProgramActions,
): MenuItem[] {
  const use: MenuItem[] = program.run?.is_active
    ? []
    : [
        {
          label: t('Use this program'),
          icon: <Play size={15} />,
          onSelect: () => onUse(program),
        },
      ];
  const share: MenuItem[] = onShare
    ? [{ label: t('Share'), icon: <Share size={15} />, onSelect: () => onShare(program) }]
    : [];
  const change: MenuItem = {
    label: t('Duplicate'),
    icon: <Copy size={15} />,
    onSelect: () => onDuplicate(program),
  };
  // The program being followed is stopped first, as in the app.
  const remove: MenuItem[] = program.run?.is_active
    ? []
    : [
        {
          label: t('Delete'),
          icon: <Trash2 size={15} />,
          danger: true,
          ruled: true,
          onSelect: () => onDelete(program),
        },
      ];
  return readOnly ? [...use, ...share] : [...use, change, ...share, ...remove];
}

function ProgramMenu({ program, ...actions }: ProgramActions & { program: ProgramSummary }) {
  const items = menuItemsOf(program, actions);
  if (items.length === 0) return null;
  return (
    <span className="relative z-[1] flex justify-end">
      <Menu
        label={t('Options of {name}', { name: planText(program.name) })}
        items={items}
        className="btn btn-ghost btn-icon text-mu"
      />
    </span>
  );
}

/** The editor, or the page to read it where the plan is a coach's. */
const hrefOf = (readOnly: boolean) => (program: ProgramSummary) =>
  readOnly ? programPlanPath(program.id) : programPath(program.id);

/** The app's program card, below `lg`. */
function ProgramCard({ program, ...actions }: ProgramActions & { program: ProgramSummary }) {
  return (
    <div className="card relative flex items-center gap-2 py-4 pr-2 pl-[18px] hover:bg-seg">
      <div className="min-w-0 flex-1">
        <Link
          to={hrefOf(actions.readOnly)(program)}
          className="block truncate text-card-title after:absolute after:inset-0"
        >
          {planText(program.name)}
        </Link>
        <ProgramStatus program={program} />
      </div>
      <ProgramMenu program={program} {...actions} />
    </div>
  );
}

function programColumns(actions: ProgramActions): Column<ProgramSummary>[] {
  return [
    {
      key: 'name',
      header: t('Program'),
      className: 'max-w-0 w-1/2 truncate font-medium',
      cell: (program) => planText(program.name),
    },
    {
      key: 'state',
      header: t('Status'),
      cell: (program) => <ProgramStatus program={program} />,
    },
    {
      key: 'updated',
      header: t('Changed'),
      className: 'whitespace-nowrap text-mu',
      cell: (program) => formatDay(program.updated_at.slice(0, 10)),
    },
    {
      key: 'actions',
      header: '',
      width: 'w-14',
      cell: (program) => <ProgramMenu program={program} {...actions} />,
    },
  ];
}

/** The programs: on the desktop a table with the week followed below and the run beside it. */
export function ProgramsList({
  programs,
  activeId,
  ...actions
}: ProgramActions & { programs: ProgramSummary[]; activeId: string | null }) {
  const desktop = useDesktop();
  const run = <ProgramRunCard />;
  const week = activeId && <RunDaysCard programId={activeId} />;
  if (desktop)
    return (
      <PageColumns
        main={
          <>
            <DataTable
              label={t('Programs')}
              columns={programColumns(actions)}
              rows={programs}
              rowKey={(program) => program.id}
              rowHref={hrefOf(actions.readOnly)}
            />
            {week}
          </>
        }
        aside={run}
      />
    );
  return (
    <>
      <div className="mb-5 space-y-4">
        {run}
        {week}
      </div>
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
        {programs.map((program) => (
          <ProgramCard key={program.id} program={program} {...actions} />
        ))}
      </div>
    </>
  );
}
