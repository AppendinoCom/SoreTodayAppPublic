import { GraduationCap, UsersRound } from 'lucide-react';
import { Link, useNavigate } from 'react-router-dom';
import type { ActiveCoach } from '../api/types';
import { useAuth, type ActiveClient } from '../auth/AuthProvider';
import { NoticeLine } from '../ui/NoticeLine';
import { formatMemberId } from './coachingFormat';
import { rich } from '../text/rich';
import { t } from '../text/text';

/** Shown on plan pages when a coach owns the lifter's training plan. */
export function ManagedBanner({ coach }: { coach: ActiveCoach | null }) {
  if (!coach) return null;
  const name = coach.display_name?.trim() || formatMemberId(coach.member_id);
  return (
    <NoticeLine
      icon={GraduationCap}
      tone="ac"
      ruled
      className="mb-5"
      actions={
        <Link to="/coaching" className="btn btn-secondary btn-sm">
          {t('Coaching')}
        </Link>
      }
    >
      {rich(
        '<a>{name}</a> is your coach and manages your plan. You can still train and log every workout.',
        { a: (text) => <strong className="font-medium">{text}</strong> },
        { name },
      )}
    </NoticeLine>
  );
}

export function ActiveClientBanner({ client }: { client: ActiveClient }) {
  const { setActiveClient } = useAuth();
  const navigate = useNavigate();
  return (
    <NoticeLine
      icon={UsersRound}
      tone="warn"
      ruled
      className="mb-5"
      actions={
        <>
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => {
              setActiveClient(null);
              navigate('/coaching');
            }}
          >
            {t('Switch client')}
          </button>
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => setActiveClient(null)}
          >
            {t('Exit client view')}
          </button>
        </>
      }
    >
      {rich(
        'Coaching <a>{client}</a> <b>({memberId})</b>. Changes you make here go to their account.',
        {
          a: (text) => <strong className="font-medium">{text}</strong>,
          b: (text) => <span className="font-mono text-xs">{text}</span>,
        },
        { client: client.label, memberId: formatMemberId(client.memberId) },
      )}
    </NoticeLine>
  );
}
