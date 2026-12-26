import type { ReactNode } from 'react';

interface DataRowProps {
  label: string;
  hint: ReactNode;
  /** What can be done with it, at the end of the row. */
  children: ReactNode;
}

/** The rows of a data section, one hairline between two. */
export const DataRows = ({ children }: { children: ReactNode }) => (
  <ul className="-my-2">{children}</ul>
);

/** One kind of data: what it is, and what can be done with it. */
export function DataRow({ label, hint, children }: DataRowProps) {
  return (
    <li className="flex min-h-12 items-center gap-4 border-b border-divider py-2 last:border-b-0 lg:border-line">
      <div className="min-w-0 flex-1">
        <p className="text-[15px] font-medium lg:text-[13.5px]">{label}</p>
        <div className="text-[13px] text-mu">{hint}</div>
      </div>
      {children}
    </li>
  );
}
