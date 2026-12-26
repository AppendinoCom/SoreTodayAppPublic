import { QueryClient, QueryClientProvider, useQueryClient } from '@tanstack/react-query';
import { useEffect, useState, type ReactNode } from 'react';
import { Outlet, useParams } from 'react-router-dom';
import { ActingFor } from '../auth/AuthProvider';
import { StartContext } from '../live/start/startContext';
import { ErrorState, PageLoader } from '../ui/States';
import { ClientPlaceContext, clientPath } from './clientPlace';
import { personLabel } from './coachingFormat';
import { overviewKeys, useClientSummary } from './useCoachOverview';
import { t } from '../text/text';

/**
 * What is read for the client stays apart from the coach's own data, which has the same keys; what
 * the coach's pages know of the client is read again once this one is left.
 */
function OwnQueries({ clientId, children }: { clientId: string; children: ReactNode }) {
  const outer = useQueryClient();
  const [own] = useState(() => new QueryClient({ defaultOptions: outer.getDefaultOptions() }));
  useEffect(
    () => () => {
      void outer.invalidateQueries({ queryKey: ['coach-calendar', clientId] });
      void outer.invalidateQueries({ queryKey: overviewKeys.client(clientId) });
      void outer.invalidateQueries({ queryKey: overviewKeys.overview });
    },
    [outer, clientId],
  );
  return <QueryClientProvider client={own}>{children}</QueryClientProvider>;
}

/**
 * The pages of one client opened from the coach's own: they read and write for the client, without
 * the whole portal switching to them as "Manage client" does. Nothing is trained from here.
 */
export function ClientScope() {
  const { clientId = '' } = useParams();
  const summary = useClientSummary(clientId);
  if (summary.isPending) return <PageLoader label={t('Loading client…')} />;
  if (summary.isError)
    return <ErrorState error={summary.error} onRetry={() => void summary.refetch()} />;
  const { client } = summary.data;
  const label = personLabel(client);
  return (
    <OwnQueries key={clientId} clientId={clientId}>
      <ActingFor client={{ userId: client.user_id, label, memberId: client.member_id }}>
        <ClientPlaceContext.Provider value={{ path: clientPath(clientId), label }}>
          <StartContext.Provider value={null}>
            <Outlet />
          </StartContext.Provider>
        </ClientPlaceContext.Provider>
      </ActingFor>
    </OwnQueries>
  );
}
