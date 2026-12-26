import { ChevronDown } from 'lucide-react';
import type { ReactNode } from 'react';
import { cn } from './cn';
import { Menu } from './Menu';

export interface MenuOption {
  value: string;
  label: string;
  /** What picking it means, under its name. */
  help?: string | undefined;
  icon?: ReactNode;
}

/** A field that picks one of a few options, each with a line about what it does. */
export function OptionMenu({
  label,
  options,
  value,
  onPick,
  className = 'field',
}: {
  label: string;
  options: readonly MenuOption[];
  value: string;
  onPick: (value: string) => void;
  /** The look of the field where it stands. */
  className?: string | undefined;
}) {
  const option = options.find((each) => each.value === value);
  const picked = option?.label ?? value;
  return (
    <Menu
      label={`${label}: ${picked}`}
      className={cn('flex w-full items-center gap-2 text-left', className)}
      items={options.map((each) => ({
        ...{ label: each.label, help: each.help, icon: each.icon },
        isPicked: each.value === value,
        onSelect: () => each.value !== value && onPick(each.value),
      }))}
    >
      {option?.icon}
      <span className="min-w-0 flex-1 truncate">{picked}</span>
      <ChevronDown size={14} className="shrink-0 text-li" aria-hidden />
    </Menu>
  );
}
