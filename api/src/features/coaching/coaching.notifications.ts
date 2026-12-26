import type { NotificationListView, NotificationReadInput } from './coaching.types.js';
import { isoOf, type Ctx } from './coaching.context.js';

export function notificationsOp(
  ctx: Ctx,
  userId: string,
  options: { limit: number; unread_only: boolean },
): Promise<NotificationListView> {
  return ctx.repository.transaction(async (trx) => ({
    notifications: (
      await ctx.repository.notifications(trx, userId, {
        limit: options.limit,
        unreadOnly: options.unread_only,
      })
    ).map((row) => ({
      id: row.id,
      kind: row.kind,
      payload: row.payload,
      created_at: row.created_at,
      read_at: row.read_at,
    })),
    unread_count: await ctx.repository.unreadNotificationCount(trx, userId),
  }));
}

export function markReadOp(
  ctx: Ctx,
  userId: string,
  input: NotificationReadInput,
): Promise<{ unread_count: number }> {
  return ctx.repository.transaction(async (trx) => {
    await ctx.repository.markNotificationsRead(trx, userId, input.ids, isoOf(ctx));
    return { unread_count: await ctx.repository.unreadNotificationCount(trx, userId) };
  });
}
