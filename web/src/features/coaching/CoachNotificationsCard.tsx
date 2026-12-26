import { useMutation, useQueryClient } from '@tanstack/react-query';
import { CheckCheck } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { CoachNotification } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';
import { SectionCard } from '../../ui/States';
import { cn } from '../../ui/cn';
import { notificationText, notificationWhen } from '../../coaching/coachingFormat';
import {
  coachingKeys,
  useCoachNotifications,
  useCoachRelationships,
} from '../../coaching/useCoaching';
import { notificationTarget } from './notificationTarget';
import { t } from '../../text/text';

function useMarkRead() {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: (ids?: string[]) =>
      api.post<{ unread_count: number }>(
        '/v1/coach/notifications/read',
        ids === undefined ? {} : { ids },
      ),
    onSuccess: async () => {
      await queryClient.invalidateQueries({ queryKey: coachingKeys.notifications });
    },
    onError: (error) => notice.error(error),
  });
}

/** A notification is read by opening what it is about, or by a click where it has nothing to open. */
function NotificationItem({
  item,
  target,
  onRead,
}: {
  item: CoachNotification;
  target: string | null;
  onRead: () => void;
}) {
  const isUnread = item.read_at === null;
  const className = cn(
    'group flex w-full items-start gap-2.5 py-2 text-left text-sm lg:text-[13.5px]',
    isUnread ? 'text-tx' : 'text-mu',
  );
  const content = (
    <>
      <span
        className={cn('mt-[7px] h-1.5 w-1.5 shrink-0 rounded-full', isUnread ? 'bg-ac' : 'bg-li')}
      />
      <span className="min-w-0 flex-1">
        <span className={cn('block', target && 'group-hover:underline')}>
          {notificationText(item)}
        </span>
        <span className="mt-0.5 block text-xs text-mu">{notificationWhen(item)}</span>
      </span>
    </>
  );
  if (target?.startsWith('/'))
    return (
      <Link to={target} className={className} onClick={onRead}>
        {content}
      </Link>
    );
  const open = () => {
    onRead();
    if (target) document.getElementById(target.slice(1))?.scrollIntoView({ behavior: 'smooth' });
  };
  return (
    <button type="button" className={className} onClick={open}>
      {content}
    </button>
  );
}

export function CoachNotificationsCard() {
  const query = useCoachNotifications();
  const markRead = useMarkRead();
  const clients = useCoachRelationships().data?.relationships ?? [];
  const clientIds = new Set(
    clients.filter(({ status }) => status === 'active').map(({ client }) => client.user_id),
  );
  const items = query.data?.notifications ?? [];
  const unread = query.data?.unread_count ?? 0;
  const readOne = (item: CoachNotification) => {
    if (item.read_at === null) markRead.mutate([item.id]);
  };
  return (
    <SectionCard
      title={t('Notifications')}
      description={t('Requests, clients who joined and links that ended.')}
      actions={
        <div className="flex items-center gap-2">
          {unread > 0 && (
            <span className="text-secondary text-acd">{t('{unread} unread', { unread })}</span>
          )}
          {unread > 0 && (
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              disabled={markRead.isPending}
              onClick={() => markRead.mutate(undefined)}
            >
              <CheckCheck size={14} /> {t('Mark all read')}
            </button>
          )}
        </div>
      }
    >
      {query.isPending ? (
        <p className="text-sm text-mu">{t('Loading notifications…')}</p>
      ) : items.length === 0 ? (
        <p className="text-sm text-mu">{t('Nothing yet.')}</p>
      ) : (
        <ul className="divide-y divide-divider lg:-mt-2 lg:divide-line">
          {items.map((item) => (
            <li key={item.id}>
              <NotificationItem
                item={item}
                target={notificationTarget(item, clientIds)}
                onRead={() => readOne(item)}
              />
            </li>
          ))}
        </ul>
      )}
    </SectionCard>
  );
}
