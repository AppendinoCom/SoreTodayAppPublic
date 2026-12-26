import { PlanCheckSection } from '../../planCheck/PlanCheckBrief';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { PageColumns } from '../../ui/PageColumns';
import { ErrorState, PageLoader } from '../../ui/States';
import { DoneSection } from './DoneToday';
import { CoachNotesSection, RecentSections } from './HomeAside';
import { FirstSteps, useFirstSteps } from './FirstSteps';
import { isNothingPlanned } from './homeView';
import { ProgramQuestions } from './ProgramQuestions';
import { UpNextSection } from './UpNextSection';
import { useHomeData } from './useHomeData';
import { WeekSection } from './WeekSection';
import { CheckInQuestion, WellnessCard } from './WellnessCard';
import { t } from '../../text/text';

/** Home on the desktop: the day up next, the week, and what the last days brought. */
export function HomeDesktop() {
  const { prefs } = usePreferences();
  const { data, error, refetch } = useHomeData();
  const steps = useFirstSteps();
  if (error && !data) return <ErrorState error={error} onRetry={refetch} />;
  if (!data) return <PageLoader label={t('Loading today…')} />;
  const { program } = data.plan;
  const lead = { next: data.next, today: data.today };
  return (
    <>
      <ProgramQuestions program={program} />
      <PageColumns
        main={
          <>
            {data.today.isBehind ? (
              <DoneSection day={data.plan.day} today={data.today} />
            ) : (
              !(steps && isNothingPlanned(data.next)) && (
                <UpNextSection {...lead} program={program} unit={prefs.weightUnit} />
              )
            )}
            {steps && <FirstSteps steps={steps} />}
            <WeekSection columns={data.week} sum={data.weekSum} />
          </>
        }
        aside={
          <>
            <CoachNotesSection />
            <CheckInQuestion />
            <RecentSections unit={prefs.weightUnit} />
            <PlanCheckSection plan={{ kind: 'current' }} />
            <WellnessCard />
          </>
        }
      />
    </>
  );
}
