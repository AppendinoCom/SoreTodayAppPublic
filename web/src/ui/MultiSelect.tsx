import { ChevronDown } from 'lucide-react';
import { useEffect, useId, useRef, useState, type CSSProperties } from 'react';
import { createPortal } from 'react-dom';
import { cn } from './cn';
import { useAnchored } from './useAnchored';
import { t } from '../text/text';

export interface ManyOption {
  value: string;
  label: string;
  /** How many it would leave. */
  count?: number | undefined;
}

export interface ManyGroup {
  /** Over its options; none for a list of one kind. */
  title?: string | undefined;
  options: readonly ManyOption[];
}

/** Longer lists scroll. */
const TALLEST = 520;

interface ListProps {
  label: string;
  /** Asked for only while the list is open: counting may take a while. */
  groups: () => readonly ManyGroup[];
  value: readonly string[];
  onChange: (value: string[]) => void;
}

function Tick({
  option: { value, label, count },
  isOn,
  onToggle,
}: {
  option: ManyOption;
  isOn: boolean;
  onToggle: (value: string) => void;
}) {
  return (
    <label
      className={cn(
        'flex cursor-pointer items-center gap-2.5 rounded-[7px] px-2 py-1.5 text-[13.5px] hover:bg-hover',
        count === 0 && !isOn && 'text-li',
      )}
    >
      <input
        type="checkbox"
        className="h-4 w-4 shrink-0 accent-[var(--ac)]"
        checked={isOn}
        onChange={() => onToggle(value)}
      />
      <span className="min-w-0 flex-1 truncate">{label}</span>
      {count !== undefined && <span className="text-xs tabular-nums text-mu">{count}</span>}
    </label>
  );
}

/** The open list by its field: the focus goes into it, Escape gives it back. */
function useOpenList(anchor: HTMLElement, onClose: (refocus: boolean) => void) {
  const [away] = useState(() => () => onClose(false));
  const { panel, place } = useAnchored<HTMLDivElement>(anchor, away, 'start');
  useEffect(() => {
    if (place) panel.current?.querySelector('input')?.focus({ preventScroll: true });
  }, [place, panel]);
  useEffect(() => {
    // Before a dialog it lies over: Escape closes the list first.
    const keys = (event: KeyboardEvent) => {
      if (event.key !== 'Escape') return;
      event.stopPropagation();
      onClose(true);
    };
    document.addEventListener('keydown', keys, true);
    return () => document.removeEventListener('keydown', keys, true);
  }, [onClose]);
  const style: CSSProperties = {
    width: anchor.offsetWidth,
    ...(place ?? { left: 0, top: 0, visibility: 'hidden' }),
    maxHeight: Math.min(place?.maxHeight ?? TALLEST, TALLEST),
  };
  return { panel, style };
}

function ManyList({
  id,
  anchor,
  label,
  groups,
  value,
  onChange,
  onClose,
}: ListProps & { id: string; anchor: HTMLElement; onClose: (refocus: boolean) => void }) {
  const { panel, style } = useOpenList(anchor, onClose);
  const toggle = (one: string) =>
    onChange(value.includes(one) ? value.filter((other) => other !== one) : [...value, one]);
  return createPortal(
    <div
      ref={panel}
      id={id}
      role="group"
      aria-label={label}
      className="scrollbar-thin fixed z-50 min-w-56 max-w-80 overflow-y-auto rounded-panel border border-line bg-raised p-1 text-tx shadow-[var(--shadow-float)]"
      style={style}
    >
      {groups().map(({ title, options }, index) => (
        <div key={title ?? index}>
          {title && <p className="px-2 pb-0.5 pt-2 text-xs text-mu">{title}</p>}
          {options.map((option) => (
            <Tick
              key={option.value}
              option={option}
              isOn={value.includes(option.value)}
              onToggle={toggle}
            />
          ))}
        </div>
      ))}
      {value.length > 0 && (
        <div className="sticky -bottom-1 -mx-1 -mb-1 border-t border-line bg-raised px-3 py-2">
          <button type="button" className="link text-[13px]" onClick={() => onChange([])}>
            {t('Clear')}
          </button>
        </div>
      )}
    </div>,
    document.body,
  );
}

/** A field that takes several of the things it lists; it says which, or how many, are picked. */
export function MultiSelect({
  all,
  text,
  className,
  ...list
}: ListProps & {
  /** What it says with nothing picked: "All muscles". */
  all: string;
  /** What it says of the picked ones. */
  text: string;
  className?: string | undefined;
}) {
  const id = useId();
  const button = useRef<HTMLButtonElement>(null);
  const [open, setOpen] = useState(false);
  const [close] = useState(() => (refocus: boolean) => {
    setOpen(false);
    if (refocus) button.current?.focus({ preventScroll: true });
  });
  const isPicked = list.value.length > 0;
  return (
    <>
      <button
        ref={button}
        type="button"
        className={cn('field flex min-w-0 items-center gap-2 text-left', className)}
        aria-label={`${list.label}: ${isPicked ? text : all}`}
        aria-expanded={open}
        aria-controls={open ? id : undefined}
        onClick={() => setOpen((now) => !now)}
      >
        <span className={cn('min-w-0 flex-1 truncate', !isPicked && 'text-mu')}>
          {isPicked ? text : all}
        </span>
        <ChevronDown size={15} className="shrink-0 text-li" aria-hidden />
      </button>
      {open && button.current && (
        <ManyList {...list} id={id} anchor={button.current} onClose={close} />
      )}
    </>
  );
}
