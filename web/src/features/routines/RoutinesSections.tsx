import {
  ChevronDown,
  Download,
  Folder,
  FolderPlus,
  LibraryBig,
  ListChecks,
  Pencil,
  Plus,
  Share,
  Trash2,
} from 'lucide-react';
import { useMemo, useState, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { Routine, RoutineFolder } from '../../api/types';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { cn } from '../../ui/cn';
import { Menu, type MenuItem } from '../../ui/Menu';
import { useDesktop } from '../../ui/useDesktop';
import { EmptyState, PageHeader } from '../../ui/States';
import { Grip, RoutineRows, stepItems, type RoutineActions } from './RoutineRows';
import { readCollapsed, shelfOf, writeCollapsed } from './routineShelf';
import { orderOf, withFolderMoved, withRoutineMoved, type ShelfOrder } from './shelfOrder';
import { useShelfDrag, type ShelfDrag } from './useShelfDrag';
import { countOfRoutines } from '../../text/counts';
import { t } from '../../text/text';

/** The ready-made plans that are routines; the rest is one filter away. */
const ReadyMadeLink = () => (
  <Link to="/workouts/ready-made?type=routines" className="btn btn-secondary">
    <LibraryBig size={16} /> {t('Ready-made plans')}
  </Link>
);

function EmptyRoutines({ readOnly }: { readOnly: boolean }) {
  return (
    <EmptyState
      icon={<ListChecks size={20} />}
      title={t('No routines yet')}
      body={
        readOnly
          ? t('Your coach has not prepared any routines yet.')
          : t('Add ready-made routines, or create one here or in the app; it syncs both ways.')
      }
      action={
        readOnly ? undefined : (
          <div className="flex flex-wrap justify-center gap-2 lg:justify-start">
            <ReadyMadeLink />
            <Link to="/workouts/routines/new" className="btn btn-secondary">
              <Plus size={16} /> {t('New routine')}
            </Link>
          </div>
        )
      }
    />
  );
}

interface FolderActions {
  onRenameFolder?: ((folder: RoutineFolder) => void) | undefined;
  onDeleteFolder?: ((folder: RoutineFolder) => void) | undefined;
  /** Downloads the routines of a folder as one plan file. */
  onExportFolder?: ((folder: RoutineFolder) => void) | undefined;
  stepFolder?: ((folder: RoutineFolder, by: -1 | 1) => (() => void) | null) | undefined;
}

const countOf = (count: number): string => (count === 0 ? t('Empty') : countOfRoutines(count));

function folderItems(
  folder: RoutineFolder,
  count: number,
  actions: Pick<RoutineActions, 'onShare'> & FolderActions,
): MenuItem[] {
  const { onShare, onRenameFolder, onDeleteFolder, onExportFolder, stepFolder } = actions;
  const items: (MenuItem | false | undefined)[] = [
    onRenameFolder && {
      label: t('Rename'),
      icon: <Pencil size={15} />,
      onSelect: () => onRenameFolder(folder),
    },
    ...stepItems(stepFolder && ((by) => stepFolder(folder, by))),
    count > 0 &&
      onShare && {
        label: t('Share link'),
        icon: <Share size={15} />,
        ruled: true,
        onSelect: () => onShare({ source: { folder_id: folder.id }, name: folder.name }),
      },
    count > 0 &&
      onExportFolder && {
        label: t('Export'),
        icon: <Download size={15} />,
        onSelect: () => onExportFolder(folder),
      },
    onDeleteFolder && {
      label: t('Delete folder'),
      icon: <Trash2 size={15} />,
      danger: true,
      ruled: true,
      onSelect: () => onDeleteFolder(folder),
    },
  ];
  return items.filter((item): item is MenuItem => Boolean(item));
}

/** A folder as the app heads it: opens and closes on a press, with its options beside. */
function FolderGroup({
  folder,
  count,
  open,
  onToggle,
  items,
  drag,
  children,
}: {
  folder: RoutineFolder;
  count: number;
  open: boolean;
  onToggle: () => void;
  items: MenuItem[];
  drag: ShelfDrag | undefined;
  children: ReactNode;
}) {
  const { className: line, ...drop } = drag?.onHeading(folder.id) ?? {};
  return (
    <section aria-label={folder.name}>
      <h2 {...drop} className={cn('section-head mb-2 flex items-center gap-1 px-1 lg:px-0', line)}>
        {drag && (
          <span className="max-lg:hidden">
            <Grip {...drag.grip({ kind: 'folder', id: folder.id }, folder.name)} />
          </span>
        )}
        <button
          type="button"
          className="-ml-1 flex min-w-0 flex-1 items-center gap-2 rounded-[7px] px-1 py-1 text-left outline-offset-2 enabled:hover:bg-hover"
          aria-expanded={open}
          disabled={count === 0}
          onClick={onToggle}
        >
          <ChevronDown
            size={16}
            className={cn(
              'shrink-0 text-mu transition-transform',
              !open && '-rotate-90',
              count === 0 && 'opacity-40',
            )}
            aria-hidden
          />
          <Folder size={20} className="shrink-0 fill-ac text-ac lg:hidden" aria-hidden />
          <span className="min-w-0 truncate text-section lg:text-section-title">{folder.name}</span>
          <span className="flex-1 whitespace-nowrap text-right text-secondary text-mu lg:text-left">
            {countOf(count)}
          </span>
        </button>
        {items.length > 0 && (
          <Menu
            label={t('Options of folder {name}', { name: folder.name })}
            items={items}
            className="btn btn-ghost btn-icon -my-1 text-mu"
          />
        )}
      </h2>
      {open && children}
    </section>
  );
}

function useCollapsed() {
  const [collapsed, setCollapsed] = useState(() => readCollapsed(window.localStorage));
  const toggle = (id: string) => {
    const next = new Set(collapsed);
    if (!next.delete(id)) next.add(id);
    writeCollapsed(window.localStorage, next);
    setCollapsed(next);
  };
  return { collapsed, toggle };
}

interface SectionsProps extends Omit<RoutineActions, 'stepOf'>, Omit<FolderActions, 'stepFolder'> {
  routines: Routine[];
  folders: RoutineFolder[];
  readOnly?: boolean | undefined;
  /** Puts them in another order; left out where it is not the lifter's to change. */
  onArrange?: ((order: ShelfOrder) => void) | undefined;
}

/** The order of the shelf and the ways to change it: dragging, and a step up or down in a menu. */
function useArranging(shelf: ReturnType<typeof shelfOf>, onArrange: SectionsProps['onArrange']) {
  const order = useMemo(() => orderOf(shelf), [shelf]);
  const drag = useShelfDrag(order, onArrange ?? (() => undefined));
  if (onArrange === undefined) return {};
  const step = (next: ShelfOrder | undefined) => (next ? () => onArrange(next) : null);
  return {
    drag,
    stepOf: ({ id }: Routine, by: -1 | 1) => step(withRoutineMoved(order, id, by)),
    stepFolder: ({ id }: RoutineFolder, by: -1 | 1) => step(withFolderMoved(order, id, by)),
  };
}

/** The routines in no folder, under a heading of their own. */
function UnfiledGroup({
  title,
  drag,
  children,
}: {
  title: string;
  drag: ShelfDrag | undefined;
  children: ReactNode;
}) {
  const { className: line, ...drop } = drag?.onHeading(null) ?? {};
  return (
    <section aria-label={t('Routines')}>
      <h2 {...drop} className={cn('section-head mb-2 px-1 text-section', line)}>
        {title}
      </h2>
      {children}
    </section>
  );
}

export function RoutineSections({
  routines,
  folders,
  readOnly = false,
  onArrange,
  onRenameFolder,
  onDeleteFolder,
  onExportFolder,
  ...actions
}: SectionsProps) {
  const { nameOf } = useExerciseCatalog();
  const { collapsed, toggle } = useCollapsed();
  const shelf = useMemo(() => shelfOf(routines, folders), [routines, folders]);
  const { drag, stepOf, stepFolder } = useArranging(shelf, onArrange);
  const rows = { nameOf, readOnly, drag, stepOf, ...actions };
  const forFolders = { ...actions, onRenameFolder, onDeleteFolder, onExportFolder, stepFolder };
  const unfiled = folders.length > 0 ? t('Not in a folder') : t('Your routines');
  return (
    <div className="space-y-6 lg:space-y-9">
      {shelf.folders.map(({ folder, routines: filed }) => (
        <FolderGroup
          key={folder.id}
          folder={folder}
          count={filed.length}
          open={filed.length > 0 && !collapsed.has(folder.id)}
          onToggle={() => toggle(folder.id)}
          items={folderItems(folder, filed.length, forFolders)}
          drag={drag}
        >
          <RoutineRows label={folder.name} folderId={folder.id} routines={filed} {...rows} />
        </FolderGroup>
      ))}
      {routines.length === 0 && <EmptyRoutines readOnly={readOnly} />}
      {shelf.unfiled.length > 0 && (
        <UnfiledGroup title={unfiled} drag={drag}>
          <RoutineRows label={unfiled} folderId={null} routines={shelf.unfiled} {...rows} />
        </UnfiledGroup>
      )}
    </div>
  );
}

export function RoutinesHeader({
  readOnly = false,
  more,
  onNewFolder,
  onNew,
}: {
  readOnly?: boolean | undefined;
  more: MenuItem[];
  onNewFolder: () => void;
  onNew: () => void;
}) {
  const isDesktop = useDesktop();
  // The narrow page has room for two buttons beside the menu.
  const newFolder = {
    label: t('New folder'),
    icon: <FolderPlus size={15} />,
    onSelect: onNewFolder,
  };
  const items = isDesktop || readOnly ? more : [newFolder, ...more];
  const menu = items.length > 0 && <Menu label={t('More for routines')} items={items} />;
  return (
    <PageHeader
      title={t('Routines')}
      subtitle={readOnly ? t('Prepared for you by your coach.') : undefined}
      actions={
        readOnly ? (
          menu
        ) : (
          <>
            <ReadyMadeLink />
            {isDesktop && (
              <button type="button" className="btn btn-secondary" onClick={onNewFolder}>
                <FolderPlus size={16} /> {t('New folder')}
              </button>
            )}
            {isDesktop && menu}
            <button
              type="button"
              className="btn btn-primary"
              aria-label={t('New routine')}
              onClick={onNew}
            >
              <Plus size={16} /> {isDesktop ? t('New routine') : t('New')}
            </button>
            {!isDesktop && menu}
          </>
        )
      }
    />
  );
}
