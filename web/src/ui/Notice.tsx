import { AlertCircle, CheckCircle2, Info, X } from 'lucide-react';
import {
  createContext,
  useCallback,
  useContext,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from 'react';
import { cn } from './cn';
import { t } from '../text/text';

type NoticeKind = 'success' | 'info' | 'error';

/** A button in the notice, such as Undo. */
export interface NoticeAction {
  label: string;
  onClick: () => void;
}

export interface NoticeItem {
  id: number;
  kind: NoticeKind;
  message: string;
  action?: NoticeAction | undefined;
}

interface NoticeApi {
  show(message: string, kind?: NoticeKind, action?: NoticeAction): void;
  error(error: unknown): void;
  /** Takes away what is on screen: before another try at what an error was about. */
  clear(): void;
}

const NoticeContext = createContext<NoticeApi | null>(null);

export function errorMessage(error: unknown): string {
  // What browsers say when there is no server or no signal: "Failed to fetch", "Load failed".
  if (error instanceof TypeError && /fetch|load failed|network/i.test(error.message))
    return t('The server could not be reached. Check your connection.');
  if (error instanceof Error) return error.message;
  // Already in words: a message that went through here once stays as it is.
  if (typeof error === 'string' && error !== '') return error;
  return t('Something went wrong');
}

/** The three newest notices; one that says the same again takes the place of the first. */
export function withNotice(items: NoticeItem[], next: NoticeItem): NoticeItem[] {
  const others = items.filter((item) => item.kind !== next.kind || item.message !== next.message);
  return [...others.slice(-2), next];
}

/** Short messages about what just happened; errors stay until dismissed. */
export function NoticeProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<NoticeItem[]>([]);
  const nextId = useRef(1);
  const dismiss = useCallback((id: number) => {
    setItems((current) => current.filter((item) => item.id !== id));
  }, []);
  const push = useCallback(
    (kind: NoticeKind, message: string, action?: NoticeAction) => {
      const id = nextId.current++;
      setItems((current) => withNotice(current, { id, kind, message, action }));
      if (kind !== 'error') {
        const timeout = message.length > 80 || action ? 7000 : 4000;
        window.setTimeout(() => dismiss(id), timeout);
      }
    },
    [dismiss],
  );
  const api = useMemo<NoticeApi>(
    () => ({
      show: (message, kind = 'success', action) => push(kind, message, action),
      error: (error) => push('error', errorMessage(error)),
      clear: () => setItems([]),
    }),
    [push],
  );
  return (
    <NoticeContext.Provider value={api}>
      {children}
      {/* Under the top bar, as in the app: the name of the page and its actions stay in sight. */}
      <div className="pointer-events-none fixed inset-x-0 top-16 z-[70] flex flex-col items-center gap-2 px-3 lg:top-[69px]">
        {items.map((item) => (
          <NoticeBubble key={item.id} item={item} onDismiss={() => dismiss(item.id)} />
        ))}
      </div>
    </NoticeContext.Provider>
  );
}

function NoticeBubble({ item, onDismiss }: { item: NoticeItem; onDismiss: () => void }) {
  const Icon = item.kind === 'error' ? AlertCircle : item.kind === 'info' ? Info : CheckCircle2;
  return (
    <div
      role={item.kind === 'error' ? 'alert' : 'status'}
      className={cn(
        'glass flex max-w-xl items-start gap-2 rounded-2xl px-4 py-2.5 text-sm font-medium text-tx lg:rounded-panel',
        // With nothing to press in it, what lies under it can still be pressed.
        (item.action || item.kind === 'error') && 'pointer-events-auto',
      )}
    >
      <Icon size={17} className={cn('mt-0.5 shrink-0', item.kind === 'error' && 'text-rd')} />
      <span className="flex-1">{item.message}</span>
      {item.action && (
        <button
          type="button"
          className="-my-0.5 shrink-0 font-semibold text-acd hover:underline"
          onClick={() => {
            item.action?.onClick();
            onDismiss();
          }}
        >
          {item.action.label}
        </button>
      )}
      {item.kind === 'error' && (
        <button
          type="button"
          aria-label={t('Dismiss')}
          onClick={onDismiss}
          className="mt-0.5 opacity-70 hover:opacity-100"
        >
          <X size={15} />
        </button>
      )}
    </div>
  );
}

export function useNotice(): NoticeApi {
  const context = useContext(NoticeContext);
  if (!context) throw new Error('useNotice must be used inside NoticeProvider');
  return context;
}
