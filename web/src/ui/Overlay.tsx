import { X } from 'lucide-react';
import { useEffect, useRef, useState, type ReactNode } from 'react';
import { createPortal } from 'react-dom';
import { cn } from './cn';
import { t } from '../text/text';

interface OverlayProps {
  open: boolean;
  title: string;
  subtitle?: string | undefined;
  onClose: () => void;
  children: ReactNode;
  footer?: ReactNode | undefined;
  wide?: boolean | undefined;
}

/** The dialogs on screen, the last opened on top. */
const onScreen: object[] = [];

/** Escape closes the dialog on top, not the one it was opened from as well. */
function useEscape(onClose: () => void): void {
  const [self] = useState(() => ({}));
  useEffect(() => {
    onScreen.push(self);
    return () => void onScreen.splice(onScreen.indexOf(self), 1);
  }, [self]);
  useEffect(() => {
    const listener = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && onScreen.at(-1) === self) onClose();
    };
    document.addEventListener('keydown', listener);
    const previous = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => {
      document.removeEventListener('keydown', listener);
      document.body.style.overflow = previous;
    };
  }, [onClose, self]);
}

type Focusable = Pick<HTMLElement, 'focus' | 'isConnected'>;

/**
 * Moves the focus into a dialog that has opened, unless a field in it has taken it already: what
 * is typed must not land in the page behind. The answer gives it back to where it was, once the
 * dialog is gone.
 */
export function holdFocus(
  dialog: Pick<HTMLElement, 'focus' | 'contains' | 'isConnected'>,
  before: (Focusable & Node) | null,
  now: Element | null,
): () => void {
  if (!dialog.contains(now)) dialog.focus({ preventScroll: true });
  return () => {
    if (!dialog.isConnected && before?.isConnected) before.focus({ preventScroll: true });
  };
}

function useFocusInside() {
  const dialog = useRef<HTMLElement>(null);
  // Read before the dialog is drawn: a field with autoFocus takes the focus as it appears.
  const [before] = useState(() => document.activeElement);
  useEffect(() => {
    if (!dialog.current) return;
    const origin = before instanceof HTMLElement ? before : null;
    return holdFocus(dialog.current, origin, document.activeElement);
  }, [before]);
  return dialog;
}

/** On the body, not in the page it was opened from: no margin or edge of that page reaches it. */
function OverlayFrame({
  title,
  subtitle,
  onClose,
  children,
  footer,
  className,
}: Omit<OverlayProps, 'open'> & { className: string }) {
  useEscape(onClose);
  const dialog = useFocusInside();
  return createPortal(
    <div
      className="fixed inset-0 z-50 flex bg-scrim"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose();
      }}
    >
      <section
        ref={dialog}
        tabIndex={-1}
        role="dialog"
        aria-modal="true"
        aria-label={title}
        className={cn(
          'flex flex-col overflow-hidden bg-card text-tx shadow-[var(--shadow-float)] outline-none',
          className,
        )}
      >
        <header className="flex items-start justify-between gap-4 border-b border-divider px-5 py-4">
          <div>
            <h2 className="text-lg font-semibold leading-tight lg:text-[15px]">{title}</h2>
            {subtitle && <p className="mt-0.5 text-sm text-mu lg:text-[13px]">{subtitle}</p>}
          </div>
          <button
            type="button"
            className="btn btn-ghost btn-icon"
            aria-label={t('Close')}
            onClick={onClose}
          >
            <X size={18} />
          </button>
        </header>
        <div className="scrollbar-thin flex-1 overflow-y-auto px-5 py-4">{children}</div>
        {footer && (
          <footer className="flex flex-wrap justify-end gap-2 border-t border-divider px-5 py-3">
            {footer}
          </footer>
        )}
      </section>
    </div>,
    document.body,
  );
}

/** Centered dialog for forms and confirmations. */
export function Modal(props: OverlayProps & { large?: boolean }) {
  const { large, open, ...rest } = props;
  if (!open) return null;
  return (
    <OverlayFrame
      {...rest}
      className={cn(
        'm-auto max-h-[calc(100%-2rem)] w-[calc(100%-2rem)] rounded-tile',
        'lg:max-h-[calc(100%-4rem)] lg:rounded-panel lg:border lg:border-line',
        large ? 'max-w-3xl' : 'max-w-lg',
      )}
    />
  );
}

/** Right-side drawer for editing one slot or exercise. */
export function Drawer({ open, ...rest }: OverlayProps) {
  if (!open) return null;
  return (
    <OverlayFrame
      {...rest}
      className="ml-auto h-full max-h-full w-full max-w-xl border-l border-bds sm:rounded-l-tile lg:rounded-none lg:border-line"
    />
  );
}
