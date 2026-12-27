import { ChevronRight } from 'lucide-react';
import type { ReactNode } from 'react';
import { cn } from './cn';
import type { AnyIcon } from './drawnIcon';
import { Segmented, type SegmentOption } from './Segmented';

export type Tone = 'ac' | 'bl' | 'pu' | 'am' | 'gr' | 'rd' | 'ex' | 'mu';

const TONES: Record<Tone, string> = {
  ac: 'bg-acl text-acd',
  bl: 'bg-bll text-bl',
  pu: 'bg-pul text-pu',
  am: 'bg-aml text-am',
  gr: 'bg-grl text-gr',
  rd: 'bg-rdl text-rd',
  ex: 'bg-exl text-ex',
  mu: 'bg-seg text-mu',
};

/** The app's coloured icon of a row; the desktop's rows are words. */
export function IconBadge({ icon: Icon, tone = 'mu' }: { icon: AnyIcon; tone?: Tone }) {
  return (
    <span
      className={cn(
        'grid h-9 w-9 shrink-0 place-items-center rounded-[11px] lg:hidden',
        TONES[tone],
      )}
    >
      <Icon size={19} />
    </span>
  );
}

/** The app's SettingsGroup: a label over a card of rows; on the desktop a section of rows. */
export function SettingsGroup({
  label,
  children,
  description,
}: {
  label: string;
  children: ReactNode;
  description?: string | undefined;
}) {
  return (
    <section className="mb-5 lg:mb-9">
      <h2 className="mb-2.5 px-1 text-[13px] font-medium text-mu lg:mb-0 lg:border-b lg:border-line lg:px-0 lg:pb-2 lg:text-section-title lg:text-tx">
        {label}
      </h2>
      {description && <p className="mb-2.5 px-1 text-xs text-mu lg:px-0">{description}</p>}
      <div className="card card-rows">{children}</div>
    </section>
  );
}

/** What another setting switches off: `rows` for rows inside a group, else whole groups. */
export function Dimmed({
  when,
  rows = false,
  children,
}: {
  when: boolean;
  rows?: boolean;
  children: ReactNode;
}) {
  return (
    <div
      className={cn(
        'transition-opacity',
        rows && 'card-rows',
        when && 'pointer-events-none opacity-40',
      )}
      aria-disabled={when}
    >
      {children}
    </div>
  );
}

export function Toggle({
  checked,
  onChange,
  label,
  disabled = false,
}: {
  checked: boolean;
  onChange: (value: boolean) => void;
  label: string;
  disabled?: boolean | undefined;
}) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={checked}
      aria-label={label}
      disabled={disabled}
      onClick={(event) => {
        event.stopPropagation();
        onChange(!checked);
      }}
      className={cn(
        'relative h-[30px] w-[50px] shrink-0 rounded-full border p-[3px] transition-colors',
        'lg:h-[22px] lg:w-[38px] lg:p-[2px]',
        checked ? 'border-transparent bg-ac' : 'border-bds bg-seg',
      )}
    >
      <span
        className={cn(
          'block h-[22px] w-[22px] rounded-full bg-white shadow-[var(--shadow-card)] transition-transform lg:h-4 lg:w-4',
          checked ? 'translate-x-5 lg:translate-x-4' : 'translate-x-0',
        )}
      />
    </button>
  );
}

interface RowProps {
  icon: AnyIcon;
  tone?: Tone;
  title: string;
  subtitle?: string | undefined;
  value?: string | undefined;
  trailing?: ReactNode | undefined;
  onClick?: (() => void) | undefined;
  danger?: boolean | undefined;
}

/** The name of a setting with its quiet line, taking the room the control leaves. */
export function RowText({
  icon,
  tone = 'mu',
  title,
  subtitle,
  danger = false,
}: Pick<RowProps, 'icon' | 'tone' | 'title' | 'subtitle' | 'danger'>) {
  return (
    <>
      <IconBadge icon={icon} tone={danger ? 'rd' : tone} />
      <span className="min-w-0 flex-1">
        <span className={cn('block text-[15px] font-medium lg:text-[13.5px]', danger && 'text-rd')}>
          {title}
        </span>
        {subtitle && (
          <span className="mt-0.5 block text-xs text-mu lg:text-[12.5px]">{subtitle}</span>
        )}
      </span>
    </>
  );
}

function RowBody({
  value,
  trailing,
  chevron,
  ...text
}: Omit<RowProps, 'onClick'> & { chevron: boolean }) {
  return (
    <>
      <RowText {...text} />
      {value !== undefined && (
        <span className="shrink-0 text-sm text-mu lg:text-[13.5px]">{value}</span>
      )}
      {trailing ??
        (chevron && (
          <ChevronRight size={20} className="shrink-0 text-li lg:h-4 lg:w-4" aria-hidden />
        ))}
    </>
  );
}

export const ROW = 'flex w-full items-center gap-3.5 px-4 py-[13px] text-left lg:py-2.5';

export function SettingsRow({ onClick, ...row }: RowProps) {
  const body = <RowBody {...row} chevron={onClick !== undefined} />;
  if (!onClick) return <div className={ROW}>{body}</div>;
  return (
    <button
      type="button"
      className={cn(ROW, 'transition-colors hover:bg-seg/50 lg:hover:bg-hover')}
      onClick={onClick}
    >
      {body}
    </button>
  );
}

/**
 * A row with a switch. The switch is the row's only button (a button may not hold another one);
 * a click anywhere else on the row flips it too.
 */
export function SwitchRow({
  checked,
  onChange,
  ...row
}: Omit<RowProps, 'value' | 'trailing' | 'onClick'> & {
  checked: boolean;
  onChange: (value: boolean) => void;
}) {
  return (
    <div
      className={cn(ROW, 'cursor-pointer transition-colors hover:bg-seg/50 lg:hover:bg-hover')}
      onClick={() => onChange(!checked)}
    >
      <RowBody
        {...row}
        chevron={false}
        trailing={<Toggle checked={checked} onChange={onChange} label={row.title} />}
      />
    </div>
  );
}

export function ChoiceRow<T extends string>({
  icon,
  tone = 'mu',
  title,
  hint,
  options,
  value,
  onChange,
  long = false,
}: {
  icon: AnyIcon;
  tone?: Tone;
  title: string;
  hint?: string | undefined;
  /** The choices are words too long for one line of a phone: two in a line there. */
  long?: boolean;
  options: readonly SegmentOption<T>[];
  value: T;
  onChange: (value: T) => void;
}) {
  return (
    <div className="px-4 py-[13px] lg:flex lg:flex-wrap lg:items-center lg:gap-x-6 lg:gap-y-1 lg:py-2.5">
      <div className="flex items-center gap-3.5 lg:min-w-0 lg:flex-1 lg:basis-56">
        <RowText icon={icon} tone={tone} title={title} />
      </div>
      <Segmented
        options={options}
        value={value}
        onChange={onChange}
        className={cn('mt-3 lg:mt-0', long && 'max-lg:grid max-lg:grid-cols-2')}
      />
      {hint && <p className="mt-2 text-xs text-mu lg:mt-0 lg:w-full lg:text-[12.5px]">{hint}</p>}
    </div>
  );
}
