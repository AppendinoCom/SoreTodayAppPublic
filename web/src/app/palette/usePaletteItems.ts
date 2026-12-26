import { useQuery } from '@tanstack/react-query';
import {
  CalendarDays,
  CalendarPlus,
  ClipboardList,
  Dumbbell,
  Footprints,
  HeartPulse,
  History,
  Layers,
  LibraryBig,
  Link2,
  Moon,
  Play,
  PersonStanding,
  Plus,
  Ruler,
  Sun,
  Trophy,
  UserRound,
  WandSparkles,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import type { ProgramSummary, Routine, WorkoutPage } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { formatMemberId } from '../../coaching/coachingFormat';
import { useCoachRelationships, useManagedByCoach } from '../../coaching/useCoaching';
import { LOG_ACTIVITY_PATH, LOG_PAST_PATH } from '../../history/LogPastWorkout';
import { NEW_PROGRAM_PATH, OPEN_LINK_PATH } from '../../features/programs/newProgramPath';
import { useWorkoutTitles } from '../../history/useWorkoutTitles';
import { useAccountPage } from '../../instance/useAccountPage';
import { dayString, formatDay } from '../../lib/format';
import { visibleSections } from '../../features/profile/settingsSections';
import { useStart, type StartApi } from '../../live/start/startContext';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { useRoutineChoices } from '../../routines/useRoutineChoices';
import { CARDIO_PATH, SMART_PATH } from '../../smart/smartPath';
import type { AnyIcon } from '../../ui/drawnIcon';
import type { NavGroup } from '../shell/nav';
import { SettingsIcon, SyncIcon } from '../shell/navIcons';
import { useTheme } from '../ThemeProvider';
import type { PaletteItem } from './paletteItems';
import { planText } from '../../text/planTexts';
import { t } from '../../text/text';

type Go = (to: string) => () => void;

const pathId = encodeURIComponent;

type Action = Omit<PaletteItem, 'group'>;

/** The ways to begin training now. */
const startActions = (go: Go, { start }: StartApi): Action[] => [
  {
    id: 'start-day',
    label: t('Start the next program day'),
    keywords: t('begin train workout'),
    icon: Play,
    run: () => start({ from: 'next-day' }),
  },
  {
    id: 'smart',
    label: t('Smart workout'),
    keywords: t('begin start train generate make recovery what today'),
    icon: WandSparkles,
    run: go(SMART_PATH),
  },
  {
    id: 'cardio',
    label: t('Start cardio'),
    keywords: t('begin train run ride swim walk activity session today go'),
    icon: Footprints,
    run: go(CARDIO_PATH),
  },
  {
    id: 'start-empty',
    label: t('Start empty workout'),
    keywords: t('begin train new'),
    icon: Play,
    run: () => start({ from: 'empty' }),
  },
];

const planActions = (go: Go): Action[] => [
  {
    id: 'new-routine',
    label: t('New routine'),
    keywords: t('create add'),
    icon: Plus,
    run: go('/workouts/routines/new'),
  },
  {
    id: 'new-program',
    label: t('New program'),
    keywords: t('create add plan'),
    icon: Plus,
    run: go(NEW_PROGRAM_PATH),
  },
  {
    id: 'open-link',
    label: t('Open a shared plan'),
    keywords: t('link paste program routine import'),
    icon: Link2,
    run: go(OPEN_LINK_PATH),
  },
];

function useActionItems(go: Go, training: boolean): PaletteItem[] {
  const { theme, toggle } = useTheme();
  const managed = useManagedByCoach();
  const mayPlan = training && !managed.managed && !managed.loading;
  const start = useStart();
  const actions: Action[] = [
    ...(training && start ? startActions(go, start) : []),
    ...(mayPlan ? planActions(go) : []),
    ...(training
      ? [{ id: 'log', label: t('Log a past workout'), icon: CalendarPlus, run: go(LOG_PAST_PATH) }]
      : [
          {
            id: 'log',
            label: t('Log an activity'),
            icon: CalendarPlus,
            run: go(LOG_ACTIVITY_PATH),
          },
        ]),
    {
      id: 'theme',
      label: theme === 'dark' ? t('Light theme') : t('Dark theme'),
      keywords: t('switch toggle appearance mode'),
      icon: theme === 'dark' ? Sun : Moon,
      run: toggle,
    },
  ];
  return actions.map((action) => ({ ...action, group: 'Actions' }));
}

function usePlanItems(go: Go, enabled: boolean): PaletteItem[] {
  const { api } = useAuth();
  const start = useStart();
  const programs = useQuery({
    queryKey: ['programs'],
    enabled,
    queryFn: () => api.get<{ programs: ProgramSummary[] }>('/v1/programs'),
  });
  const routines = useQuery({
    queryKey: ['routines'],
    enabled,
    queryFn: () => api.get<{ routines: Routine[] }>('/v1/routines'),
  });
  // Of one name with their folder, as every picker lists them.
  const choices = useRoutineChoices(routines.data?.routines ?? [], enabled);
  return [
    ...(programs.data?.programs ?? []).map((program): PaletteItem => ({
      id: `program:${program.id}`,
      group: 'Programs',
      label: planText(program.name),
      hint: program.run?.is_active ? t('Active') : undefined,
      icon: Layers,
      run: go(`/workouts/programs/${pathId(program.id)}`),
    })),
    ...choices.map(({ value: id, label }): PaletteItem => ({
      id: `routine:${id}`,
      group: 'Routines',
      label,
      icon: ClipboardList,
      run: go(`/workouts/routines/${pathId(id)}`),
    })),
    ...(start ? choices : []).map(({ value: id, label }): PaletteItem => ({
      id: `start:${id}`,
      group: 'Routines',
      label: t('Start {label}', { label }),
      keywords: t('begin train workout'),
      icon: Play,
      run: () => start?.start({ from: 'routine', routineId: id }),
    })),
  ];
}

function useLogItems(go: Go, enabled: boolean): PaletteItem[] {
  const { api } = useAuth();
  const recent = useQuery({
    queryKey: ['workouts', 'recent'],
    enabled,
    queryFn: () => api.get<WorkoutPage>('/v1/workouts', { limit: 14 }),
  });
  const workouts = recent.data?.workouts ?? [];
  const titles = useWorkoutTitles(workouts);
  const catalog = useExerciseCatalog();
  if (!enabled) return [];
  const trained = new Set(workouts.flatMap((w) => w.exercises.map((e) => e.exercise_id)));
  return [
    ...workouts.map((workout): PaletteItem => ({
      id: `workout:${workout.id}`,
      group: 'Recent workouts',
      label: titles.title(workout),
      hint: formatDay(dayString(new Date(workout.started_at))),
      icon: History,
      run: go(`/progress/history/${pathId(workout.id)}`),
    })),
    ...catalog.exercises
      .filter((exercise) => !exercise.is_archived)
      .map((exercise): PaletteItem => ({
        id: `exercise:${exercise.id}`,
        group: 'Exercises',
        label: exercise.name,
        recent: trained.has(exercise.id),
        icon: Dumbbell,
        run: go(`/progress/exercises/${pathId(exercise.id)}`),
      })),
  ];
}

function useClientItems(go: Go): PaletteItem[] {
  const { user, activeClient } = useAuth();
  const relationships = useCoachRelationships().data?.relationships ?? [];
  if (activeClient) return [];
  return relationships
    .filter((link) => link.status === 'active' && link.coach.user_id === user?.id)
    .map(({ client }) => ({
      id: `client:${client.user_id}`,
      group: 'Clients',
      label: client.display_name?.trim() || formatMemberId(client.member_id),
      hint: formatMemberId(client.member_id),
      icon: UserRound,
      run: go(`/coaching/clients/${client.user_id}`),
    }));
}

function useSettingItems(go: Go, enabled: boolean): PaletteItem[] {
  const { prefs } = usePreferences();
  if (!enabled) return [];
  return visibleSections(prefs).map((section) => ({
    id: `setting:${section.id}`,
    group: 'Settings',
    label: section.label,
    keywords: [...section.settings, ...(section.words ?? [])].join(' '),
    icon: section.icon,
    run: go(`/profile/${section.id}`),
  }));
}

/** The parts of Progress, which the side panel does not list. */
const PROGRESS_PAGES = [
  {
    id: 'muscles',
    label: t('Muscles'),
    keywords: t('progress sets recovery volume'),
    icon: PersonStanding,
  },
  {
    id: 'activity',
    label: t('Activity'),
    keywords: t('progress year streak time'),
    icon: CalendarDays,
  },
  {
    id: 'cardio',
    label: t('Cardio'),
    keywords: t('progress run ride pace zones'),
    icon: HeartPulse,
  },
  { id: 'records', label: t('Records'), keywords: t('progress best pr 1rm'), icon: Trophy },
].map((page) => ({ ...page, to: `/progress/${page.id}` }));

const MEASUREMENTS = {
  id: 'measurements',
  label: t('Measurements'),
  keywords: t('body waist chest biceps fat'),
  to: '/body?view=measurements',
  icon: Ruler,
};

const READY_MADE = {
  id: 'ready-made',
  label: t('Ready-made plans'),
  keywords: t('programs routines catalogue templates'),
  to: '/workouts/ready-made',
  icon: LibraryBig,
};

interface PalettePage {
  id: string;
  label: string;
  to: string;
  icon: AnyIcon;
  keywords?: string;
}

/** Everything the palette can do or open for this account; loaded while the palette is open. */
export function usePaletteItems(groups: readonly NavGroup[], showSettings: boolean): PaletteItem[] {
  const navigate = useNavigate();
  const go: Go = (to) => () => navigate(to);
  const ids = new Set(groups.flatMap((group) => group.items.map((item) => item.id)));
  const training = ids.has('programs');
  const pages: PalettePage[] = groups.flatMap((group) => group.items);
  const own = useAccountPage();
  const account: PalettePage[] = [
    { id: 'settings', label: t('Settings'), to: '/profile', icon: SettingsIcon },
    { id: 'sync', label: t('Sync'), to: '/profile/sync', icon: SyncIcon },
    ...(own ? [{ ...own, id: 'account-page', label: own.title }] : []),
  ];
  const actions = useActionItems(go, training);
  const plans = usePlanItems(go, training);
  const log = useLogItems(go, ids.has('history'));
  const clients = useClientItems(go);
  const settings = useSettingItems(go, showSettings);
  return [
    ...actions,
    ...[
      ...pages,
      ...(training ? [READY_MADE] : []),
      ...(ids.has('progress') ? PROGRESS_PAGES : []),
      ...(ids.has('body') ? [MEASUREMENTS] : []),
      ...(showSettings ? account : []),
    ].map((page: PalettePage): PaletteItem => ({
      id: `page:${page.id}`,
      group: 'Go to',
      label: page.label,
      keywords: page.keywords,
      icon: page.icon,
      run: go(page.to),
    })),
    ...plans,
    ...log,
    ...clients,
    ...settings,
  ];
}
