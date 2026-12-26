import type { ReactNode } from 'react';

export interface Fact {
  label: string;
  value: ReactNode;
  /** A quiet line under the value. */
  note?: string | null | undefined;
}

/** Facts in lines: what each is on the left, its value beside it. */
export function Facts({ facts }: { facts: readonly Fact[] }) {
  return (
    <dl className="text-[15px] lg:text-[13.5px]">
      {facts.map(({ label, value, note }) => (
        <div
          key={label}
          className="grid grid-cols-[minmax(0,1fr)_auto] gap-x-4 border-b border-divider py-3 last:border-b-0 lg:grid-cols-[13rem_minmax(0,1fr)] lg:border-line lg:py-2.5"
        >
          <dt className="lg:text-mu">{label}</dt>
          <dd className="text-right font-medium tabular-nums lg:text-left">{value}</dd>
          {note && (
            <dd className="col-span-full mt-0.5 text-[13px] text-mu lg:col-span-1 lg:col-start-2">
              {note}
            </dd>
          )}
        </div>
      ))}
    </dl>
  );
}
