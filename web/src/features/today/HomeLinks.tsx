import { Link } from 'react-router-dom';
import type { HomeLink } from './homeView';

/** Where today's training opens, after its Start. */
export function HomeLinks({ links }: { links: readonly HomeLink[] }) {
  return links.map(({ label, to, isMain = false }) => (
    <Link key={to} to={to} className={isMain ? 'btn btn-primary' : 'btn btn-secondary'}>
      {label}
    </Link>
  ));
}
