import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { Place } from './places';

/** How a place of the plan opens: a page of its own, or a part of the editor the check is in. */
export type OpenPlace = { to: (place: Place) => string } | { run: (place: Place) => void };

export function PlaceLink({
  place,
  opens,
  className,
  children,
}: {
  place: Place;
  opens: OpenPlace;
  className?: string;
  children: ReactNode;
}) {
  if ('to' in opens)
    return (
      <Link to={opens.to(place)} className={className}>
        {children}
      </Link>
    );
  return (
    <button type="button" className={className} onClick={() => opens.run(place)}>
      {children}
    </button>
  );
}

/** Makes the whole row the link; the row itself is `relative`. */
export const ROW_LINK =
  "text-left outline-none after:absolute after:inset-0 after:content-[''] focus-visible:after:outline focus-visible:after:outline-2 focus-visible:after:-outline-offset-2 focus-visible:after:outline-ac";
