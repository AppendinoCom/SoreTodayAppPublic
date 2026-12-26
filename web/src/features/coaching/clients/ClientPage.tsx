import { ArrowLeft, Gift } from 'lucide-react';
import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import type { CoachClientSummary } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { formatMemberId, personLabel } from '../../../coaching/coachingFormat';
import { useClientSummary } from '../../../coaching/useCoachOverview';
import { formatDay } from '../../../lib/format';
import { PageColumns } from '../../../ui/PageColumns';
import { ErrorState, PageHeader, PageLoader } from '../../../ui/States';
import { AssignPlanDialog } from './AssignPlanDialog';
import { ClientCalendar } from './ClientCalendar';
import { ClientNotesCard } from './ClientNotesCard';
import { ProgramRunCard } from '../../../coaching/ProgramRunCard';
import { ClientSummaryCard } from './ClientSummaryCard';
import { RecentWorkoutsCard } from './RecentWorkoutsCard';
import { t } from '../../../text/text';

function ClientHeader({
  client,
  onGive,
}: {
  client: CoachClientSummary['client'];
  onGive: () => void;
}) {
  const navigate = useNavigate();
  const { setActiveClient } = useAuth();
  const manage = () => {
    setActiveClient({
      userId: client.user_id,
      label: personLabel(client),
      memberId: client.member_id,
    });
    navigate('/');
  };
  return (
    <PageHeader
      overline={t('{memberId} · client since {day}', {
        memberId: formatMemberId(client.member_id),
        day: formatDay(client.since.slice(0, 10)),
      })}
      title={personLabel(client)}
      back={
        <button
          type="button"
          className="link inline-flex items-center gap-1 text-sm"
          onClick={() => navigate('/coaching')}
        >
          <ArrowLeft size={14} /> {t('All clients')}
        </button>
      }
      actions={
        <>
          <button type="button" className="btn btn-secondary" onClick={onGive}>
            <Gift size={15} aria-hidden /> {t('Give a plan')}
          </button>
          <button type="button" className="btn btn-primary" onClick={manage}>
            {t('Manage client')}
          </button>
        </>
      }
    />
  );
}

/**
 * One client for the coach: the overview numbers, a month of workouts, plans and day notes, the
 * program, and private notes. Changing the client's plan in detail stays in Manage client.
 */
export function ClientPage() {
  const { clientId = '' } = useParams();
  const summary = useClientSummary(clientId);
  const [giving, setGiving] = useState(false);
  if (summary.isPending) return <PageLoader label={t('Loading client…')} />;
  if (summary.isError)
    return <ErrorState error={summary.error} onRetry={() => void summary.refetch()} />;
  const { client } = summary.data;
  return (
    <>
      <ClientHeader client={client} onGive={() => setGiving(true)} />
      <div className="space-y-4 lg:space-y-8">
        <ClientSummaryCard summary={summary.data} />
        <PageColumns
          main={
            <>
              <ClientCalendar clientId={clientId} />
              <ProgramRunCard clientId={clientId} />
            </>
          }
          aside={
            <>
              <RecentWorkoutsCard clientId={clientId} />
              <ClientNotesCard clientId={clientId} />
            </>
          }
        />
      </div>
      <AssignPlanDialog
        open={giving}
        clients={[summary.data]}
        clientId={clientId}
        onClose={() => setGiving(false)}
      />
    </>
  );
}
