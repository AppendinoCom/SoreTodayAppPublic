import { BodyIcon, SyncIcon, WellnessIcon } from '../../app/shell/navIcons';
import type { AppPrefsWeb } from '../../prefs/appPrefs';
import type { AnyIcon } from '../../ui/drawnIcon';
import {
  AccountIcon,
  CardioIcon,
  DataIcon,
  DeleteIcon,
  GymIcon,
  PhoneIcon,
  TrainingProfileIcon,
  UnitsIcon,
  WeeksIcon,
} from './settingsIcons';
import { t, tc } from '../../text/text';

export type SettingsSectionId =
  | 'account'
  | 'profile'
  | 'units'
  | 'training'
  | 'gym'
  | 'cardio'
  | 'body'
  | 'wellness'
  | 'phone'
  | 'sync'
  | 'data'
  | 'delete';

export type SectionGroup = 'You' | 'Training' | 'Data';

/** The groups as they are headed. */
export const SECTION_GROUP_LABEL: Record<SectionGroup, string> = {
  You: t('You'),
  Training: t('Training'),
  Data: t('Data'),
};

export interface SettingsSection {
  id: SettingsSectionId;
  label: string;
  /** The page's own icon where the navigation has the same name. */
  icon: AnyIcon;
  group: SectionGroup;
  /** The settings in it, by the names the page shows. */
  settings: readonly string[];
  /** Other words that find it. */
  words?: readonly string[];
  /** Left out when the app is about wellness only. */
  workoutsOnly?: boolean;
}

/** Every section of the settings, in the order of the list. */
export const SETTINGS_SECTIONS: readonly SettingsSection[] = [
  {
    id: 'account',
    label: t('Account'),
    icon: AccountIcon,
    group: 'You',
    settings: [
      t('App focus'),
      t('Language'),
      t("I'm a coach"),
      t('Run the setup again'),
      t('Sign out'),
      t('Theme'),
    ],
    words: [
      t('E-mail'),
      t('Appearance'),
      tc('theme', 'Dark'),
      tc('theme', 'Light'),
      t('First start'),
    ],
  },
  {
    id: 'body',
    label: t('Body'),
    icon: BodyIcon,
    group: 'You',
    settings: [
      t('Birth year'),
      t('Body weight goal'),
      t('Maximum heart rate'),
      t('Body weight & measurements'),
    ],
    words: [t('Weigh-ins')],
  },
  {
    id: 'wellness',
    label: t('Wellness'),
    icon: WellnessIcon,
    group: 'You',
    settings: [
      t('Wellness'),
      t('Daily check-in'),
      t('Readiness on Today'),
      t('Soreness'),
      t('Readiness adjusts suggestions'),
      t('Apply changes'),
      t('Check-in'),
      t('Sleep and Readiness scores'),
      t('Biomarkers'),
      t('Training load'),
      t('Energy'),
      t('Biological age'),
      t('Muscle recovery'),
      t('Sleep goal'),
    ],
    words: ['HRV'],
  },
  {
    id: 'profile',
    label: t('Training profile'),
    icon: TrainingProfileIcon,
    group: 'Training',
    settings: [
      t('Goal'),
      t('Experience'),
      t('Days per week'),
      t('Session length'),
      t('Split'),
      t('RIR targets'),
      t('Exercise preferences'),
    ],
    words: [t('Favourite exercises'), t('Never offered')],
    workoutsOnly: true,
  },
  {
    id: 'units',
    label: t('Units and effort'),
    icon: UnitsIcon,
    group: 'Training',
    settings: [
      t('Weight unit'),
      t('Distance unit'),
      t('Suggested weight step'),
      t('Track effort'),
      t('Effort scale'),
    ],
    words: [t('Kilograms'), t('Pounds'), 'RIR', 'RPE'],
  },
  {
    id: 'training',
    label: t('Workouts and weeks'),
    icon: WeeksIcon,
    group: 'Training',
    settings: [
      t('Extra sets'),
      t('Progress tips'),
      t('Timer sound in this browser'),
      t('Week schedule'),
      t('When a week ends with days left'),
      t('Minimum rest days'),
    ],
    words: [t('Week planner'), t('Beep'), t('Mute')],
  },
  {
    id: 'gym',
    label: t('Gym and plates'),
    icon: GymIcon,
    group: 'Training',
    settings: [
      t('Gyms'),
      t('Plates calculator'),
      t('Bars and plates'),
      t('Dumbbell handle'),
      t('Plates you own'),
    ],
    words: [
      t('Equipment'),
      t('Active gym'),
      t('Dumbbells'),
      t('Kettlebells'),
      t('Resistance bands'),
    ],
    workoutsOnly: true,
  },
  {
    id: 'cardio',
    label: t('Cardio'),
    icon: CardioIcon,
    group: 'Training',
    settings: [
      t('Cardio goal'),
      t('Running'),
      t('Weekly target'),
      t('After lifting'),
      t('Standalone sessions'),
      t('Activities I do'),
      t('Heart-rate zones'),
    ],
    words: [t('Heart rate'), t('Zones'), t('Minutes a week')],
    workoutsOnly: true,
  },
  {
    id: 'phone',
    label: t('On your phone'),
    icon: PhoneIcon,
    group: 'Data',
    settings: [
      t('Rest timer'),
      t('Timer style'),
      t('Sound and vibration'),
      t('Heart rate source'),
      t('Preferred source'),
      t('Zone alerts'),
      t('Vibrate on phase change'),
      t('Show and sound phase changes'),
      t('GPS'),
      t('Apple Health or Health Connect'),
      t('Check-in reminder'),
    ],
    words: [t('Notifications'), tc('device', 'Watch'), t('Strap'), t('Haptics'), t('Cues')],
  },
  {
    id: 'sync',
    label: t('Sync'),
    icon: SyncIcon,
    group: 'Data',
    settings: [t('Sync overview'), t('Server'), t('Source code')],
  },
  {
    id: 'data',
    label: t('Import and export'),
    icon: DataIcon,
    group: 'Data',
    settings: [
      t('Import from another app'),
      t('Export CSV'),
      t('Download backup'),
      t('Import backup'),
    ],
    words: [
      'Hevy',
      'Strong',
      'FitNotes',
      'Fitbod',
      t('Old SoreToday app'),
      t('History'),
      t('Spreadsheet'),
    ],
  },
  {
    id: 'delete',
    label: t('Delete data'),
    icon: DeleteIcon,
    group: 'Data',
    settings: [
      t('Delete training history'),
      t('Delete wellness data'),
      t('Delete everything'),
      t('Delete account'),
    ],
  },
];

export function visibleSections(prefs: Pick<AppPrefsWeb, 'focus'>): SettingsSection[] {
  return SETTINGS_SECTIONS.filter(
    (section) => prefs.focus === 'workouts' || section.workoutsOnly !== true,
  );
}

export interface SectionHit {
  section: SettingsSection;
  /** The settings in it that match; empty when the section itself is what was looked for. */
  matches: string[];
}

/** The sections that hold every word of `text`, in their label or in one of their settings. */
export function searchSections(sections: readonly SettingsSection[], text: string): SectionHit[] {
  const words = text.trim().toLowerCase().split(/\s+/).filter(Boolean);
  const holds = (value: string) => words.every((word) => value.toLowerCase().includes(word));
  return sections.flatMap((section) => {
    if (words.length === 0) return [{ section, matches: [] }];
    const matches = [...section.settings, ...(section.words ?? [])].filter(holds);
    if (matches.length === 0 && !holds(section.label)) return [];
    return [{ section, matches }];
  });
}

/** The section of an address (`/profile/units`); undefined for one there is not. */
export function sectionOf(
  sections: readonly SettingsSection[],
  id: string | undefined,
): SettingsSection | undefined {
  return id === undefined ? sections[0] : sections.find((section) => section.id === id);
}
