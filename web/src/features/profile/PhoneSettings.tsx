import { HeartPulse, Smartphone, Timer, type LucideIcon } from 'lucide-react';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { ChoiceRow, SettingsGroup, SettingsRow, SwitchRow } from '../../ui/SettingsKit';
import { phoneSettings, type PhoneGroup, type PhoneSetting } from './phoneGroups';
import { t } from '../../text/text';

const ICONS: Record<PhoneGroup['id'], LucideIcon> = {
  timer: Timer,
  heart: HeartPulse,
  health: Smartphone,
};

function PhoneRow({ setting, icon }: { setting: PhoneSetting; icon: LucideIcon }) {
  const { update } = usePreferences();
  const { title, subtitle } = setting;
  if (setting.kind === 'switch')
    return (
      <SwitchRow
        icon={icon}
        title={title}
        subtitle={subtitle}
        checked={setting.on}
        onChange={(on) => void update({ [setting.key]: on })}
      />
    );
  if (setting.kind === 'choice')
    return (
      <ChoiceRow
        icon={icon}
        title={title}
        hint={subtitle}
        options={setting.options}
        value={setting.value}
        onChange={(value) => void update({ [setting.key]: value })}
      />
    );
  return (
    <SettingsRow icon={icon} title={title} subtitle={subtitle} value={t('Set on the phone')} />
  );
}

/** The settings of the phone app: those that follow the lifter change here, the rest are named. */
export function PhoneSettings() {
  const { prefs } = usePreferences();
  return (
    <>
      <p className="mb-5 text-[13px] text-mu">
        {t('These work on your phone. It takes a change over the next time it syncs.')}
      </p>
      {phoneSettings(prefs).map((group) => (
        <SettingsGroup key={group.id} label={group.label}>
          {group.settings.map((setting) => (
            <PhoneRow key={setting.title} setting={setting} icon={ICONS[group.id]} />
          ))}
        </SettingsGroup>
      ))}
    </>
  );
}
