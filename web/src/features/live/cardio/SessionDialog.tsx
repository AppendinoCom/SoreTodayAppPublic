import { useState } from 'react';
import { distanceUnitOf } from '../../../cardio/cardioLog';
import { DetailFields } from '../../../cardio/DetailFields';
import type { CardioActivity } from '../../../cardio/types';
import { resultOf, type ResultForm } from '../../../live/cardio/resultForm';
import type { SessionResult } from '../../../live/cardio/session';
import { TextField } from '../../../ui/Fields';
import { Modal } from '../../../ui/Overlay';
import { useLivePage } from '../livePageContext';
import { t } from '../../../text/text';

interface SessionDialogProps {
  title: string;
  /** Said under the title, where the fields need it. */
  subtitle?: string | undefined;
  activity: CardioActivity;
  initial: ResultForm;
  onSave: (result: SessionResult) => void;
  onClose: () => void;
}

/** The heart rate is what most know of a session: it is asked for first. */
const byUse = ({ metrics }: CardioActivity): CardioActivity['metrics'] => [
  ...metrics.filter((metric) => metric === 'heartRate'),
  ...metrics.filter((metric) => metric !== 'heartRate'),
];

const FORM = 'session-result';

const Buttons = ({ onClose }: Pick<SessionDialogProps, 'onClose'>) => (
  <>
    <button type="button" className="btn btn-ghost" onClick={onClose}>
      {t('Cancel')}
    </button>
    <button type="submit" form={FORM} className="btn btn-primary">
      {t('Save')}
    </button>
  </>
);

/** What a session came to: its time as the clock has it, the distance and what the machine says. */
export function SessionDialog(props: SessionDialogProps) {
  const { title, subtitle, activity, initial, onSave, onClose } = props;
  const { distance: unit } = useLivePage().units;
  const [form, setForm] = useState(initial);
  const [error, setError] = useState<string | null>(null);
  const change = (part: Partial<ResultForm>) => setForm((now) => ({ ...now, ...part }));
  const submit = () => {
    const read = resultOf(form, initial.details, activity, unit);
    if ('error' in read) return setError(read.error);
    onSave(read.result);
    onClose();
  };
  return (
    <Modal open {...{ title, subtitle, onClose }} footer={<Buttons onClose={onClose} />}>
      <form
        id={FORM}
        className="grid gap-4 sm:grid-cols-2"
        onSubmit={(event) => {
          event.preventDefault();
          submit();
        }}
      >
        <TextField
          label={t('Time (minutes, or 1:05:00)')}
          value={form.time}
          onChange={(event) => change({ time: event.target.value })}
        />
        {activity.has_distance && (
          <TextField
            label={t('Distance ({unit})', {
              unit: distanceUnitOf(activity.id, unit),
            })}
            inputMode="decimal"
            autoFocus
            value={form.distance}
            onChange={(event) => change({ distance: event.target.value })}
          />
        )}
        <DetailFields
          fields={{ ...activity, metrics: byUse(activity) }}
          form={form.details}
          onChange={(details) => change({ details: { ...form.details, ...details } })}
        />
        {error && (
          <p role="alert" className="text-sm text-rd sm:col-span-2">
            {error}
          </p>
        )}
      </form>
    </Modal>
  );
}
