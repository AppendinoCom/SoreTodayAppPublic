import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Unplug } from 'lucide-react';
import { useState } from 'react';
import type { ConnectedApp } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { hostedWeb } from '../../hosted';
import { formatUpdated } from '../../lib/format';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { useNotice } from '../../ui/Notice';
import { ErrorState, SectionCard, Spinner } from '../../ui/States';
import { t } from '../../text/text';

const KEY = ['connected-apps'];

/** Where the app is: an address on the web, or a program that answered on this machine. */
const placeOf = ({ redirect_host: host }: ConnectedApp): string =>
  /^(localhost|127\.0\.0\.1|\[::1\])/.test(host) ? t('on your computer') : host;

const isWriter = ({ scopes }: ConnectedApp) => scopes.includes('write');

/** What the app may do; a checked app has words of its own. */
function accessOf(app: ConnectedApp): string {
  if (app.verified !== null)
    return hostedWeb.verifiedApp(app.verified)?.seesShort ?? t('Checked app');
  return isWriter(app) ? t('Read and change') : t('Read only');
}

/** What disconnecting does. */
const lossOf = (app: ConnectedApp | null): string =>
  app && isWriter(app)
    ? t(
        'It loses access to your account within a minute. What it wrote stays. You can connect it again.',
      )
    : t('It loses access to your account within a minute. You can connect it again.');

function AppRow({ app, onDisconnect }: { app: ConnectedApp; onDisconnect: () => void }) {
  return (
    <li className="flex items-start gap-3 py-3 first:pt-0 lg:first:pt-1">
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-medium" title={app.client_name}>
          {app.client_name}
        </p>
        <p className="mt-0.5 text-[13px] text-mu [overflow-wrap:anywhere]">
          {accessOf(app)} · {placeOf(app)}
        </p>
        <p className="text-[13px] text-mu">
          {app.last_used_at
            ? t('Last used {when}', { when: formatUpdated(app.last_used_at) })
            : t('Not used yet')}
        </p>
      </div>
      <button
        type="button"
        className="btn btn-ghost btn-icon shrink-0 text-mu hover:text-rd"
        aria-label={t('Disconnect {app}', { app: app.client_name })}
        title={t('Disconnect')}
        onClick={onDisconnect}
      >
        <Unplug size={15} />
      </button>
    </li>
  );
}

/** The apps the person let in by signing in, with a way to put each out again. */
export function ConnectedApps() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const [leaving, setLeaving] = useState<ConnectedApp | null>(null);
  const apps = useQuery({
    queryKey: KEY,
    // Someone who has just signed an assistant in comes back to this page.
    refetchOnWindowFocus: true,
    queryFn: () => api.own().get<{ connections: ConnectedApp[] }>('/v1/oauth/connections'),
  });
  const disconnect = useMutation({
    mutationFn: (id: string) => api.own().delete(`/v1/oauth/connections/${id}`),
    onSuccess: async () => {
      setLeaving(null);
      await queryClient.invalidateQueries({ queryKey: KEY });
    },
    onError: (error) => notice.error(error),
  });
  return (
    <SectionCard title={t('Connected apps')}>
      {apps.isPending ? (
        <Spinner />
      ) : apps.isError ? (
        <ErrorState error={apps.error} onRetry={() => void apps.refetch()} />
      ) : apps.data.connections.length === 0 ? (
        <p className="text-[13px] text-mu">
          {t('None yet. An assistant shows up here after you sign it in.')}
        </p>
      ) : (
        <ul className="divide-y divide-divider">
          {apps.data.connections.map((app) => (
            <AppRow key={app.id} app={app} onDisconnect={() => setLeaving(app)} />
          ))}
        </ul>
      )}
      <ConfirmDialog
        open={leaving !== null}
        title={t('Disconnect {app}?', { app: leaving?.client_name ?? '' })}
        body={lossOf(leaving)}
        confirmLabel={t('Disconnect')}
        danger
        busy={disconnect.isPending}
        onCancel={() => setLeaving(null)}
        onConfirm={() => leaving && disconnect.mutate(leaving.id)}
      />
    </SectionCard>
  );
}
