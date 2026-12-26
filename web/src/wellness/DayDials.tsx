import type { ComponentProps } from 'react';
import type { WellnessDay } from '../api/types';
import { cn } from '../ui/cn';
import { DIAL_TONES, ScoreDial } from '../ui/Dials';
import { bandTone } from './snapshot';
import { bandName, durationText, pointsText } from './words';
import { sleepMinutesOf } from './wellnessMath';
import { t } from '../text/text';

/** What the lifter wants to see of a day, from their Wellness settings. */
export interface DialChoice {
  scores: boolean;
  strain: boolean;
}

interface DialProps extends Omit<ComponentProps<typeof ScoreDial>, 'size' | 'stroke' | 'children'> {
  isCompact: boolean;
}

/** A dial with its name inside, or below it where the ring is too small for the word. */
function Dial({ isCompact, ...dial }: DialProps) {
  if (!isCompact) return <ScoreDial {...dial} size={116} />;
  const { display, label, caption, tone = 'ac' } = dial;
  return (
    <div className="min-w-0 text-center text-xs">
      <ScoreDial {...dial} caption={undefined} size={72} stroke={7}>
        <span
          className="text-[22px] font-semibold tabular-nums"
          style={{ color: DIAL_TONES[tone].text }}
        >
          {display}
        </span>
      </ScoreDial>
      <p className="mt-1.5 font-medium">{label}</p>
      <p className="text-mu">{caption}</p>
    </div>
  );
}

function ReadinessDial({ day, isCompact }: { day: WellnessDay; isCompact: boolean }) {
  const { readiness, readinessBand: band, readinessDetails } = day.scores ?? {};
  return (
    <Dial
      fraction={readiness == null ? null : readiness / 100}
      display={readiness == null ? '–' : String(readiness)}
      label={t('Readiness')}
      caption={
        readiness == null
          ? t('Not scored yet')
          : readinessDetails?.learning
            ? t('Learning')
            : bandName(band ?? '')
      }
      tone={bandTone(readiness == null ? null : band)}
      isCompact={isCompact}
    />
  );
}

function SleepDial({ day, isCompact }: { day: WellnessDay; isCompact: boolean }) {
  const score = day.scores?.sleep;
  const band = day.scores?.sleepDetails?.band;
  const asleep = sleepMinutesOf(day);
  const caption =
    asleep !== null
      ? t('Asleep {duration}', { duration: durationText(asleep) })
      : score == null
        ? t('No data')
        : undefined;
  return (
    <Dial
      fraction={score == null ? null : score / 100}
      display={score == null ? '–' : String(score)}
      label={t('Sleep')}
      caption={score != null && band ? bandName(band) : caption}
      tone="pu"
      isCompact={isCompact}
    />
  );
}

function StrainDial({
  day,
  isToday,
  isCompact,
}: {
  day: WellnessDay;
  isToday: boolean;
  isCompact: boolean;
}) {
  const strain = day.scores?.strain;
  if (!strain) return null;
  const points = Math.round(strain.lifting + strain.cardio);
  const { low, high } = strain.target ?? {};
  return (
    <Dial
      fraction={strain.value / 100}
      display={String(strain.value)}
      label={t('Strain')}
      caption={points > 0 ? pointsText(points) : isToday ? t('Nothing yet today') : t('A rest day')}
      tone="ex"
      target={high == null ? undefined : { low: (low ?? 0) / 100, high: high / 100 }}
      isCompact={isCompact}
    />
  );
}

/** The day's Readiness, Sleep and Strain as the phone sent them; each is left out when it has none. */
export function DayDials({
  day,
  isToday,
  shows,
  isCompact = false,
}: {
  day: WellnessDay;
  isToday: boolean;
  shows: DialChoice;
  /** For a narrow column. */
  isCompact?: boolean;
}) {
  return (
    <div
      className={cn(
        'items-start',
        isCompact
          ? 'grid grid-cols-3 gap-x-2'
          : 'flex flex-wrap justify-center gap-x-4 gap-y-4 sm:gap-x-9 lg:justify-start',
      )}
    >
      {shows.scores && <ReadinessDial day={day} isCompact={isCompact} />}
      {shows.scores && <SleepDial day={day} isCompact={isCompact} />}
      {shows.strain && <StrainDial day={day} isToday={isToday} isCompact={isCompact} />}
    </div>
  );
}
