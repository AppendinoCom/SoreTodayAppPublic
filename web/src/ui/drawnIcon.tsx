import type { ComponentType, ReactNode } from 'react';

/**
 * What the icons drawn for Sore Today share (docs/DESIGN_STANDARDS.md §3): a 20-unit grid, a 1.5
 * outline with round ends, motifs from the gym, and in each one a heavier part: the weight.
 */
interface DrawnIconProps {
  size?: number;
  className?: string;
}

/** A drawn icon or one of `lucide-react`, for the lists that hold both. */
export type AnyIcon = ComponentType<DrawnIconProps & { strokeWidth?: number }>;

/** The heavier part, when it is a shape and not a line. */
export const SOLID = { fill: 'currentColor', stroke: 'none' } as const;

export function drawnIcon(name: string, drawing: ReactNode) {
  function Icon({ size = 18, className }: DrawnIconProps) {
    return (
      <svg
        viewBox="0 0 20 20"
        width={size}
        height={size}
        fill="none"
        stroke="currentColor"
        strokeWidth={1.5}
        strokeLinecap="round"
        strokeLinejoin="round"
        className={className}
        aria-hidden="true"
      >
        {drawing}
      </svg>
    );
  }
  Icon.displayName = `${name}Icon`;
  return Icon;
}
