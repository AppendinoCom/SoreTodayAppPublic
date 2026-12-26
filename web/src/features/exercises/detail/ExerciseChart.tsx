import { useMemo, useState } from 'react';
import type { ExerciseProgress, ExerciseSession } from '../../../api/types';
import { formatClock, formatDay, formatMonthDay } from '../../../lib/format';
import { useOpens, type OpensOf } from '../../../stats/opens';
import { useUnits } from '../../../stats/useStats';
import { recordLabel, type Units } from '../../../stats/words';
import { ChartEmpty } from '../../../ui/charts/ChartParts';
import { axisNumber, clockTicks } from '../../../ui/charts/scale';
import { TrendChart, type TrendPoint } from '../../../ui/charts/TrendChart';
import { Section } from '../../../ui/Section';
import { Segmented } from '../../../ui/Segmented';
import { measuresOf, type Measure } from './measures';
import { isWarmup, setRuns } from '../../../stats/setText';
import { dayOf } from '../../../stats/moment';
import { t } from '../../../text/text';

/** The sets of a session in the value box, as many different ones as fit. */
const MOST_RUNS = 2;

function noteOf(session: ExerciseSession, units: Units): string {
  const runs = setRuns(
    session.sets.filter((set) => !isWarmup(set)),
    units,
  );
  const rest = runs.slice(MOST_RUNS).reduce((sets, { count }) => sets + count, 0);
  const shown = runs.slice(0, MOST_RUNS).map(({ text }) => text);
  return rest > 0
    ? t('{sets} and {count} more', { sets: shown.join(', '), count: rest })
    : shown.join(', ');
}

/** The sessions of the period that have a value, oldest first; a full dot is a record. */
function pointsOf(
  sessions: readonly ExerciseSession[],
  measure: Measure,
  units: Units,
  opens: OpensOf,
): TrendPoint[] {
  return sessions
    .filter((session) => session.is_in_period && measure.value(session, units) !== null)
    .map((session) => {
      const day = dayOf(session.started_at);
      const isRecord = measure.record !== null && session.records.includes(measure.record);
      return {
        key: session.workout_id,
        time: Date.parse(session.started_at),
        label: formatMonthDay(day),
        title:
          isRecord && measure.record
            ? t('{day} · record: {record}', {
                day: formatDay(day),
                record: recordLabel(measure.record),
              })
            : formatDay(day),
        values: [measure.value(session, units)],
        isMarked: isRecord,
        note: noteOf(session, units),
        opens: opens.workout(session.workout_id),
      };
    })
    .reverse();
}

/** How the exercise went, session by session, by what the lifter picks. */
export function ExerciseChart({ data }: { data: ExerciseProgress }) {
  const units = useUnits();
  const opens = useOpens();
  const measures = useMemo(
    () => measuresOf(data.sessions, data.is_cardio, units),
    [data.sessions, data.is_cardio, units],
  );
  const [picked, setPicked] = useState('');
  const measure = measures.find(({ key }) => key === picked) ?? measures[0];
  if (measure === undefined) return null;
  const points = pointsOf(data.sessions, measure, units, opens);
  const values = points.flatMap((point) => point.values.filter((value) => value !== null));
  return (
    <Section title={t('Each session')} meta={t('A full dot is a record')}>
      <Segmented
        options={measures.map(({ key, label }) => ({ value: key, label }))}
        value={measure.key}
        onChange={setPicked}
        className="mb-2 mt-3 max-lg:grid max-lg:grid-cols-3"
      />
      {points.length === 0 ? (
        <ChartEmpty>{t('No session in this period has it.')}</ChartEmpty>
      ) : (
        <TrendChart
          label={t('{exercise}, {measure} of each session', {
            exercise: data.name ?? t('The exercise'),
            measure: measure.label,
          })}
          points={points}
          series={[{ name: measure.label, color: 'var(--ac)', shape: 'both' }]}
          format={(value) => measure.format(value, units)}
          unit={measure.axisUnit(units)}
          whole={measure.isCount ?? false}
          tickFormat={measure.isClock ? formatClock : axisNumber}
          ticks={measure.isClock ? clockTicks(values) : undefined}
          height={240}
        />
      )}
      {points.length === 1 && (
        <p className="mt-1 text-[13px] text-mu">
          {t('One session so far. A line needs a second one.')}
        </p>
      )}
    </Section>
  );
}
