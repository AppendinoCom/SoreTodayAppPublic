import type { ReactNode } from 'react';
import { createPortal } from 'react-dom';
import type { Reading } from './useReading';

/**
 * The box with the value of the mark that is read. It lies over the whole page, so no table or
 * scroller cuts it off; a screen reader hears the value from the chart itself.
 */
export function ReadingTip({ reading, children }: { reading: Reading; children: ReactNode }) {
  if (reading.active === null) return null;
  return createPortal(
    <div ref={reading.tip} className="chart-tip" aria-hidden>
      {children}
    </div>,
    document.body,
  );
}
