import { Check, MoreHorizontal } from 'lucide-react';
import { Fragment, useEffect, useLayoutEffect, useRef, useState, type ReactNode } from 'react';
import { createPortal } from 'react-dom';
import { cn } from './cn';
import { useAnchored } from './useAnchored';

export interface MenuItem {
  label: string;
  onSelect: () => void;
  icon?: ReactNode;
  disabled?: boolean | undefined;
  danger?: boolean | undefined;
  /** A hairline above, where another kind of actions begins. */
  ruled?: boolean | undefined;
  /** Under its label: what it does. */
  help?: string | undefined;
  /** One of several to pick from: whether it is the picked one. */
  isPicked?: boolean | undefined;
  /** Over the item: what this one and those below it are. */
  heading?: string | undefined;
}

const enabledItems = (list: HTMLElement): HTMLButtonElement[] => [
  ...list.querySelectorAll<HTMLButtonElement>('button:not(:disabled)'),
];

/**
 * What a key does in an open menu of `count` actions with the focus on the one at `at` (-1: on
 * none): closes it, goes to an action, or nothing of the menu's own (null).
 */
export function menuKey(key: string, at: number, count: number): 'close' | number | null {
  if (key === 'Escape' || key === 'Tab') return 'close';
  if (count === 0) return null;
  if (key === 'ArrowDown') return (at + 1) % count;
  if (key === 'ArrowUp') return at <= 0 ? count - 1 : at - 1;
  if (key === 'Home') return 0;
  return key === 'End' ? count - 1 : null;
}

/** Whether something was done in a menu or to the button that opens one, not in what holds it. */
export const isOfMenu = (target: EventTarget): boolean =>
  (target as Element).closest('[aria-haspopup="menu"], [role="menu"]') !== null;

/** Places the list by its button, gives it the focus and closes it on a press elsewhere. */
function usePlacedList(anchor: HTMLElement, onClose: (refocus: boolean) => void) {
  const [away] = useState(() => () => onClose(false));
  const { panel: list, place } = useAnchored<HTMLDivElement>(anchor, away);
  // Only once it is placed: until then it is hidden, and nothing hidden takes the focus.
  useLayoutEffect(() => {
    if (place && list.current) enabledItems(list.current)[0]?.focus({ preventScroll: true });
  }, [place, list]);
  useEffect(() => {
    // On the document, before anything else: the menu has the keys wherever the focus is.
    const keys = (event: KeyboardEvent) => {
      const items = list.current ? enabledItems(list.current) : [];
      const at = items.indexOf(document.activeElement as HTMLButtonElement);
      const step = menuKey(event.key, at, items.length);
      if (step === null) return;
      event.preventDefault();
      event.stopPropagation();
      if (step === 'close') onClose(true);
      else items[step]?.focus();
    };
    document.addEventListener('keydown', keys, true);
    return () => document.removeEventListener('keydown', keys, true);
  }, [onClose, list]);
  return { list, place };
}

/** One line of the menu: an action, or one of the options with a tick at the picked one. */
function MenuRow({ item, onPress }: { item: MenuItem; onPress: () => void }) {
  return (
    <button
      type="button"
      role={item.isPicked === undefined ? 'menuitem' : 'menuitemradio'}
      aria-checked={item.isPicked}
      disabled={item.disabled}
      className={cn(
        'flex w-full items-center gap-2 rounded-[7px] px-2.5 py-1.5 text-left outline-none hover:bg-hover focus-visible:bg-hover disabled:opacity-40',
        item.danger && 'text-rd',
        item.ruled && 'mt-1 border-t border-line',
      )}
      onClick={onPress}
    >
      {item.isPicked !== undefined && (
        <Check size={15} className={cn('shrink-0', !item.isPicked && 'invisible')} />
      )}
      {item.icon}
      <span className="min-w-0">
        <span className="block truncate">{item.label}</span>
        {item.help && <span className="block text-xs text-mu">{item.help}</span>}
      </span>
    </button>
  );
}

function MenuList({
  label,
  anchor,
  items,
  note,
  onClose,
}: {
  label: string;
  anchor: HTMLElement;
  items: readonly MenuItem[];
  note: string | undefined;
  onClose: (refocus: boolean) => void;
}) {
  const { list, place } = usePlacedList(anchor, onClose);
  return createPortal(
    <div
      ref={list}
      role="menu"
      aria-label={label}
      className="fixed z-50 max-h-[70vh] min-w-44 max-w-72 overflow-y-auto rounded-panel border border-line bg-raised p-1 text-[13px] text-tx shadow-[var(--shadow-float)]"
      style={place ?? { left: 0, top: 0, visibility: 'hidden' }}
      onKeyDown={(event) => event.stopPropagation()}
    >
      {items.map((item, index) => (
        <Fragment key={`${index} ${item.label}`}>
          {item.heading && (
            <p
              className={cn(
                'px-2.5 pb-1 pt-1.5 text-xs text-mu',
                index > 0 && 'mt-1 border-t border-line',
              )}
            >
              {item.heading}
            </p>
          )}
          <MenuRow
            item={item}
            onPress={() => {
              onClose(true);
              item.onSelect();
            }}
          />
        </Fragment>
      ))}
      {note && <p className="px-2.5 pb-1.5 pt-1 text-xs text-mu">{note}</p>}
    </div>,
    document.body,
  );
}

/**
 * A button that opens a short list of actions. Arrows walk it, Escape and a press outside close
 * it, and the focus goes back to the button.
 */
export function Menu({
  label,
  items,
  note,
  children = <MoreHorizontal size={16} />,
  className = 'btn btn-ghost btn-icon',
}: {
  label: string;
  items: readonly MenuItem[];
  /** Under the actions: why some of them are off. */
  note?: string | undefined;
  children?: ReactNode;
  className?: string;
}) {
  const button = useRef<HTMLButtonElement>(null);
  const [open, setOpen] = useState(false);
  const [close] = useState(() => (refocus: boolean) => {
    setOpen(false);
    if (refocus) button.current?.focus({ preventScroll: true });
  });
  return (
    <>
      <button
        ref={button}
        type="button"
        className={className}
        aria-label={label}
        title={label}
        aria-haspopup="menu"
        aria-expanded={open}
        onClick={() => setOpen((now) => !now)}
      >
        {children}
      </button>
      {open && button.current && (
        <MenuList {...{ label, items, note }} anchor={button.current} onClose={close} />
      )}
    </>
  );
}
