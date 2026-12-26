import { KEY, type AppPrefsWeb } from '../../prefs/appPrefs';
import { t, tc } from '../../text/text';

interface Named {
  title: string;
  subtitle?: string;
}

/** A setting that does something on the phone: changed here too, or only named. */
export type PhoneSetting = Named &
  (
    | { kind: 'switch'; key: string; on: boolean }
    | {
        kind: 'choice';
        key: string;
        value: string;
        options: readonly { value: string; label: string }[];
      }
    /** Kept on the phone alone: the account does not know how it is set. */
    | { kind: 'phone' }
  );

export interface PhoneGroup {
  id: 'timer' | 'heart' | 'health';
  label: string;
  settings: PhoneSetting[];
}

const TIMER_STYLES: Record<AppPrefsWeb['timerStyle'], { label: string; hint: string }> = {
  normal: { label: t('Card'), hint: t('A full card at the bottom of the screen.') },
  mini: { label: t('Mini'), hint: t('A small circle in the corner.') },
  automatic: { label: t('Auto'), hint: t('A card that shrinks to a circle after 15 seconds.') },
};
const optionsOf = (labels: Record<string, { label: string }>) =>
  Object.entries(labels).map(([value, { label }]) => ({ value, label }));

function timerGroup({ timerEnabled, timerStyle }: AppPrefsWeb): PhoneGroup {
  return {
    id: 'timer',
    label: t('Rest timer'),
    settings: [
      {
        ...{ kind: 'switch', key: KEY.timerEnabled, on: timerEnabled, title: t('Rest timer') },
        subtitle: timerEnabled
          ? t('Starts by itself when you log a set.')
          : t('Off. It never starts by itself.'),
      },
      {
        ...{ kind: 'choice', key: KEY.timerStyle, value: timerStyle, title: t('Timer style') },
        subtitle: TIMER_STYLES[timerStyle].hint,
        options: optionsOf(TIMER_STYLES),
      },
      { kind: 'phone', title: t('Sound and vibration') },
    ],
  };
}

function heartGroup(prefs: AppPrefsWeb): PhoneGroup {
  const { heartRateSource: source, heartRatePrimary, strapName } = prefs;
  return {
    id: 'heart',
    label: t('Heart rate and cardio'),
    settings: [
      {
        ...{
          kind: 'choice',
          key: KEY.heartRateSource,
          value: source,
          title: t('Heart rate source'),
        },
        subtitle:
          strapName === null
            ? t('To use a strap, pair it on the phone.')
            : t('Paired: {strap}', { strap: strapName }),
        options: [
          { value: 'automatic', label: t('Automatic') },
          { value: 'watch', label: tc('device', 'Watch') },
          // Only a paired strap can be read; pairing is the phone's.
          ...(strapName !== null || source === 'strap'
            ? [{ value: 'strap', label: t('Strap') }]
            : []),
          { value: 'none', label: t('None') },
        ],
      },
      {
        ...{ kind: 'choice', key: KEY.heartRatePrimary, value: heartRatePrimary },
        title: t('Preferred source'),
        subtitle: t('When both a strap and a watch send heart rate'),
        options: [
          { value: 'strap', label: t('Strap') },
          { value: 'watch', label: tc('device', 'Watch') },
        ],
      },
      {
        ...{ kind: 'switch', key: KEY.zoneAlerts, on: prefs.zoneAlerts, title: t('Zone alerts') },
        subtitle: t("A tap on the wrist after 20 seconds outside a segment's target zone."),
      },
      {
        ...{ kind: 'switch', key: KEY.phaseHaptics, on: prefs.phaseHaptics },
        title: t('Vibrate on phase change'),
        subtitle: t('On the phone and the watch, when a cardio session moves to its next phase.'),
      },
      {
        ...{ kind: 'switch', key: KEY.phaseCues, on: prefs.phaseCues },
        title: t('Show and sound phase changes'),
        subtitle: t("A 3-second countdown and a banner, with the rest timer's sound."),
      },
      { kind: 'phone', title: t('GPS') },
    ],
  };
}

/** What works on the phone: what the account knows can be changed here, the rest is named. */
export function phoneSettings(prefs: AppPrefsWeb): PhoneGroup[] {
  return [
    ...(prefs.focus === 'workouts' ? [timerGroup(prefs), heartGroup(prefs)] : []),
    {
      id: 'health',
      label: t('Health and reminders'),
      settings: [
        {
          kind: 'phone',
          title: t('Apple Health or Health Connect'),
          subtitle: t('The phone reads it; its data shows here after a sync'),
        },
        { kind: 'phone', title: t('Check-in reminder') },
      ],
    },
  ];
}
