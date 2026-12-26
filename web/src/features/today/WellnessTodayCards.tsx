import { Moon } from 'lucide-react';
import { Link } from 'react-router-dom';
import type { WeighIn, WellnessDay } from '../../api/types';
import { todayString } from '../../lib/format';
import { formatWeightOf, type AppPrefsWeb } from '../../prefs/appPrefs';
import { Figures } from '../../stats/Figures';
import { SectionCard } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { focusLineOf } from '../../wellness/adviceText';
import { CheckIn } from '../../wellness/CheckIn';
import { DayDials } from '../../wellness/DayDials';
import { AdviceLine, PendingLine } from '../../wellness/DayLines';
import { DayStrip } from '../../wellness/DayStrip';
import { hasData } from '../../wellness/snapshot';
import { tonightText } from '../../wellness/tonight';
import { useTonight } from '../../wellness/useWellness';
import { t } from '../../text/text';

/** The day's scores with the app's line, or what fills in for somebody who just began. */
export function DayHeroCard({
  day,
  isToday,
  prefs,
}: {
  day: WellnessDay | undefined;
  isToday: boolean;
  prefs: AppPrefsWeb;
}) {
  const bedtime = useTonight().data?.bedtime ?? null;
  const isWide = useDesktop();
  if (!day || !hasData(day)) {
    return (
      <section className="card p-6">
        <h2 className="flex items-center gap-2.5 text-lg font-semibold">
          <Moon size={20} className="text-pu" aria-hidden /> {t('Your first morning is tomorrow')}
        </h2>
        <p className="mt-1.5 max-w-md text-sm text-mu">
          {t(
            'Sleep, Readiness and your morning check-in fill in here once the app reads your night or you answer the check-in.',
          )}
        </p>
      </section>
    );
  }
  return (
    <section className="card space-y-4 p-5 sm:p-6">
      <DayDials
        day={day}
        isToday={isToday}
        shows={{ scores: prefs.scores, strain: prefs.trainingLoadShown }}
        isCompact={!isWide}
      />
      {prefs.scores && (
        <>
          {isToday && <AdviceLine line={focusLineOf(day, bedtime)} />}
          <PendingLine day={day} />
        </>
      )}
    </section>
  );
}

/**
 * Today's check-in: the question of the morning, or its answers to change. `isApart` when the
 * scores beside it are of an older day: then it says whose it is and what it waits for.
 */
export function CheckInCard({ day, isApart }: { day: WellnessDay | undefined; isApart: boolean }) {
  return (
    <SectionCard title={isApart ? t("Today's check-in") : t('Check-in')}>
      <CheckIn date={todayString()} day={day} />
      {isApart && day?.check_in && (
        <div className="pt-3">
          <PendingLine day={day} />
        </div>
      )}
    </SectionCard>
  );
}

export function TonightCard() {
  const tonight = useTonight().data;
  if (!tonight) return null;
  const { title, detail } = tonightText(tonight);
  return (
    <SectionCard title={t('Tonight')}>
      <p className="text-[15px] font-medium">{title}</p>
      <p className="mt-1 text-sm text-mu">{detail}</p>
    </SectionCard>
  );
}

export function BodyTodayCard({
  day,
  latestWeight,
  prefs,
}: {
  day: WellnessDay | undefined;
  latestWeight: WeighIn | undefined;
  prefs: AppPrefsWeb;
}) {
  const soreness = day?.check_in?.soreness;
  return (
    <SectionCard
      title={t('Body')}
      actions={
        <Link to="/body" className="link text-sm">
          {t('Log weight')}
        </Link>
      }
    >
      <Figures
        items={[
          {
            key: 'weight',
            label: t('Body weight'),
            value: latestWeight ? formatWeightOf(latestWeight.kilograms, prefs.weightUnit) : '–',
            detail: latestWeight ? undefined : t('No weigh-in yet'),
          },
          {
            key: 'soreness',
            label: t('Soreness'),
            value: soreness === undefined ? '–' : `${soreness}/5`,
            detail: soreness === undefined ? t('No check-in') : t('your check-in'),
          },
        ]}
      />
    </SectionCard>
  );
}

export function TodayWeekCard({
  days,
  selected,
  onSelect,
}: {
  days: WellnessDay[];
  selected: string;
  onSelect: (day: string) => void;
}) {
  return (
    <SectionCard title={t('This week')}>
      <DayStrip days={days} selected={selected} onSelect={onSelect} />
    </SectionCard>
  );
}
