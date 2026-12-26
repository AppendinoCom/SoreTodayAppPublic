import { ArrowLeft } from 'lucide-react';
import { Link, useSearchParams } from 'react-router-dom';
import { useCoachProfile } from '../../coaching/useCoaching';
import { PageColumns } from '../../ui/PageColumns';
import { Segmented } from '../../ui/Segmented';
import { PageHeader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { ApiKeysCard } from './ApiKeysCard';
import { GoodToKnow } from './GoodToKnow';
import { ApiReference } from './reference/ApiReference';
import { StartSection } from './StartSection';
import { t } from '../../text/text';

type View = 'keys' | 'reference';
const VIEWS: { value: View; label: string }[] = [
  { value: 'keys', label: t('API keys') },
  { value: 'reference', label: t('API reference') },
];

function KeysView() {
  const isCoach = useCoachProfile().data?.coach_mode ?? false;
  return (
    <PageColumns
      main={
        <>
          <ApiKeysCard />
          <StartSection />
        </>
      }
      aside={<GoodToKnow isCoach={isCoach} />}
    />
  );
}

/** The public API for programs of one's own: keys, how to begin, and every call it has. */
export function DevelopersPage() {
  const [query, setQuery] = useSearchParams();
  const desktop = useDesktop();
  const view: View = query.get('view') === 'reference' ? 'reference' : 'keys';
  return (
    <>
      <PageHeader
        title={t('Developer')}
        back={
          desktop ? undefined : (
            <Link to="/profile" className="link inline-flex items-center gap-1 text-sm">
              <ArrowLeft size={14} /> {t('Profile')}
            </Link>
          )
        }
      />
      <Segmented
        className="mb-6"
        options={VIEWS}
        value={view}
        onChange={(next) => setQuery(next === 'keys' ? {} : { view: next })}
      />
      {view === 'reference' ? <ApiReference /> : <KeysView />}
    </>
  );
}
