import { Bike, Clock, Dumbbell, Footprints, Target } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { activityName } from '../../cardio/activityName';
import { FOCUS_LABEL, GOAL_LABEL, minuteOptions, skippedWith } from '../../cardio/settings';
import type {
  ActivityId,
  CardioCatalogue,
  CardioSettings as Settings,
  CardioSettingsChange,
} from '../../cardio/types';
import { useCardioCatalogue, useCardioSettings } from '../../cardio/useCardio';
import { ChoiceRow, SettingsGroup, SettingsRow, SwitchRow } from '../../ui/SettingsKit';
import { ErrorState, PageLoader } from '../../ui/States';
import { HeartZones } from './HeartZones';
import { SelectSettingRow } from './ProfileSettingRows';
import { useCardioEdit } from './useCardioEdit';
import { t, tc } from '../../text/text';

interface EditProps {
  settings: Settings;
  catalogue: CardioCatalogue;
  change: (change: CardioSettingsChange) => void;
}

function GoalGroup({ settings, change }: Omit<EditProps, 'catalogue'>) {
  const navigate = useNavigate();
  return (
    <SettingsGroup label={t('Cardio')}>
      <SettingsRow
        icon={Target}
        tone="ac"
        title={t('Cardio goal')}
        subtitle={t('The goal of your training profile; it decides how much cardio is suggested')}
        value={GOAL_LABEL[settings.goal]}
        onClick={() => navigate('/profile/profile')}
      />
      <ChoiceRow
        icon={Footprints}
        tone="gr"
        title={t('Running')}
        options={(Object.keys(FOCUS_LABEL) as Settings['focus'][]).map((value) => ({
          ...{ value, label: FOCUS_LABEL[value] },
        }))}
        value={settings.focus}
        onChange={(focus) => change({ focus })}
      />
    </SettingsGroup>
  );
}

const SHAPES = {
  after_lifting: {
    title: t('After lifting'),
    hint: t('A short easy block to end a lifting day'),
    icon: Dumbbell,
  },
  standalone: { title: t('Standalone sessions'), hint: t('On days without lifting'), icon: Bike },
} as const;

/** One of the two kinds of cardio a week is made of. */
function ShapeRows({ kind, ...props }: EditProps & { kind: keyof typeof SHAPES }) {
  const { settings, catalogue, change } = props;
  const { title, hint, icon } = SHAPES[kind];
  const isStandalone = kind === 'standalone';
  const shape = settings[kind];
  const done = catalogue.activities.filter(({ id }) => !settings.skipped.includes(id));
  const save = (next: Partial<Settings['standalone']>) =>
    change({ [kind]: next } as CardioSettingsChange);
  return (
    <>
      <SwitchRow
        icon={icon}
        tone="pu"
        title={title}
        subtitle={hint}
        checked={shape.on}
        onChange={(on) => save({ on })}
      />
      {shape.on && (
        <>
          <SelectSettingRow
            icon={Clock}
            tone="pu"
            title={isStandalone ? t('Length of a session') : t('Length after lifting')}
            value={String(shape.minutes)}
            options={minuteOptions(catalogue.settings[kind], shape.minutes)}
            onChange={(minutes) => save({ minutes: Number(minutes) })}
          />
          <SelectSettingRow
            icon={Footprints}
            tone="pu"
            title={isStandalone ? t('Activity of a session') : t('Activity after lifting')}
            value={shape.activity ?? ''}
            options={[
              { value: '', label: tc('activity', 'Any') },
              ...done.map((each) => ({ value: each.id, label: activityName(each) })),
            ]}
            onChange={(id) => save({ activity: id === '' ? null : (id as ActivityId) })}
          />
        </>
      )}
    </>
  );
}

function WeekGroup(props: EditProps) {
  const { settings, catalogue, change } = props;
  return (
    <SettingsGroup label={t('Your week')}>
      <SelectSettingRow
        icon={Target}
        tone="gr"
        title={t('Weekly target')}
        subtitle={settings.weekly_minutes === 0 ? t('No cardio planned for you') : undefined}
        value={String(settings.weekly_minutes)}
        options={minuteOptions(catalogue.settings.weekly, settings.weekly_minutes)}
        onChange={(minutes) => change({ weekly_minutes: Number(minutes) })}
      />
      {settings.weekly_minutes > 0 && (
        <>
          <ShapeRows kind="after_lifting" {...props} />
          <ShapeRows kind="standalone" {...props} />
        </>
      )}
    </SettingsGroup>
  );
}

function ActivitiesGroup({ settings, catalogue, change }: EditProps) {
  return (
    <SettingsGroup
      label={t('Activities I do')}
      description={t(
        'Only these are suggested and planned. You can still start any other by hand.',
      )}
    >
      <div className="grid gap-x-10 px-4 py-2 sm:grid-cols-2 lg:px-0">
        {catalogue.activities.map(({ id, name }) => (
          <label
            key={id}
            className="flex cursor-pointer items-center gap-2.5 py-1.5 text-[15px] lg:text-[13.5px]"
          >
            <input
              type="checkbox"
              className="h-4 w-4 accent-[var(--ac)]"
              checked={!settings.skipped.includes(id)}
              onChange={(event) =>
                change({ skipped: skippedWith(settings.skipped, id, event.target.checked) })
              }
            />
            {activityName({ id, name })}
          </label>
        ))}
      </div>
    </SettingsGroup>
  );
}

/** The cardio settings of the app: what the week is made of, the activities and the zones. */
export function CardioSettings() {
  const settings = useCardioSettings();
  const catalogue = useCardioCatalogue();
  const change = useCardioEdit();
  if (settings.isError)
    return <ErrorState error={settings.error} onRetry={() => void settings.refetch()} />;
  if (catalogue.isError)
    return <ErrorState error={catalogue.error} onRetry={() => void catalogue.refetch()} />;
  if (!settings.data || !catalogue.data)
    return <PageLoader label={t('Loading cardio settings…')} />;
  const props = { settings: settings.data, catalogue: catalogue.data, change };
  return (
    <>
      <GoalGroup {...props} />
      <WeekGroup {...props} />
      <ActivitiesGroup {...props} />
      <HeartZones
        key={String(settings.data.heart_zones)}
        bounds={settings.data.heart_zones}
        onSave={(zones) => change({ heart_zones: zones })}
      />
    </>
  );
}
