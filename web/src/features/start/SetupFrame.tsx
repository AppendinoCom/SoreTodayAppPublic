import { ArrowLeft, Check, ChevronRight } from 'lucide-react';
import { useEffect, useRef, type ReactNode } from 'react';
import { LanguageSelect } from '../../ui/LanguageSelect';
import { cn } from '../../ui/cn';
import { t } from '../../text/text';

/** The page of the first start: one narrow column, with the way out at the top. */
export function SetupFrame({
  leaveLabel,
  onLeave,
  children,
}: {
  leaveLabel: string;
  onLeave: () => void;
  children: ReactNode;
}) {
  return (
    <main className="mx-auto min-h-screen w-full max-w-[600px] px-4 pb-16 pt-4 sm:px-6 lg:pt-8">
      <header className="flex items-start justify-between gap-3">
        <span className="flex shrink-0 items-center gap-2 font-semibold">
          <img src="/brand-mark.png" alt="" className="-ml-1.5 h-8 w-8 object-contain" />
          Sore Today
        </span>
        {/* On a phone the way out goes under the language where its words are long. */}
        <span className="flex min-w-0 flex-wrap items-center justify-end gap-x-2 gap-y-1">
          <LanguageSelect className="py-1.5" />
          <button type="button" className="btn btn-ghost -mr-3" onClick={onLeave}>
            {leaveLabel}
          </button>
        </span>
      </header>
      {children}
    </main>
  );
}

interface StepPageProps {
  number: number;
  count: number;
  title: string;
  hint?: string | undefined;
  onBack: (() => void) | null;
  /** Leaves the question without an answer; null where it has to be answered. */
  onSkip: (() => void) | null;
  /** The button of a page that is not answered by one press. */
  action?: ReactNode;
  children: ReactNode;
}

/** One question. Each new one takes the focus, so the keyboard and a screen reader start there. */
export function StepPage(props: StepPageProps) {
  const { number, count, title, hint, onBack, onSkip, action, children } = props;
  const heading = useRef<HTMLHeadingElement>(null);
  useEffect(() => {
    heading.current?.focus();
    window.scrollTo(0, 0);
  }, [title]);
  return (
    <section aria-labelledby="setup-title" className="mt-8 lg:mt-14">
      <p className="text-xs text-mu">{t('Step {number} of {count}', { number, count })}</p>
      <h1
        id="setup-title"
        ref={heading}
        tabIndex={-1}
        className="mt-1 text-2xl font-semibold tracking-tight outline-none"
      >
        {title}
      </h1>
      {hint && <p className="mt-1 text-sm text-mu">{hint}</p>}
      <div className="mt-6">{children}</div>
      <footer className="mt-6 flex items-center gap-2">
        {onBack && (
          <button type="button" className="btn btn-ghost -ml-3" onClick={onBack}>
            <ArrowLeft size={15} aria-hidden /> {t('Back')}
          </button>
        )}
        <span className="ml-auto flex items-center gap-2">
          {onSkip && (
            <button type="button" className="btn btn-ghost -mr-3" onClick={onSkip}>
              {t('Skip')}
            </button>
          )}
          {action}
        </span>
      </footer>
    </section>
  );
}

/** Answers under each other: cards as in the app, plain rows on the desktop. */
export function OptionList({ children }: { children: ReactNode }) {
  return <ul className="space-y-2.5 lg:space-y-0 lg:border-t lg:border-line">{children}</ul>;
}

/** An answer; pressing it answers and goes on. */
export function OptionRow({
  label,
  hint,
  selected = false,
  disabled = false,
  onSelect,
}: {
  label: string;
  hint: string;
  /** Answered so before. */
  selected?: boolean;
  disabled?: boolean;
  onSelect: () => void;
}) {
  return (
    <li>
      <button
        type="button"
        disabled={disabled}
        aria-pressed={selected}
        onClick={onSelect}
        className={cn(
          'group flex w-full items-center gap-3 rounded-tile border bg-card p-4 text-left transition-colors',
          'lg:rounded-none lg:border-0 lg:border-b lg:border-line lg:bg-transparent lg:px-0 lg:py-3.5 lg:hover:bg-transparent',
          selected ? 'border-ac/50' : 'border-bd hover:bg-seg/40',
        )}
      >
        <span className="min-w-0 flex-1">
          <span className="block text-[15px] font-medium lg:group-hover:underline">{label}</span>
          <span className="mt-0.5 block text-[13px] text-mu">{hint}</span>
        </span>
        {selected ? (
          <Check size={17} className="shrink-0 text-acd" aria-hidden />
        ) : (
          <ChevronRight size={17} className="shrink-0 text-mu group-hover:text-tx" aria-hidden />
        )}
      </button>
    </li>
  );
}
