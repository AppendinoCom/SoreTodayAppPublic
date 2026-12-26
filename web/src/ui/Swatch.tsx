import { cn } from './cn';

/** The colour of a band or of a value to pick; an empty ring where it has none. */
export function Swatch({
  color,
  className,
}: {
  color: string | null | undefined;
  className?: string | undefined;
}) {
  return (
    <span
      className={cn(
        'inline-block h-3.5 w-3.5 shrink-0 rounded-full border',
        color ? 'border-bds' : 'border-dashed border-line-strong',
        className,
      )}
      style={color ? { backgroundColor: color } : undefined}
      aria-hidden
    />
  );
}
