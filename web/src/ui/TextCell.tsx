import { useState, type InputHTMLAttributes, type KeyboardEvent } from 'react';
import { cn } from './cn';

/**
 * A value edited where it stands: nothing changes until the lifter leaves the field or presses
 * Enter, Escape takes the typing back, and a text that means nothing is marked and never kept.
 */
export function TextCell({
  value,
  label,
  onCommit,
  isValid = () => true,
  boxed = false,
  look = cn('cell-field', boxed && 'cell-field-boxed'),
  className,
  ...input
}: Omit<InputHTMLAttributes<HTMLInputElement>, 'value' | 'onChange' | 'onBlur'> & {
  value: string;
  label: string;
  onCommit: (text: string) => void;
  isValid?: (text: string) => boolean;
  /** With its line always there, as in a form; in a table it comes with the pointer or focus. */
  boxed?: boolean;
  /** Another look than a cell's, such as the phone's `field`. */
  look?: string;
}) {
  const [typed, setTyped] = useState<string | null>(null);
  const wrong = typed !== null && !isValid(typed);
  const commit = () => {
    setTyped(null);
    if (typed !== null && !wrong && typed.trim() !== value.trim()) onCommit(typed);
  };
  const onKeyDown = (event: KeyboardEvent<HTMLInputElement>) => {
    if (event.key === 'Enter' && wrong) {
      // Stays to be put right; leaving the field takes the old value back.
      event.stopPropagation();
      return;
    }
    if (event.key === 'Enter') commit();
    if (event.key === 'Escape' && typed !== null) {
      event.stopPropagation();
      setTyped(null);
    }
    input.onKeyDown?.(event);
  };
  return (
    <input
      {...input}
      type="text"
      autoComplete="off"
      spellCheck={false}
      aria-label={label}
      aria-invalid={wrong || undefined}
      data-typing={typed !== null || undefined}
      title={input.title ?? (value || undefined)}
      className={cn(look, className)}
      value={typed ?? value}
      onChange={(event) => setTyped(event.target.value)}
      onFocus={(event) => {
        event.target.select();
        input.onFocus?.(event);
      }}
      onBlur={commit}
      onKeyDown={onKeyDown}
    />
  );
}
