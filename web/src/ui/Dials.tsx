import type { ReactNode } from 'react';
import { cn } from './cn';

export interface DialTone {
  stroke: string;
  text: string;
  tint: string;
}

export const DIAL_TONES: Record<'ac' | 'bl' | 'pu' | 'am' | 'gr' | 'rd' | 'ex' | 'mu', DialTone> = {
  ac: { stroke: 'var(--ac)', text: 'var(--acd)', tint: 'var(--acl)' },
  bl: { stroke: 'var(--bl)', text: 'var(--bl)', tint: 'var(--bll)' },
  pu: { stroke: 'var(--pu)', text: 'var(--pu)', tint: 'var(--pul)' },
  am: { stroke: 'var(--am)', text: 'var(--am)', tint: 'var(--aml)' },
  gr: { stroke: 'var(--gr)', text: 'var(--gr)', tint: 'var(--grl)' },
  rd: { stroke: 'var(--rd)', text: 'var(--rd)', tint: 'var(--rdl)' },
  ex: { stroke: 'var(--ex)', text: 'var(--ex)', tint: 'var(--exl)' },
  mu: { stroke: 'var(--mu)', text: 'var(--mu)', tint: 'var(--seg)' },
};

/** A range to aim for on the ring, 0 to 1. */
export interface DialTarget {
  low: number;
  high: number;
}

function DialRing({
  size,
  stroke,
  fraction,
  tone,
  target,
}: {
  size: number;
  stroke: number;
  fraction: number | null;
  tone: keyof typeof DIAL_TONES;
  target?: DialTarget | undefined;
}) {
  const t = DIAL_TONES[tone];
  const radius = (size - stroke) / 2;
  const circumference = 2 * Math.PI * radius;
  const clamped = Math.max(0, Math.min(1, fraction ?? 0));
  const dash = circumference * clamped;
  const aim = target ? circumference * (target.high - target.low) : 0;
  return (
    <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} className="-rotate-90">
      <circle
        cx={size / 2}
        cy={size / 2}
        r={radius}
        fill="none"
        stroke={t.tint}
        strokeWidth={stroke}
      />
      {target && (
        <circle
          cx={size / 2}
          cy={size / 2}
          r={radius}
          fill="none"
          stroke={t.stroke}
          strokeOpacity={0.3}
          strokeWidth={stroke}
          strokeDasharray={`${aim} ${circumference - aim}`}
          strokeDashoffset={-circumference * target.low}
        />
      )}
      {dash > 0 && (
        <circle
          cx={size / 2}
          cy={size / 2}
          r={radius}
          fill="none"
          stroke={t.stroke}
          strokeWidth={stroke}
          strokeLinecap="round"
          strokeDasharray={`${dash} ${circumference - dash}`}
        />
      )}
    </svg>
  );
}

/** A circular progress dial like the app's Sleep, Readiness and Strain dials. */
export function ScoreDial({
  fraction,
  display,
  label,
  caption,
  tone = 'ac',
  size = 132,
  stroke = 11,
  target,
  children,
}: {
  fraction: number | null;
  display: string;
  label: string;
  caption?: string | undefined;
  tone?: keyof typeof DIAL_TONES;
  size?: number;
  stroke?: number;
  target?: DialTarget | undefined;
  children?: ReactNode;
}) {
  const t = DIAL_TONES[tone];
  return (
    <div className="flex flex-col items-center text-center">
      <div className="relative" style={{ width: size, height: size }}>
        <DialRing size={size} stroke={stroke} fraction={fraction} tone={tone} target={target} />
        <div className="absolute inset-0 flex flex-col items-center justify-center">
          {children ?? (
            <>
              <span
                className={cn(
                  'whitespace-nowrap font-semibold leading-none tabular-nums',
                  display.length > 5 ? 'text-[19px]' : 'text-[26px]',
                )}
                style={{ color: t.text }}
              >
                {display}
              </span>
              <span className="mt-1 text-[11px] font-semibold uppercase tracking-[0.06em] text-mu">
                {label}
              </span>
            </>
          )}
        </div>
      </div>
      {caption && <p className="mt-2 text-xs text-mu">{caption}</p>}
    </div>
  );
}
