import type { WellnessDay } from '../../../api/types';
import { todayString } from '../../../lib/format';
import { Section } from '../../../ui/Section';
import { CheckIn } from '../../../wellness/CheckIn';
import { PendingLine } from '../../../wellness/DayLines';
import { t } from '../../../text/text';

interface CheckInSectionProps {
  date: string;
  day: WellnessDay | undefined;
}

/** The answers of a morning, or its question. */
export function CheckInSection({ date, day }: CheckInSectionProps) {
  return (
    <Section title={t('Check-in')}>
      <CheckIn date={date} day={day} isSpaced />
    </Section>
  );
}

/**
 * Today's check-in over the numbers of an older day, while the phone has not sent today: on its
 * own, so that the page under it is of one day.
 */
export function TodaysCheckIn({ day }: { day: WellnessDay | undefined }) {
  return (
    <Section title={t("Today's check-in")}>
      <div className="lg:max-w-md">
        <CheckIn date={todayString()} day={day} isSpaced />
      </div>
      {day?.check_in && (
        <div className="pt-3">
          <PendingLine day={day} />
        </div>
      )}
    </Section>
  );
}
