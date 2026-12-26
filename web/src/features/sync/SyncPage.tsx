import { ArrowLeft } from 'lucide-react';
import { Link } from 'react-router-dom';
import { PageHeader } from '../../ui/States';
import { OverviewCard } from './OverviewCard';
import { ServerCard } from './ServerCard';
import { t } from '../../text/text';

/** What the server holds and which server it is. */
export function SyncSection() {
  return (
    <div className="space-y-6">
      <OverviewCard />
      <ServerCard />
    </div>
  );
}

/** The same on a page of its own, below `lg`. */
export function SyncPage() {
  return (
    <>
      <PageHeader
        title={t('Sync')}
        back={
          <Link to="/profile" className="link inline-flex items-center gap-1 text-sm">
            <ArrowLeft size={14} /> {t('Profile')}
          </Link>
        }
      />
      <SyncSection />
    </>
  );
}
