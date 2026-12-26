import {
  BedDouble,
  Check,
  ClipboardList,
  Dumbbell,
  Gauge,
  HeartPulse,
  TrendingUp,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import type { ReactNode } from 'react';
import { cn } from '../ui/cn';
import { Toggle } from '../ui/SettingsKit';
import { Status } from '../ui/Status';
import { KEY, type AppFocus } from './appPrefs';
import { t } from '../text/text';

/** What the app is for, and whether the Wellness tab stays next to the workouts. */
export interface FocusChoice {
  focus: AppFocus;
  wellness: boolean;
}

/** What a choice writes, as the app writes it (`focusSwitchWrites`). */
export const focusWrites = ({ focus, wellness }: FocusChoice) => ({
  [KEY.focus]: focus,
  [KEY.wellnessEnabled]: focus === 'wellness' || wellness,
});

function PointLine({ icon: Icon, text }: { icon: LucideIcon; text: string }) {
  return (
    <li className="flex items-center gap-2 text-xs text-mu">
      <Icon size={14} /> {text}
    </li>
  );
}

function ChoiceCard({
  selected,
  current,
  icon: Icon,
  tone,
  title,
  hint,
  onSelect,
  children,
}: {
  selected: boolean;
  current: boolean;
  icon: LucideIcon;
  tone: string;
  title: string;
  hint: string;
  onSelect: () => void;
  children?: ReactNode;
}) {
  return (
    <div
      className={cn(
        'rounded-tile border p-4 transition-colors lg:rounded-none lg:border-0 lg:border-b lg:border-line lg:px-0 lg:py-3',
        selected ? 'border-ac/50' : 'border-bd hover:bg-seg/40 lg:hover:bg-transparent',
      )}
    >
      <button type="button" className="flex w-full items-start gap-3 text-left" onClick={onSelect}>
        <span
          className={cn('grid h-11 w-11 shrink-0 place-items-center rounded-2xl lg:hidden', tone)}
        >
          <Icon size={21} />
        </span>
        <span className="min-w-0 flex-1">
          <span className="flex flex-wrap items-center gap-2">
            <span className="text-[15px] font-semibold">{title}</span>
            {current && <Status tone="ac">{t('Current')}</Status>}
          </span>
          <span className="mt-0.5 block text-xs text-mu">{hint}</span>
        </span>
        <span
          className={cn(
            'mt-1 grid h-5 w-5 shrink-0 place-items-center rounded-full border',
            selected ? 'border-ac bg-ac text-on-accent' : 'border-bds',
          )}
        >
          {selected && <Check size={12} />}
        </span>
      </button>
      {selected && children && <div className="mt-3 border-t border-divider pt-3">{children}</div>}
    </div>
  );
}

function WorkoutsExtra({
  wellness,
  keepWording,
  onWellness,
}: {
  wellness: boolean;
  keepWording: boolean;
  onWellness: (value: boolean) => void;
}) {
  return (
    <div className="space-y-2">
      <ul className="space-y-1.5">
        <PointLine icon={Dumbbell} text={t('Programs and routines, start and log workouts')} />
        <PointLine icon={ClipboardList} text={t('Smart workouts and the gym picker')} />
        <PointLine icon={TrendingUp} text={t('Progress: history, volume and records')} />
      </ul>
      <div className="flex items-center justify-between gap-3 py-2">
        <div>
          <p className="text-sm font-medium">
            {keepWording ? t('Keep the Wellness tab') : t('Also track sleep and recovery')}
          </p>
          <p className="text-xs text-mu">
            {keepWording
              ? t('Leaving Wellness focus does not remove the tab you have been using.')
              : t('Readiness, sleep and energy from your watch or a morning check-in.')}
          </p>
        </div>
        <Toggle checked={wellness} onChange={onWellness} label={t('Wellness tab')} />
      </div>
    </div>
  );
}

/** The two things the app can be for. Nothing is picked while `choice` is null. */
export function FocusChoices({
  choice,
  from,
  onPick,
  onWellness,
}: {
  choice: FocusChoice | null;
  /** What it is for now, marked as such; null before the first answer. */
  from: FocusChoice | null;
  onPick: (focus: AppFocus) => void;
  onWellness: (value: boolean) => void;
}) {
  return (
    <div className="space-y-3">
      <ChoiceCard
        selected={choice?.focus === 'workouts'}
        current={from?.focus === 'workouts'}
        icon={Dumbbell}
        tone="bg-acl text-acd"
        title={t('Workouts')}
        hint={t('Plan and log your training: programs, routines, progress.')}
        onSelect={() => onPick('workouts')}
      >
        <WorkoutsExtra
          wellness={choice?.wellness ?? false}
          keepWording={from?.focus === 'wellness'}
          onWellness={onWellness}
        />
      </ChoiceCard>
      <ChoiceCard
        selected={choice?.focus === 'wellness'}
        current={from?.focus === 'wellness'}
        icon={Gauge}
        tone="bg-pul text-pu"
        title={t('Wellness')}
        hint={t('Sleep, readiness and energy each day, without logging workouts.')}
        onSelect={() => onPick('wellness')}
      >
        <ul className="space-y-1.5">
          <PointLine icon={BedDouble} text={t('Sleep and a regular bedtime')} />
          <PointLine icon={HeartPulse} text={t('Readiness from HRV, heart rate and sleep')} />
          <PointLine icon={Check} text={t('A quick morning check-in')} />
        </ul>
      </ChoiceCard>
    </div>
  );
}
