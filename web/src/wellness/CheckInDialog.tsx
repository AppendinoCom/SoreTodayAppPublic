import { useState } from 'react';
import type { WellnessDay } from '../api/types';
import { formatLongDay, formatTime, todayString } from '../lib/format';
import { ConfirmDialog } from '../ui/ConfirmDialog';
import { Modal } from '../ui/Overlay';
import { answersOf, askText, confirmText, draftOf, questionsOf } from './checkInDraft';
import type { CheckInDraft } from './checkInDraft';
import { Feelings, HeartQuestions, NightQuestions } from './CheckInQuestions';
import { needsConfirming } from './checkInRules';
import { useSaveCheckIn } from './useCheckIn';
import { t } from '../text/text';

function headOf(date: string, stored: WellnessDay['check_in']) {
  const today = todayString();
  if (!stored) return { title: t('Morning check-in'), subtitle: askText(date, today) };
  const time = formatTime(stored.answeredAt);
  return date === today
    ? { title: t("Today's check-in"), subtitle: t('Answered {time}', { time }) }
    : {
        title: t('Morning check-in'),
        subtitle: t('{day}, answered {time}', { day: formatLongDay(date), time }),
      };
}

interface CheckInDialogProps {
  date: string;
  /** What is known of the day; undefined for one with nothing yet. */
  day: WellnessDay | undefined;
  onClose: () => void;
}

/** The morning check-in of a day: new, or its answers to change. */
export function CheckInDialog({ date, day, onClose }: CheckInDialogProps) {
  const [draft, setDraft] = useState(() => draftOf(day?.check_in));
  const [asks] = useState(() => questionsOf(day));
  const [isDoubted, setIsDoubted] = useState(false);
  const save = useSaveCheckIn(date, onClose);
  const answers = answersOf(draft);
  const onChange = (change: Partial<CheckInDraft>) => setDraft((now) => ({ ...now, ...change }));
  const send = () => {
    setIsDoubted(false);
    if (answers) save.mutate(answers);
  };
  return (
    <>
      <Modal
        open
        {...headOf(date, day?.check_in ?? null)}
        onClose={onClose}
        footer={
          <div className="flex w-full flex-wrap items-center justify-end gap-2">
            {!day?.check_in && date === todayString() && (
              <span className="mr-auto text-[13px] text-mu">{t('Change it any time today.')}</span>
            )}
            <button
              type="button"
              className="btn btn-primary"
              disabled={answers === null || save.isPending}
              onClick={() => (answers && needsConfirming(answers) ? setIsDoubted(true) : send())}
            >
              {t('Save')}
            </button>
          </div>
        }
      >
        <div className="space-y-5">
          {asks.night && <NightQuestions {...{ draft, onChange }} />}
          <Feelings {...{ draft, onChange }} />
          {(asks.restingHr || asks.hrv) && <HeartQuestions {...{ draft, onChange, asks }} />}
        </div>
      </Modal>
      {answers && (
        <ConfirmDialog
          open={isDoubted}
          title={t('Is that right?')}
          body={confirmText(answers)}
          confirmLabel={t('Yes, save it')}
          cancelLabel={t('Change')}
          onCancel={() => setIsDoubted(false)}
          onConfirm={send}
        />
      )}
    </>
  );
}
