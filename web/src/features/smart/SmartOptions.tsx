import { Link } from 'react-router-dom';
import type { SmartProposal } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { GymSwitch } from '../../gyms/GymSwitch';
import { NEW_GYM_PATH } from '../../gyms/GymsSection';
import { useGyms } from '../../gyms/useGyms';
import { FOCUS_LABEL, type SmartFocus } from '../../smart/smartPath';
import { CheckLabel } from '../../ui/CheckLabel';
import { cn } from '../../ui/cn';
import { Segmented } from '../../ui/Segmented';
import { useDesktop } from '../../ui/useDesktop';
import { MUSCLE_LABEL, PICKABLE_MUSCLES, type Asked } from './smartWish';
import { rich } from '../../text/rich';
import { t } from '../../text/text';

type Choice = Asked['choice'];

const CHOICES: { value: Choice; label: string }[] = [
  { value: 'auto', label: t('Recommended') },
  ...Object.entries(FOCUS_LABEL).map(([value, label]) => ({ value: value as SmartFocus, label })),
  { value: 'muscles', label: t('Pick muscles') },
];

/** A choice with its name before it. */
export function Row({
  label,
  tall = false,
  children,
}: {
  label: string;
  /** More than one line: the name stands beside the first. */
  tall?: boolean;
  children: React.ReactNode;
}) {
  return (
    <div
      className={cn(
        'flex min-w-0 flex-wrap items-center gap-x-4 gap-y-1.5 lg:flex-nowrap',
        tall && 'lg:items-baseline',
      )}
    >
      <span className="w-14 shrink-0 text-[13px] text-mu">{label}</span>
      <div className="min-w-0 flex-1">{children}</div>
    </div>
  );
}

/** One of a few words: underlined tabs on the desktop, the phone's own picker below it. */
export function Choose<T extends string>({
  label,
  options,
  value,
  onChange,
}: {
  label: string;
  options: readonly { value: T; label: string }[];
  value: T;
  onChange: (value: T) => void;
}) {
  const desktop = useDesktop();
  if (desktop) return <Segmented options={options} value={value} onChange={onChange} />;
  return (
    <select
      className="field"
      aria-label={label}
      value={value}
      onChange={(event) => onChange(event.target.value as T)}
    >
      {options.map((option) => (
        <option key={option.value} value={option.value}>
          {option.label}
        </option>
      ))}
    </select>
  );
}

function MusclePicks({ picked, onPick }: { picked: string[]; onPick: (names: string[]) => void }) {
  return (
    <fieldset className="grid grid-cols-2 gap-x-6 sm:grid-cols-4 xl:grid-cols-8">
      <legend className="sr-only">{t('Muscles to train')}</legend>
      {PICKABLE_MUSCLES.map((muscle) => (
        <CheckLabel
          key={muscle}
          checked={picked.includes(muscle)}
          onChange={(isPicked) =>
            onPick(isPicked ? [...picked, muscle] : picked.filter((other) => other !== muscle))
          }
        >
          <span className="truncate">{MUSCLE_LABEL[muscle]}</span>
        </CheckLabel>
      ))}
    </fieldset>
  );
}

/** The gym trained at now: what is suggested goes by its equipment. */
export function GymChoice() {
  const { activeClient } = useAuth();
  const { data } = useGyms();
  if (activeClient !== null || !data) return null;
  if (data.gyms.length > 0) return <GymSwitch className="btn btn-ghost -ml-3 max-w-full" />;
  return (
    <p className="text-[13.5px]">
      {rich('No gym: all exercises · <a>Set up your gym</a>', {
        a: (text) => (
          <Link to={NEW_GYM_PATH} className="link">
            {text}
          </Link>
        ),
      })}
    </p>
  );
}

/** What the workout is made for: what it trains, how long, and where. */
export function SmartOptions({
  asked,
  proposal,
  onAsk,
}: {
  asked: Asked;
  proposal: SmartProposal;
  onAsk: (change: Partial<Asked>) => void;
}) {
  const { choice } = asked;
  // The plan of a later day says what that day is for.
  const shown = choice === 'auto' ? (proposal.focus ?? choice) : choice;
  const times = proposal.minutes_choices.map((minutes) => ({
    value: String(minutes),
    label: t('{minutes} min', { minutes }),
  }));
  return (
    <div className="space-y-2.5 border-b border-line pb-4 lg:space-y-2">
      <Row label={t('Focus')}>
        <Choose
          label={t('Focus')}
          options={CHOICES}
          value={shown}
          onChange={(next) => onAsk({ choice: next, shuffles: 0 })}
        />
      </Row>
      {choice === 'muscles' && (
        <Row label={t('Muscles')}>
          <MusclePicks picked={asked.muscles} onPick={(muscles) => onAsk({ muscles })} />
        </Row>
      )}
      <Row label={t('Time')}>
        <Choose
          label={t('Time')}
          options={times}
          value={String(proposal.minutes)}
          onChange={(minutes) => onAsk({ minutes: Number(minutes) })}
        />
      </Row>
      <Row label={t('Gym')}>
        <GymChoice />
      </Row>
    </div>
  );
}
