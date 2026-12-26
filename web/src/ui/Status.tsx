import type { ReactNode } from 'react';
import { cn } from './cn';

export type StatusTone = 'ok' | 'warn' | 'bad' | 'ac' | 'bl' | 'quiet';

const TONE: Record<StatusTone, string> = {
  ok: 'status-ok',
  warn: 'status-warn',
  bad: 'status-bad',
  ac: 'status-ac',
  bl: 'status-bl',
  quiet: '',
};

/** A state as a dot in its colour and a word (DESIGN_STANDARDS.md §2): never a filled pill. */
export function Status({
  tone = 'quiet',
  children,
  className,
}: {
  tone?: StatusTone | undefined;
  children: ReactNode;
  className?: string | undefined;
}) {
  return <span className={cn('status', TONE[tone], className)}>{children}</span>;
}
