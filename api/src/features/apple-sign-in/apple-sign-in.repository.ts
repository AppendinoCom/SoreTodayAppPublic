import type { Database } from '../../db/database.js';

/** Apple's token of an account and the app it was given to. */
export interface AppleToken {
  refreshToken: string;
  clientId: string;
}

/** Runs as the API's own role: the lifter's may not see the table. */
export interface AppleSignInRepository {
  /** Keeps one token per account; a newer sign-in replaces it. */
  save(userId: string, token: AppleToken, at: Date): Promise<void>;
  find(userId: string): Promise<AppleToken | null>;
  remove(userId: string): Promise<void>;
}

export function createAppleSignInRepository(db: Database): AppleSignInRepository {
  return {
    async save(userId, { refreshToken, clientId }, at) {
      const values = {
        refresh_token: refreshToken,
        client_id: clientId,
        updated_at: at.toISOString(),
      };
      await db
        .insertInto('apple_sign_in_tokens')
        .values({ user_id: userId, ...values })
        .onConflict((conflict) => conflict.column('user_id').doUpdateSet(values))
        .execute();
    },
    async find(userId) {
      const row = await db
        .selectFrom('apple_sign_in_tokens')
        .select(['refresh_token', 'client_id'])
        .where('user_id', '=', userId)
        .executeTakeFirst();
      return row === undefined
        ? null
        : { refreshToken: row.refresh_token, clientId: row.client_id };
    },
    async remove(userId) {
      await db.deleteFrom('apple_sign_in_tokens').where('user_id', '=', userId).execute();
    },
  };
}
