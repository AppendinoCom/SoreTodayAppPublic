import type { BodyRecovery } from '../../api/types';
import { useStats } from '../../stats/useStats';
import { Status } from '../../ui/Status';
import { UpNextLine } from './DoneToday';
import { PART_LABEL, readyText, type NextTraining } from './restView';
import { t } from '../../text/text';

const ROW = 'flex flex-wrap items-baseline justify-between gap-x-4 border-b border-line py-2.5';

/** On a rest day: when each part of the body is ready again, and what is trained next. */
export function RestDay({ today, next }: { today: string; next: NextTraining | null }) {
  const recovery = useStats<BodyRecovery>('/v1/stats/recovery');
  return (
    <>
      {recovery.data && (
        <ul aria-label={t('Recovery')} className="mt-4 text-[13.5px]">
          {recovery.data.parts.map((part) => {
            const { label, tone } = readyText(part, today);
            return (
              <li key={part.part} className={ROW}>
                <span>{PART_LABEL[part.part]}</span>
                <Status tone={tone}>{label}</Status>
              </li>
            );
          })}
        </ul>
      )}
      {next && <UpNextLine next={next} />}
    </>
  );
}
