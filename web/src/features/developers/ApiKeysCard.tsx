import { KeyRound, Trash2 } from 'lucide-react';
import type { ApiKey, CreatedApiKey } from '../../api/types';
import { formatUpdated } from '../../lib/format';
import { CapabilityNote } from '../../instance/CapabilityNote';
import { isWithheld, useCapabilities } from '../../instance/useInstance';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { TextField } from '../../ui/Fields';
import { ErrorState, SectionCard, Spinner } from '../../ui/States';
import { CreatedKeyModal } from './CreatedKeyModal';
import { useApiKeyManager } from './useApiKeyManager';
import { t } from '../../text/text';

interface FormProps {
  name: string;
  scope: 'read' | 'write';
  busy: boolean;
  onName: (value: string) => void;
  onScope: (value: 'read' | 'write') => void;
  onCreate: () => void;
}

function ApiKeyForm({ name, scope, busy, onName, onScope, onCreate }: FormProps) {
  return (
    <form
      className="mb-4 grid gap-3 sm:grid-cols-[1.5fr_1fr_auto] sm:items-end"
      onSubmit={(event) => {
        event.preventDefault();
        if (name.trim()) onCreate();
      }}
    >
      <TextField
        label={t('Key name')}
        placeholder={t('e.g. Training spreadsheet')}
        value={name}
        onChange={(event) => onName(event.target.value)}
      />
      <label className="block">
        <span className="label">{t('Scope')}</span>
        <select
          className="field"
          value={scope}
          onChange={(event) => onScope(event.target.value as 'read' | 'write')}
        >
          <option value="read">{t('Read only')}</option>
          <option value="write">{t('Read and write')}</option>
        </select>
      </label>
      <button type="submit" className="btn btn-primary" disabled={!name.trim() || busy}>
        {busy ? t('Creating…') : t('Create key')}
      </button>
    </form>
  );
}

function ApiKeysList({ keys, onRevoke }: { keys: ApiKey[]; onRevoke: (key: ApiKey) => void }) {
  if (keys.length === 0) return <p className="text-sm text-mu">{t('No API keys yet.')}</p>;
  return (
    <ul className="divide-y divide-divider">
      {keys.map((key) => (
        <li key={key.id} className="flex items-center gap-3 py-3">
          <span className="shrink-0 text-mu">
            <KeyRound size={16} />
          </span>
          <div className="min-w-0 flex-1">
            <p className="truncate text-card-title-sm">
              {key.name}
              {key.revoked_at && (
                <span className="ml-2 text-secondary text-rd">{t('Revoked')}</span>
              )}
            </p>
            <p className="mt-0.5 text-secondary text-mu">
              {key.scopes.includes('write') ? t('Read and write') : t('Read only')} ·{' '}
              <code className="font-mono">{key.prefix}…</code> ·{' '}
              {t('created {when}', { when: formatUpdated(key.created_at) })} ·{' '}
              {key.last_used_at
                ? t('last used {when}', { when: formatUpdated(key.last_used_at) })
                : t('last used never')}
            </p>
          </div>
          {!key.revoked_at && (
            <button
              type="button"
              className="btn btn-ghost btn-icon shrink-0 text-mu hover:text-rd"
              aria-label={t('Revoke {name}', { name: key.name })}
              onClick={() => onRevoke(key)}
            >
              <Trash2 size={15} />
            </button>
          )}
        </li>
      ))}
    </ul>
  );
}

function ApiKeyDialogs({
  created,
  onCloseCreated,
  revoking,
  revokeBusy,
  onCancelRevoke,
  onConfirmRevoke,
}: {
  created: CreatedApiKey | null;
  onCloseCreated: () => void;
  revoking: ApiKey | null;
  revokeBusy: boolean;
  onCancelRevoke: () => void;
  onConfirmRevoke: () => void;
}) {
  return (
    <>
      <CreatedKeyModal created={created} onClose={onCloseCreated} />
      <ConfirmDialog
        open={revoking !== null}
        title={t('Revoke API key?')}
        body={t(
          '“{name}” will stop working immediately. Every program that uses it gets an error.',
          { name: revoking?.name ?? '' },
        )}
        confirmLabel={t('Revoke key')}
        danger
        busy={revokeBusy}
        onCancel={onCancelRevoke}
        onConfirm={onConfirmRevoke}
      />
    </>
  );
}

/** The keys of the public API: make one, see when each was used, revoke it. */
export function ApiKeysCard() {
  const keys = useApiKeyManager();
  const noApi = isWithheld(useCapabilities().data, 'api');
  return (
    <SectionCard
      title={t('Your keys')}
      description={t('One for each program or script of yours, so you can revoke it alone.')}
    >
      <CapabilityNote name="api" className="mb-4" />
      {/* Keys already made can still be revoked; new ones the server would refuse. */}
      {!noApi && (
        <ApiKeyForm
          name={keys.name}
          scope={keys.scope}
          busy={keys.create.isPending}
          onName={keys.setName}
          onScope={keys.setScope}
          onCreate={() => keys.create.mutate()}
        />
      )}
      {keys.query.isPending ? (
        <div className="flex items-center gap-2 text-sm text-mu">
          <Spinner /> {t('Loading keys…')}
        </div>
      ) : keys.query.isError ? (
        <ErrorState error={keys.query.error} onRetry={() => void keys.query.refetch()} />
      ) : (
        <ApiKeysList keys={keys.query.data.api_keys} onRevoke={keys.setRevoking} />
      )}
      <ApiKeyDialogs
        created={keys.created}
        onCloseCreated={() => keys.setCreated(null)}
        revoking={keys.revoking}
        revokeBusy={keys.revoke.isPending}
        onCancelRevoke={() => keys.setRevoking(null)}
        onConfirmRevoke={() => keys.revoking && keys.revoke.mutate(keys.revoking.id)}
      />
    </SectionCard>
  );
}
