import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { formatDay, parseDay, weekDays } from '../../lib/format';
import { cn } from '../../ui/cn';
import { SectionCard } from '../../ui/States';
import { ReadinessOffer } from '../../wellness/ReadinessOffer';
import { AlsoTodayList } from './AlsoTodayList';
import { DoneAlready, DoneDetails, doneTitle, MissedYesterday } from './DoneToday';
import { HomeLinks } from './HomeLinks';
import { isNothingPlanned, type ProgramToday, type UpNext } from './homeView';
import type { HomeItem } from './homeWeek';
import { LeadActions } from './LeadActions';
import { RestDay } from './RestDay';
import { SomethingElse } from './SomethingElse';
import type { TodaySoFar } from './useHomeData';
import { WeekFoot } from './WeekFoot';
import { locale, t } from '../../text/text';

/** The app's hero frame (hero_frame.dart): an accent eyebrow, the day in the detail title. */
function HeroFrame({
  eyebrow,
  title,
  tone = 'text-acd',
  children,
}: {
  eyebrow: string;
  title: string;
  tone?: string;
  children: ReactNode;
}) {
  return (
    <section className="card p-5 sm:p-6">
      <p className={cn('eyebrow', tone)}>{eyebrow}</p>
      <h2 className="mt-1.5 text-detail-title">{title}</h2>
      {children}
    </section>
  );
}

const MissedLine = ({ missed }: { missed: string | null }) =>
  missed && (
    <p className="mt-1.5 text-body-sm">
      <MissedYesterday missed={missed} />
    </p>
  );

/** The day's training on a phone's width: what is up next, Start and what else today has. */
export function PlanHeroCard({
  next,
  program,
  managed,
  day,
  today,
}: {
  next: UpNext;
  program: ProgramToday | null;
  managed: boolean;
  day: string;
  today: TodaySoFar;
}) {
  if (today.isBehind && today.done)
    return (
      <HeroFrame eyebrow={t('Done for today')} title={doneTitle(today.done)} tone="text-gr">
        <DoneDetails day={day} today={today} />
      </HeroFrame>
    );
  if (isNothingPlanned(next))
    return <NothingHero links={next.links} managed={managed} missed={today.missed} />;
  const meta = [...next.meta, ...(next.weekNote ? [next.weekNote] : [])];
  return (
    <HeroFrame eyebrow={next.eyebrow} title={next.title}>
      {meta.length > 0 && <p className="mt-1.5 text-body-sm text-mu">{meta.join(' · ')}</p>}
      <MissedLine missed={today.missed} />
      <ReadinessOffer session={next.title} className="mt-4" />
      {next.rest && <RestDay {...next.rest} />}
      <LeadActions next={next} program={program} />
      <AlsoTodayList items={next.also} />
      <DoneAlready done={today.done} />
    </HeroFrame>
  );
}

function NothingHero({
  links,
  managed,
  missed,
}: {
  links: UpNext['links'];
  managed: boolean;
  missed: string | null;
}) {
  return (
    <HeroFrame eyebrow={t('Rest day')} title={t('Nothing planned today')}>
      <p className="mt-1.5 text-body-sm text-mu">
        {managed
          ? t('Your coach prepares your week.')
          : t('Train a workout made for today, pick a routine or plan the week.')}
      </p>
      <MissedLine missed={missed} />
      <div className="mt-5 flex flex-wrap gap-2">
        <HomeLinks links={links} />
        {!managed && <SomethingElse />}
      </div>
    </HeroFrame>
  );
}

const weekdayLetter = new Intl.DateTimeFormat(locale(), { weekday: 'narrow' });

/** One day of the app's week strip: trained days filled, today ringed, planned items as dots. */
function WeekDayCell({
  day,
  sessions,
  today,
  trained,
}: {
  day: string;
  sessions: readonly HomeItem[];
  today: string;
  trained: boolean;
}) {
  const list = sessions.filter((session) => session.day === day);
  const isToday = day === today;
  const date = parseDay(day);
  return (
    <div className="flex flex-col items-center gap-1.5 text-center">
      <span className={cn('text-secondary', isToday ? 'font-semibold text-acd' : 'text-mu')}>
        {weekdayLetter.format(date)}
      </span>
      <span
        className={cn(
          'grid h-10 w-10 place-items-center rounded-full text-[17px] font-medium',
          trained && 'bg-ac font-semibold text-on-accent',
          !trained && isToday && 'border-2 border-ac text-tx',
          !trained && !isToday && 'text-li',
        )}
        aria-label={trained ? t('{day}, trained', { day: formatDay(day) }) : formatDay(day)}
      >
        {date.getDate()}
      </span>
      <span className="flex h-1.5 gap-0.5" aria-hidden>
        {list.slice(0, 3).map((session) => (
          <span
            key={session.id}
            className={cn(
              'h-1.5 w-1.5 rounded-full',
              session.kind === 'cardio' ? 'bg-bl' : session.kind === 'rest' ? 'bg-li' : 'bg-ac',
            )}
          />
        ))}
      </span>
    </div>
  );
}

/** The app's "This week" card (week_strip_card.dart). */
export function WeekPlanCard({
  weekStart,
  sessions,
  today,
  trainedDays,
  sum,
}: {
  weekStart: string;
  sessions: readonly HomeItem[];
  today: string;
  trainedDays: ReadonlySet<string>;
  sum: string | null;
}) {
  const days = weekDays(weekStart);
  return (
    <SectionCard
      title={t('This week')}
      actions={
        <Link to="/workouts/plan" className="link text-sm font-semibold">
          {t('See your week')}
        </Link>
      }
    >
      <div className="grid grid-cols-7 gap-1">
        {days.map((day) => (
          <WeekDayCell
            key={day}
            day={day}
            sessions={sessions}
            today={today}
            trained={trainedDays.has(day)}
          />
        ))}
      </div>
      <WeekFoot sum={sum} className="mt-3" />
    </SectionCard>
  );
}
