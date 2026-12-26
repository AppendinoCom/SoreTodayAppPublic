import { CapabilityNote } from '../../instance/CapabilityNote';
import { isWithheld, useCapabilities } from '../../instance/useInstance';
import { ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { CoachClientsCard, CoachRequestsCard } from './CoachClientsCard';
import { CoachInvitesCard } from './CoachInvitesCard';
import { CoachNotificationsCard } from './CoachNotificationsCard';
import { CoachProfileCard } from './CoachProfileCard';
import { CoachOverviewSection } from './clients/CoachOverviewSection';
import { useCoachProfile, useCoachRelationships } from '../../coaching/useCoaching';
import { t } from '../../text/text';

/**
 * Coaching: the lifter's member ID and coach always; with "I'm a coach" on (or any client) also
 * the client overview, clients and invite links (docs/adr/0005-coach-features.md). An account the
 * server withholds coaching from keeps the list of its clients, and can end a link.
 */
export function CoachPage() {
  const profile = useCoachProfile();
  const relationships = useCoachRelationships();
  const withheld = isWithheld(useCapabilities().data, 'coach');
  if (profile.isPending || relationships.isPending) {
    return <PageLoader label={t('Loading coaching…')} />;
  }
  if (profile.isError) {
    return <ErrorState error={profile.error} onRetry={() => void profile.refetch()} />;
  }
  if (relationships.isError) {
    return <ErrorState error={relationships.error} onRetry={() => void relationships.refetch()} />;
  }
  const coachMode = profile.data.coach_mode;
  const links = relationships.data.relationships;
  return (
    <div
      className={
        coachMode ? 'mx-auto max-w-6xl lg:mx-0 lg:max-w-none' : 'mx-auto max-w-3xl lg:mx-0'
      }
    >
      <PageHeader title={t('Coaching')} desktopTitle={coachMode ? t('Clients') : undefined} />
      {coachMode && <CapabilityNote name="coach" className="mb-5 lg:mb-8" />}
      {coachMode && !withheld && <CoachOverviewSection />}
      <div className="max-w-3xl space-y-5 lg:space-y-8">
        <CoachProfileCard profile={profile.data} />
        {coachMode ? (
          <CoachClientsCard profile={profile.data} relationships={links} withheld={withheld} />
        ) : (
          <CoachRequestsCard profile={profile.data} relationships={links} />
        )}
        {coachMode && !withheld && <CoachInvitesCard />}
        <CoachNotificationsCard />
      </div>
    </div>
  );
}
