import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import type { AccountRepository } from './account.repository.js';
import type { AuthAdmin, AuthUserRemoval } from './auth-admin.js';

export interface AccountDeletion {
  /** Rows removed from the server, of every kind. */
  deleted_rows: number;
  /** What became of the Supabase auth user (see auth-admin.ts). */
  auth_user: AuthUserRemoval;
}

export interface AccountService {
  delete(userId: string): Promise<AccountDeletion>;
}

export interface AccountServiceDeps {
  scope: UserScope;
  repository: AccountRepository;
  authAdmin: AuthAdmin;
  /** Removes cross-user coaching rows (links, invites, notes, notifications) of the lifter. */
  purgeCoaching: (userId: string) => Promise<number>;
  /** Deletes what the hosted part keeps about the lifter; returns how many rows went. */
  deleteHosted: (trx: UserTransaction, userId: string) => Promise<number>;
  /** Ends the app's access to the lifter's Apple Account and forgets its token. */
  revokeAppleSignIn: (userId: string) => Promise<void>;
}

export function createAccountService(deps: AccountServiceDeps): AccountService {
  const { scope, repository, authAdmin, purgeCoaching, deleteHosted, revokeAppleSignIn } = deps;
  return {
    async delete(userId) {
      await revokeAppleSignIn(userId);
      // The data goes first and for good, in one transaction under the lifter's own row-level
      // security; the auth user after, so a failure there never leaves data behind.
      const deleted = await scope(
        userId,
        async (trx) =>
          (await deleteHosted(trx, userId)) + (await repository.deleteAll(trx, userId)),
      );
      const coachingRows = await purgeCoaching(userId);
      return {
        deleted_rows: deleted + coachingRows,
        auth_user: await authAdmin.deleteUser(userId),
      };
    },
  };
}
