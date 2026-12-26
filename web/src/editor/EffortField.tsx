import { usePreferences } from '../prefs/PreferencesProvider';
import { OptionMenu } from '../ui/OptionMenu';
import { t } from '../text/text';

/** Whether a program or a routine shows and asks for effort, in the app's words. */
export function EffortField({
  value,
  onPick,
  className,
}: {
  /** `on`, `off`, or nothing for the setting. */
  value: string | undefined;
  onPick: (effort: string) => void;
  className?: string | undefined;
}) {
  const isOn = usePreferences().prefs.trackEffort;
  return (
    <OptionMenu
      label={t('Effort tracking')}
      value={value ?? ''}
      options={[
        {
          value: '',
          label: t('As in Settings'),
          help: isOn
            ? t('Follows Settings, where effort tracking is on.')
            : t('Follows Settings, where effort tracking is off.'),
        },
        {
          value: 'on',
          label: t('On'),
          help: t('Working sets show and ask for effort here, whatever Settings say.'),
        },
        {
          value: 'off',
          label: t('Off'),
          help: t(
            'No effort targets or questions here; progress goes by reps and weight. Targets already set stay saved.',
          ),
        },
      ]}
      onPick={onPick}
      className={className}
    />
  );
}
