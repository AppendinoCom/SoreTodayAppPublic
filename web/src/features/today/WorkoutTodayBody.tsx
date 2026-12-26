import { Link } from 'react-router-dom';
import { startOfWeek, todayString } from '../../lib/format';
import { StartButton } from '../../live/start/StartButton';
import { useStart } from '../../live/start/startContext';
import { PlanCheckSection } from '../../planCheck/PlanCheckBrief';
import { CARDIO_PATH, SMART_PATH } from '../../smart/smartPath';
import { ErrorState, PageLoader } from '../../ui/States';
import { FirstSteps, useFirstSteps } from './FirstSteps';
import { isDayPlanned } from './homeView';
import { ProgramQuestions } from './ProgramQuestions';
import { useHomeData } from './useHomeData';
import { CheckInQuestion, WellnessCard } from './WellnessCard';
import { PlanHeroCard, WeekPlanCard } from './WorkoutTodayCards';
import { t } from '../../text/text';

/** The ways to train without a plan, while no card of the day offers them. */
const TrainLinks = () => (
  <>
    <div className="grid grid-cols-2 gap-3">
      <Link to={SMART_PATH} className="btn btn-secondary">
        {t('Smart workout')}
      </Link>
      <Link to={CARDIO_PATH} className="btn btn-secondary">
        {t('Cardio')}
      </Link>
    </div>
    <StartButton
      request={{ from: 'empty' }}
      label={t('Start empty workout')}
      className="btn btn-secondary w-full"
    />
  </>
);

/** The app's Today, below `lg`. */
export function WorkoutTodayBody() {
  const { data, error, refetch } = useHomeData();
  const steps = useFirstSteps();
  const trains = useStart() !== null;
  if (error && !data) return <ErrorState error={error} onRetry={refetch} />;
  if (!data) return <PageLoader label={t('Loading today…')} />;
  const today = todayString();
  const { plan, next, managed } = data;
  const hasHero = data.today.isBehind || !steps || isDayPlanned(plan);
  return (
    <div className="grid gap-4">
      <div className="min-w-0 space-y-4">
        <CheckInQuestion />
        <ProgramQuestions program={plan.program} />
        {hasHero && (
          <PlanHeroCard
            next={next}
            program={plan.program}
            managed={managed}
            day={plan.day}
            today={data.today}
          />
        )}
        {steps && <FirstSteps steps={steps} />}
        {trains && !hasHero && <TrainLinks />}
        <WellnessCard />
      </div>
      <div className="space-y-4">
        <WeekPlanCard
          weekStart={startOfWeek(today)}
          sessions={data.items}
          today={today}
          trainedDays={data.trainedDays}
          sum={data.weekSum}
        />
        <PlanCheckSection plan={{ kind: 'current' }} />
      </div>
    </div>
  );
}
