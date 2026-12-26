import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import type { ApiKey, CreatedApiKey } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useCapabilitiesRefresh } from '../../instance/useInstance';
import { useNotice } from '../../ui/Notice';
import { t } from '../../text/text';

export function useApiKeyManager() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const refreshCapabilities = useCapabilitiesRefresh();
  const [name, setName] = useState('');
  const [scope, setScope] = useState<'read' | 'write'>('read');
  const [created, setCreated] = useState<CreatedApiKey | null>(null);
  const [revoking, setRevoking] = useState<ApiKey | null>(null);
  const query = useQuery({
    queryKey: ['api-keys'],
    queryFn: () => api.get<{ api_keys: ApiKey[] }>('/v1/api-keys'),
  });
  const create = useMutation({
    mutationFn: () =>
      api.post<CreatedApiKey>('/v1/api-keys', {
        name: name.trim(),
        scopes: scope === 'write' ? ['read', 'write'] : ['read'],
      }),
    onSuccess: async (key) => {
      setCreated(key);
      setName('');
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ['api-keys'] }),
        refreshCapabilities(),
      ]);
    },
    onError: (error) => notice.error(error),
  });
  const revoke = useMutation({
    mutationFn: (id: string) => api.delete(`/v1/api-keys/${id}`),
    onSuccess: async () => {
      notice.show(t('API key revoked'));
      setRevoking(null);
      await queryClient.invalidateQueries({ queryKey: ['api-keys'] });
    },
    onError: (error) => notice.error(error),
  });
  return {
    name,
    setName,
    scope,
    setScope,
    created,
    setCreated,
    revoking,
    setRevoking,
    query,
    create,
    revoke,
  };
}
