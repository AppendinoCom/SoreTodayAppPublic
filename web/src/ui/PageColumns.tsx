import type { ReactNode } from 'react';

/**
 * A page of a main column and a side one with a hairline between them; the side goes below the
 * main column while the window is too narrow for both (`wide`).
 */
export function PageColumns({ main, aside }: { main: ReactNode; aside: ReactNode }) {
  return (
    <div className="grid gap-y-4 lg:gap-y-8 wide:grid-cols-[minmax(0,1fr)_320px] wide:gap-x-10">
      <div className="min-w-0 space-y-4 lg:space-y-8">{main}</div>
      <div className="min-w-0 space-y-4 lg:space-y-8 wide:border-l wide:border-line wide:pl-8">
        {aside}
      </div>
    </div>
  );
}
