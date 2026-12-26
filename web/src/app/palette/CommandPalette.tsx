import { Search } from 'lucide-react';
import {
  useEffect,
  useId,
  useMemo,
  useRef,
  useState,
  type KeyboardEvent,
  type RefObject,
} from 'react';
import { cn } from '../../ui/cn';
import type { NavGroup } from '../shell/nav';
import {
  PALETTE_GROUP_LABEL,
  searchPalette,
  stepRow,
  type PaletteItem,
  type PaletteSection,
} from './paletteItems';
import { usePaletteItems } from './usePaletteItems';
import { t } from '../../text/text';

interface CommandPaletteProps {
  groups: readonly NavGroup[];
  showSettings: boolean;
  onClose: () => void;
}

/**
 * Moves the focus to the palette's field and, on closing, back to what had it; holds the page
 * still meanwhile.
 */
function useModalFocus(field: RefObject<HTMLInputElement | null>) {
  useEffect(() => {
    const before = document.activeElement;
    const overflow = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    field.current?.focus();
    return () => {
      document.body.style.overflow = overflow;
      if (before instanceof HTMLElement && before.isConnected) before.focus();
    };
  }, [field]);
}

function PaletteRow({
  item,
  id,
  active,
  onPick,
  onPoint,
}: {
  item: PaletteItem;
  id: string;
  active: boolean;
  onPick: () => void;
  onPoint: () => void;
}) {
  const Icon = item.icon;
  const ref = useRef<HTMLLIElement>(null);
  useEffect(() => {
    if (active) ref.current?.scrollIntoView({ block: 'nearest' });
  }, [active]);
  return (
    <li
      ref={ref}
      id={id}
      role="option"
      aria-selected={active}
      onMouseMove={onPoint}
      onClick={onPick}
      className={cn(
        'flex cursor-pointer items-center gap-2.5 rounded-control px-2.5 py-2 text-[13.5px]',
        active && 'bg-hover',
      )}
    >
      <Icon size={16} strokeWidth={1.75} className={cn('shrink-0', !active && 'text-mu')} />
      <span className="min-w-0 flex-1 truncate">{item.label}</span>
      {item.hint && <span className="shrink-0 text-xs text-mu">{item.hint}</span>}
    </li>
  );
}

function PaletteList({
  sections,
  listId,
  row,
  onPick,
  onPoint,
}: {
  sections: readonly PaletteSection[];
  listId: string;
  row: number;
  onPick: (item: PaletteItem) => void;
  onPoint: (row: number) => void;
}) {
  const flat = sections.flatMap((section) => section.items);
  return (
    <ul
      id={listId}
      role="listbox"
      aria-label={t('Results')}
      // The field keeps the focus, and with it the keys, while the mouse is in the list.
      onMouseDown={(event) => event.preventDefault()}
      className="scrollbar-thin max-h-[min(420px,60vh)] overflow-y-auto p-1.5"
    >
      {flat.length === 0 && (
        <li className="px-2.5 py-6 text-[13.5px] text-mu">{t('No matches')}</li>
      )}
      {sections.map((section) => (
        <li key={section.group} role="presentation">
          <p className="px-2.5 pb-1 pt-2.5 text-th text-mu">{PALETTE_GROUP_LABEL[section.group]}</p>
          <ul role="group" aria-label={PALETTE_GROUP_LABEL[section.group]}>
            {section.items.map((item) => {
              const index = flat.indexOf(item);
              return (
                <PaletteRow
                  key={item.id}
                  item={item}
                  id={`${listId}-${index}`}
                  active={index === row}
                  onPick={() => onPick(item)}
                  onPoint={() => onPoint(index)}
                />
              );
            })}
          </ul>
        </li>
      ))}
    </ul>
  );
}

/** The keys of the palette's field: arrows walk, Enter picks, Esc closes, Tab stays inside. */
function usePaletteKeys(options: {
  count: number;
  row: number;
  setRow: (row: number) => void;
  onEnter: () => void;
  onClose: () => void;
}) {
  const { count, row, setRow, onEnter, onClose } = options;
  return (event: KeyboardEvent) => {
    if (event.nativeEvent.isComposing) return;
    const keys: Record<string, () => void> = {
      ArrowDown: () => setRow(stepRow(row, 1, count)),
      ArrowUp: () => setRow(stepRow(row, -1, count)),
      Enter: onEnter,
      Escape: onClose,
      Tab: () => undefined,
    };
    const act = keys[event.key];
    if (!act) return;
    event.preventDefault();
    // An open dialog behind the palette listens for Esc too; this one is not for it.
    event.stopPropagation();
    act();
  };
}

function PaletteField({
  field,
  text,
  listId,
  activeId,
  onText,
}: {
  field: RefObject<HTMLInputElement | null>;
  text: string;
  listId: string;
  activeId: string | undefined;
  onText: (text: string) => void;
}) {
  return (
    <div className="flex items-center gap-2.5 border-b border-line px-4">
      <Search size={16} className="shrink-0 text-mu" />
      <input
        ref={field}
        role="combobox"
        aria-expanded="true"
        aria-controls={listId}
        aria-activedescendant={activeId}
        aria-label={t('Search or jump to')}
        placeholder={t('Search or jump to…')}
        className="field-bare w-full bg-transparent py-3.5 text-[15px] placeholder:text-mu"
        value={text}
        onChange={(event) => onText(event.target.value)}
      />
    </div>
  );
}

/** ⌘K / Ctrl+K: jump to a page, plan, exercise, workout or client, or run an action. */
export function CommandPalette({ groups, showSettings, onClose }: CommandPaletteProps) {
  const [text, setText] = useState('');
  const [row, setRow] = useState(0);
  const listId = useId();
  const items = usePaletteItems(groups, showSettings);
  const sections = useMemo(() => searchPalette(items, text), [items, text]);
  const flat = sections.flatMap((section) => section.items);
  const current = Math.min(row, Math.max(0, flat.length - 1));
  const field = useRef<HTMLInputElement>(null);
  useModalFocus(field);
  const pick = (item: PaletteItem | undefined) => {
    if (!item) return;
    onClose();
    item.run();
  };
  const onKeyDown = usePaletteKeys({
    count: flat.length,
    row: current,
    setRow,
    onEnter: () => pick(flat[current]),
    onClose,
  });
  return (
    <div
      className="fixed inset-0 z-[70] flex items-start justify-center bg-scrim px-4 pt-[14vh]"
      onMouseDown={(event) => event.target === event.currentTarget && onClose()}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-label={t('Search or jump to')}
        onKeyDown={onKeyDown}
        className="w-full max-w-[560px] overflow-hidden rounded-panel border border-line bg-raised text-tx shadow-[var(--shadow-float)]"
      >
        <PaletteField
          field={field}
          text={text}
          listId={listId}
          activeId={flat.length > 0 ? `${listId}-${current}` : undefined}
          onText={(next) => {
            setText(next);
            setRow(0);
          }}
        />
        <PaletteList
          sections={sections}
          listId={listId}
          row={current}
          onPick={pick}
          onPoint={setRow}
        />
      </div>
    </div>
  );
}
