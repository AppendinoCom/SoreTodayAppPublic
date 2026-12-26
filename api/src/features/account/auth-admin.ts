/**
 * Removes a user from Supabase Auth through its admin API. That needs the project's service-role
 * key, which bypasses every row-level security policy: it lives only in the API service's secret
 * environment (`SUPABASE_SERVICE_ROLE_KEY`), never in the repository or the default configuration.
 * Without it the API removes the lifter's data and leaves the (then empty) auth user to the owner.
 */
export type AuthUserRemoval = 'deleted' | 'not_configured' | 'failed';

export interface AuthAdmin {
  deleteUser(userId: string): Promise<AuthUserRemoval>;
}

export function createAuthAdmin(
  supabaseUrl: string,
  serviceRoleKey: string | undefined,
  fetchImpl: typeof fetch = fetch,
): AuthAdmin {
  return {
    async deleteUser(userId) {
      if (serviceRoleKey === undefined) return 'not_configured';
      try {
        const response = await fetchImpl(
          `${supabaseUrl}/auth/v1/admin/users/${encodeURIComponent(userId)}`,
          {
            method: 'DELETE',
            headers: { apikey: serviceRoleKey, authorization: `Bearer ${serviceRoleKey}` },
            signal: AbortSignal.timeout(10_000),
          },
        );
        // 404: already gone, which is what was asked for.
        return response.ok || response.status === 404 ? 'deleted' : 'failed';
      } catch {
        return 'failed';
      }
    },
  };
}
